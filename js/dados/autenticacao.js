// Login com Google pelo Neon Auth, sem depender de cookie de terceiros.
//
// 1. entrarComGoogle() pede ao Neon Auth o endereço do Google e vai até ele.
// 2. O Google devolve para o app com ?neon_auth_session_verifier=…; com ele,
//    concluirLogin() busca a sessão e o JWT do usuário (válido por 15 min).
// 3. Com esse JWT, a função abrir_sessao do banco entrega um token do
//    aparelho, que fica guardado e vale até alguém sair.
// 4. Depois disso, qualquer JWT serve para falar com a Data API (o do usuário
//    se o navegador ainda tiver o cookie, senão um anônimo): quem diz quem é
//    a família é o token do aparelho.
import { AUTH_URL } from '../config.js';
import { rpc } from './api.js';
import { ler, gravar, apagar } from './armazenamento.js';

const PARAMETRO = 'neon_auth_session_verifier';
const CHAVE_SESSAO = 'sessao';
let jwtEmCache = null;

const expiraEm = (jwt) => {
  try {
    return JSON.parse(atob(jwt.split('.')[1].replace(/-/g, '+').replace(/_/g, '/'))).exp * 1000;
  } catch {
    return 0;
  }
};
const valido = (jwt) => jwt && expiraEm(jwt) - Date.now() > 60_000;

export const sessaoGuardada = () => ler(CHAVE_SESSAO);

export const voltandoDoLogin = () => new URLSearchParams(location.search).has(PARAMETRO);

export async function entrarComGoogle() {
  const destino = location.origin + location.pathname;
  const resposta = await fetch(`${AUTH_URL}/sign-in/social`, {
    method: 'POST',
    credentials: 'include',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ provider: 'google', callbackURL: destino }),
  });
  const corpo = await resposta.json().catch(() => ({}));
  if (!resposta.ok || !corpo.url) throw new Error(corpo.message ?? 'Não foi possível abrir o login do Google.');
  location.assign(corpo.url);
}

export async function concluirLogin() {
  const url = new URL(location.href);
  const verificador = url.searchParams.get(PARAMETRO);
  url.searchParams.delete(PARAMETRO);
  history.replaceState(history.state, '', url.href);

  const resposta = await fetch(`${AUTH_URL}/get-session?${PARAMETRO}=${encodeURIComponent(verificador)}`, {
    credentials: 'include',
  });
  const jwt = resposta.headers.get('set-auth-jwt') ?? (await jwtDoUsuario());
  if (!resposta.ok || !jwt) throw new Error('O login não terminou. Tente entrar de novo.');
  jwtEmCache = jwt;

  const aparelho = navigator.userAgentData?.platform ?? navigator.platform ?? '';
  const { token, tem_familia: temFamilia } = await rpc('abrir_sessao', { p_aparelho: aparelho }, jwt);
  const sessao = { token, temFamilia };
  await gravar(CHAVE_SESSAO, sessao);
  return sessao;
}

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
  jwtEmCache = null;
  try {
    if (sessao) await rpc('encerrar_sessao', { p_token: sessao.token }, await obterJwt());
    await fetch(`${AUTH_URL}/sign-out`, { method: 'POST', credentials: 'include' });
  } catch {
    // Sem internet: o token some do aparelho do mesmo jeito.
  }
}
