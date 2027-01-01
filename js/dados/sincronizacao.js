// Dados da família guardados no aparelho e acertados com o banco.
//
// - "retrato": a última cópia que veio do banco (função estado).
// - "fila": o que foi feito sem internet e ainda não subiu.
// O app sempre mostra retrato + fila, então nada espera a internet.
import { rpc } from './api.js';
import { ler, gravar, limparTudo } from './armazenamento.js';
import { obterJwt, sessaoGuardada, sair } from './autenticacao.js';

const VAZIO = { pessoas: [], exercicios: [], planos: [], treinos_feitos: [] };
const ouvintes = new Set();
let retrato = VAZIO;
let fila = [];
let enviando = null;
let situacao = { online: navigator.onLine, sincronizado: false, erro: null };

const aplicadores = {
  registrar_treino(dados, a) {
    if (dados.treinos_feitos.some((f) => f.id === a.p_id)) return dados;
    return {
      ...dados,
      treinos_feitos: [...dados.treinos_feitos, {
        id: a.p_id, pessoa_id: a.p_pessoa, plano_id: a.p_plano, fase: a.p_fase,
        posicao: a.p_posicao, dia: a.p_dia, feito_em: a.p_feito_em, series: a.p_series,
      }],
    };
  },
  salvar_pessoa(dados, a) {
    const pessoa = {
      id: a.p_id, nome: a.p_nome, cor: a.p_cor, foto: a.p_foto,
      dias_descanso: a.p_dias_descanso, ordem: a.p_ordem,
    };
    const existe = dados.pessoas.some((p) => p.id === a.p_id);
    return {
      ...dados,
      pessoas: existe
        ? dados.pessoas.map((p) => (p.id === a.p_id ? { ...p, ...pessoa } : p))
        : [...dados.pessoas, pessoa],
    };
  },
};

export function dadosAtuais() {
  return fila.reduce((dados, op) => aplicadores[op.nome](dados, op.argumentos), retrato);
}

export const situacaoAtual = () => ({ ...situacao, pendentes: fila.length });

function avisar() {
  const dados = dadosAtuais();
  const s = situacaoAtual();
  ouvintes.forEach((fn) => fn(dados, s));
}

export function ouvirDados(fn) {
  ouvintes.add(fn);
  return () => ouvintes.delete(fn);
}

export async function carregarDoAparelho() {
  retrato = (await ler('retrato')) ?? VAZIO;
  fila = (await ler('fila')) ?? [];
  avisar();
}

async function chamar(nome, argumentos) {
  const sessao = await sessaoGuardada();
  if (!sessao) throw new Error('sem_sessao');
  return rpc(nome, { p_token: sessao.token, ...argumentos }, await obterJwt());
}

/** Sobe a fila e baixa o retrato. Erros de rede só deixam tudo para depois. */
export function sincronizar() {
  enviando ??= (async () => {
    try {
      while (fila.length) {
        const [op] = fila;
        try {
          await chamar(op.nome, op.argumentos);
        } catch (erro) {
          // Recusado pelo banco (não é falta de internet): não trava a fila.
          const recusado = erro.status >= 400 && erro.status < 500 && !erro.sessaoInvalida && !erro.semFamilia;
          if (!recusado) throw erro;
          console.warn('Operação recusada pelo banco', op.nome, erro.message);
        }
        fila = fila.slice(1);
        await gravar('fila', fila);
      }
      retrato = { ...VAZIO, ...(await chamar('estado', {})) };
      await gravar('retrato', retrato);
      situacao = { online: true, sincronizado: true, erro: null };
    } catch (erro) {
      situacao = { online: !erro.semRede && navigator.onLine, sincronizado: false, erro };
      if (erro.sessaoInvalida || erro.semFamilia) throw erro;
    } finally {
      enviando = null;
      avisar();
    }
  })();
  return enviando;
}

async function enfileirar(nome, argumentos) {
  fila = [...fila, { nome, argumentos }];
  await gravar('fila', fila);
  avisar();
  sincronizar().catch(() => {});
}

export function registrarTreino({ pessoa, plano, fase, posicao, dia, series }) {
  return enfileirar('registrar_treino', {
    p_id: crypto.randomUUID(), p_pessoa: pessoa, p_plano: plano, p_fase: fase,
    p_posicao: posicao, p_dia: dia, p_feito_em: new Date().toISOString(), p_series: series,
  });
}

export function salvarPessoa(pessoa) {
  return enfileirar('salvar_pessoa', {
    p_id: pessoa.id ?? crypto.randomUUID(), p_nome: pessoa.nome, p_cor: pessoa.cor,
    p_foto: pessoa.foto ?? null, p_dias_descanso: pessoa.dias_descanso, p_ordem: pessoa.ordem ?? 0,
  });
}

/**
 * Apaga do aparelho tudo o que é da família: retrato, fila, progresso e
 * sessão. Usado ao sair e antes de entrar com outra conta, para os dados de
 * uma família nunca aparecerem nem subirem na conta de outra.
 */
export async function esquecerDados() {
  retrato = VAZIO;
  fila = [];
  situacao = { online: navigator.onLine, sincronizado: false, erro: null };
  await limparTudo();
  localStorage.removeItem('training.pessoa');
  avisar();
}

/** Sai da conta. Antes, tenta subir o que ainda está na fila. */
export async function sairDaConta({ subirAntes = true } = {}) {
  if (subirAntes && fila.length) await sincronizar().catch(() => {});
  await sair();
  await esquecerDados();
}

export const criarConvite = () => chamar('criar_convite', {});
export const usarConvite = (codigo) => chamar('usar_convite', { p_codigo: codigo });

addEventListener('online', () => sincronizar().catch(() => {}));
addEventListener('offline', () => {
  situacao = { ...situacao, online: false };
  avisar();
});
document.addEventListener('visibilitychange', () => {
  if (document.visibilityState === 'visible') sincronizar().catch(() => {});
});

// Progresso do treino em andamento (séries marcadas), só no aparelho.
const chaveProgresso = (pessoa, dia) => `progresso:${pessoa}:${dia}`;
export const lerProgresso = async (pessoa, dia) => (await ler(chaveProgresso(pessoa, dia))) ?? {};
export const gravarProgresso = (pessoa, dia, progresso) => gravar(chaveProgresso(pessoa, dia), progresso);
