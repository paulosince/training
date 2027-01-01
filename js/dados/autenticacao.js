// Login por e-mail e senha no Neon Auth, sem depender de cookie de terceiros.
//
// 1. Quem cria a conta confirma o e-mail com um código de 6 dígitos que o
//    Neon Auth envia. Só e-mail confirmado libera a família.
// 2. Depois de entrar, o app busca o JWT do usuário (válido por 15 min) e
//    troca por um token do aparelho na função abrir_sessao do banco. Esse
//    token fica guardado e vale até alguém sair.
// 3. Depois disso, qualquer JWT serve para falar com a Data API (o do usuário
//    se o navegador ainda tiver a sessão, senão um anônimo): quem diz qual é a
//    família é o token do aparelho.
import { AUTH_URL } from '../config.js';
import { rpc } from './api.js';
import { ler, gravar, apagar } from './armazenamento.js';

const CHAVE_SESSAO = 'sessao';
let jwtEmCache = null;

export class ErroLogin extends Error {
  constructor(mensagem, { precisaConfirmar = false } = {}) {
    super(mensagem);
    this.precisaConfirmar = precisaConfirmar;
  }
}

const MENSAGENS = [
  ['EMAIL_NOT_VERIFIED', 'Confirme o e-mail com o código que acabamos de enviar.'],
  ['INVALID_EMAIL_OR_PASSWORD', 'E-mail ou senha não conferem.'],
  ['USER_ALREADY_EXISTS', 'Já existe uma conta com esse e-mail. Entre com ela.'],
  ['PASSWORD_TOO_SHORT', 'A senha precisa ter pelo menos 8 caracteres.'],
  ['PASSWORD_TOO_LONG', 'A senha é longa demais.'],
  ['INVALID_EMAIL', 'Esse e-mail não parece certo.'],
  ['INVALID_OTP', 'Código errado. Confira o e-mail e tente de novo.'],
  ['OTP_EXPIRED', 'O código venceu. Peça um novo.'],
  ['TOO_MANY_ATTEMPTS', 'Muitas tentativas. Peça um código novo.'],
];

function mensagemDe(corpo, status) {
  const texto = `${corpo?.code ?? ''} ${corpo?.message ?? ''}`.toUpperCase().replace(/ /g, '_');
  const achada = MENSAGENS.find(([codigo]) => texto.includes(codigo));
  if (achada) return achada[1];
  if (status === 429) return 'Muitas tentativas seguidas. Espere um pouco e tente de novo.';
  return 'Não deu certo. Tente de novo.';
}

async function pedir(caminho, { metodo = 'POST', corpo, token } = {}) {
  let resposta;
  try {
    resposta = await fetch(`${AUTH_URL}${caminho}`, {
      method: metodo,
      credentials: 'include',
      headers: {
        ...(corpo ? { 'Content-Type': 'application/json' } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: corpo ? JSON.stringify(corpo) : undefined,
    });
  } catch {
    throw new ErroLogin('Sem internet. Conecte-se para entrar.');
  }
  const dados = await resposta.json().catch(() => null);
  if (!resposta.ok) {
    const mensagem = mensagemDe(dados, resposta.status);
    throw new ErroLogin(mensagem, { precisaConfirmar: mensagem === MENSAGENS[0][1] });
  }
  return { resposta, dados };
}

const expiraEm = (jwt) => {
  try {
    return JSON.parse(atob(jwt.split('.')[1].replace(/-/g, '+').replace(/_/g, '/'))).exp * 1000;
  } catch {
    return 0;
  }
};
const valido = (jwt) => jwt && expiraEm(jwt) - Date.now() > 60_000;

/**
 * Da resposta do login ao JWT do usuário. O Safari do iPhone bloqueia o
 * cookie do Neon Auth, então primeiro tenta o que veio na própria resposta e
 * o token de sessão enviado como Bearer; o cookie fica por último.
 */
async function jwtDoLogin({ resposta, dados }) {
  const direto = resposta.headers.get('set-auth-jwt');
  if (direto) return direto;
  const tokenSessao = resposta.headers.get('set-auth-token') ?? dados?.token ?? null;
  for (const caminho of ['/get-session', '/token']) {
    try {
      const r = await pedir(caminho, { metodo: 'GET', token: tokenSessao });
      const jwt = r.resposta.headers.get('set-auth-jwt') ?? r.dados?.token ?? null;
      if (jwt && jwt.split('.').length === 3) return jwt;
    } catch {
      // tenta o próximo
    }
  }
  throw new ErroLogin('Entrou, mas o aparelho não recebeu a confirmação do login. Tente de novo.');
}

async function abrirSessao(login) {
  const jwt = await jwtDoLogin(login);
  jwtEmCache = jwt;
  const aparelho = navigator.userAgentData?.platform ?? navigator.platform ?? '';
  const { token, tem_familia: temFamilia } = await rpc('abrir_sessao', { p_aparelho: aparelho }, jwt);
  const sessao = { token, temFamilia };
  await gravar(CHAVE_SESSAO, sessao);
  return sessao;
}

const limpar = (email) => email.trim().toLowerCase();

export async function entrar(email, senha) {
  return abrirSessao(await pedir('/sign-in/email', { corpo: { email: limpar(email), password: senha } }));
}

/** Cria a conta; o Neon Auth manda o código de confirmação para o e-mail. */
export async function criarConta(nome, email, senha) {
  const login = await pedir('/sign-up/email', { corpo: { name: nome.trim(), email: limpar(email), password: senha } });
  // Se a confirmação estiver desligada no Neon Auth, a conta já nasce com sessão.
  if (login.dados?.token) return abrirSessao(login);
  return null;
}

export async function confirmarEmail(email, codigo) {
  return abrirSessao(await pedir('/email-otp/verify-email', { corpo: { email: limpar(email), otp: codigo.trim() } }));
}

export async function reenviarCodigo(email) {
  await pedir('/email-otp/send-verification-otp', { corpo: { email: limpar(email), type: 'email-verification' } });
}

export async function pedirCodigoDeSenha(email) {
  await pedir('/forget-password/email-otp', { corpo: { email: limpar(email) } });
}

export async function trocarSenha(email, codigo, senha) {
  await pedir('/email-otp/reset-password', { corpo: { email: limpar(email), otp: codigo.trim(), password: senha } });
  return entrar(email, senha);
}

export const sessaoGuardada = () => ler(CHAVE_SESSAO);

export async function marcarFamilia() {
  const sessao = await sessaoGuardada();
  if (sessao) await gravar(CHAVE_SESSAO, { ...sessao, temFamilia: true });
}

async function jwtDoUsuario() {
  try {
    const r = await fetch(`${AUTH_URL}/token`, { credentials: 'include' });
    return r.ok ? (await r.json()).token ?? null : null;
  } catch {
    return null;
  }
}

async function jwtAnonimo() {
  const r = await fetch(`${AUTH_URL}/token/anonymous`);
  if (!r.ok) throw new Error('sem_jwt');
  return (await r.json()).token;
}

/** Um JWT válido para a Data API. */
export async function obterJwt() {
  if (valido(jwtEmCache)) return jwtEmCache;
  jwtEmCache = (await jwtDoUsuario()) ?? (await jwtAnonimo());
  return jwtEmCache;
}

export async function sair() {
  const sessao = await sessaoGuardada();
  await apagar(CHAVE_SESSAO);
  try {
    if (sessao) await rpc('encerrar_sessao', { p_token: sessao.token }, await obterJwt());
    await fetch(`${AUTH_URL}/sign-out`, { method: 'POST', credentials: 'include' });
  } catch {
    // Sem internet: o token some do aparelho do mesmo jeito.
  }
  jwtEmCache = null;
}
