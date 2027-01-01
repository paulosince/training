// Regras da Jornada: sequência (streak), congelamentos, recuperação e a
// projeção dos treinos no calendário. Funções puras, para poder testar.
//
// - O treino não tem dia marcado: o app encaixa a fila do plano nos dias que
//   não são de descanso. Dia perdido empurra a fase; nenhum treino é pulado.
// - Até 3 dias perdidos por semana (domingo a sábado) são cobertos por
//   congelamento e não quebram a sequência.
// - Se a sequência zera, dá para recuperá-la uma vez em até 7 dias fazendo
//   dois treinos no mesmo dia, com pelo menos 4 horas entre eles.

import { diaDaSemana, inicioDaSemana, menor, maior, somarDias } from './datas.js';
import { filaDeTreinos } from './plano.js';

export const CONGELAMENTOS_POR_SEMANA = 3;
export const INTERVALO_RECUPERACAO_MS = 4 * 60 * 60 * 1000;
export const DIAS_PARA_RECUPERAR = 7;

export function calcularJornada({ planos, feitos, diasDescanso, hoje }) {
  const versoes = [...planos].sort((a, b) => a.criado_em.localeCompare(b.criado_em));
  const filas = new Map(versoes.map((v) => [v.id, filaDeTreinos(v.conteudo)]));
  const descansa = (dia) => diasDescanso.includes(diaDaSemana(dia));
  const feitosOrdenados = [...feitos].sort((a, b) => a.feito_em.localeCompare(b.feito_em));
  const feitosPorDia = agrupar(feitosOrdenados, (f) => f.dia);
  const dias = new Map();

  const versaoNoDia = (dia) => {
    let atual = null;
    for (const v of versoes) if (v.inicio <= dia) atual = v;
    return atual;
  };
  const feitosDaVersaoAntes = (versao, dia) =>
    feitosOrdenados.filter((f) => f.plano_id === versao.id && f.dia < dia).length;
  const proximoNoDia = (dia) => {
    const versao = versaoNoDia(dia);
    if (!versao) return null;
    return filas.get(versao.id)[feitosDaVersaoAntes(versao, dia)] ?? null;
  };

  let sequencia = 0;
  let pendente = null;
  const congeladosNaSemana = new Map();
  const primeiroDia = versoes.length
    ? menor(versoes[0].inicio, feitosOrdenados[0]?.dia ?? versoes[0].inicio)
    : feitosOrdenados[0]?.dia ?? null;

  // Passado: do começo até hoje (hoje só conta se já tem treino).
  for (let dia = primeiroDia; dia && dia <= hoje; dia = somarDias(dia, 1)) {
    if (pendente && dia > pendente.prazo) pendente = null;
    const doDia = feitosPorDia.get(dia) ?? [];
    if (doDia.length) {
      sequencia += 1;
      const primeiro = Date.parse(doDia[0].feito_em);
      const ultimo = Date.parse(doDia[doDia.length - 1].feito_em);
      if (pendente && doDia.length >= 2 && ultimo - primeiro >= INTERVALO_RECUPERACAO_MS) {
        sequencia += pendente.sequenciaPerdida;
        pendente = null;
      }
      const f = doDia[0];
      const versao = versoes.find((v) => v.id === f.plano_id);
      dias.set(dia, {
        tipo: 'treino',
        feito: true,
        quantidade: doDia.length,
        fase: f.fase,
        faseNome: versao?.conteudo?.fases?.[f.fase]?.nome ?? '',
      });
    } else if (descansa(dia)) {
      if (versaoNoDia(dia)) dias.set(dia, { tipo: 'descanso', fase: proximoNoDia(dia)?.fase ?? null });
    } else if (dia < hoje) {
      const devido = proximoNoDia(dia);
      if (devido) {
        const semana = inicioDaSemana(dia);
        const usados = congeladosNaSemana.get(semana) ?? 0;
        if (usados < CONGELAMENTOS_POR_SEMANA) {
          congeladosNaSemana.set(semana, usados + 1);
          dias.set(dia, { tipo: 'congelado', fase: devido.fase });
        } else {
          dias.set(dia, { tipo: 'perdido', fase: devido.fase });
          if (sequencia > 0) {
            pendente = { sequenciaPerdida: sequencia, prazo: somarDias(dia, DIAS_PARA_RECUPERAR) };
          }
          sequencia = 0;
        }
      }
    }
  }

  // Futuro: a fila do plano em uso, a partir de hoje.
  const atual = versoes.at(-1) ?? null;
  const fila = atual ? filas.get(atual.id) : [];
  const feitosHoje = feitosPorDia.get(hoje) ?? [];
  let indice = atual ? feitosOrdenados.filter((f) => f.plano_id === atual.id).length : 0;
  const proximo = atual && indice < fila.length ? { plano: atual, ...fila[indice] } : null;
  let ultimoProjetado = hoje;
  if (atual) {
    let dia = maior(hoje, atual.inicio);
    if (dia === hoje && feitosHoje.length) dia = somarDias(dia, 1);
    while (indice < fila.length) {
      if (descansa(dia)) {
        dias.set(dia, { tipo: 'descanso', fase: fila[indice].fase });
      } else {
        const item = fila[indice];
        dias.set(dia, {
          tipo: 'treino', feito: false, quantidade: 0,
          fase: item.fase, faseNome: item.faseNome, hoje: dia === hoje,
        });
        indice += 1;
      }
      ultimoProjetado = dia;
      dia = somarDias(dia, 1);
    }
  }

  return {
    dias,
    sequencia,
    congelamentosRestantes:
      CONGELAMENTOS_POR_SEMANA - (congeladosNaSemana.get(inicioDaSemana(hoje)) ?? 0),
    recuperacao: pendente,
    proximo,
    feitosHoje,
    inicio: primeiroDia,
    fim: ultimoProjetado,
    /** Situação de qualquer dia, inclusive fora do intervalo calculado. */
    diaDe(dia) {
      if (dias.has(dia)) return dias.get(dia);
      if (primeiroDia && dia >= primeiroDia && descansa(dia)) return { tipo: 'descanso', fase: null };
      return null;
    },
  };
}

function agrupar(lista, chave) {
  const mapa = new Map();
  for (const item of lista) {
    const k = chave(item);
    if (!mapa.has(k)) mapa.set(k, []);
    mapa.get(k).push(item);
  }
  return mapa;
}
