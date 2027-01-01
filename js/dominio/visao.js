// Junta os dados de uma pessoa para as telas.
import { calcularJornada } from './jornada.js';

export function jornadaDaPessoa(dados, pessoaId, hoje) {
  const pessoa = dados.pessoas.find((p) => p.id === pessoaId);
  return calcularJornada({
    planos: dados.planos.filter((p) => p.pessoa_id === pessoaId),
    feitos: dados.treinos_feitos.filter((f) => f.pessoa_id === pessoaId),
    diasDescanso: pessoa?.dias_descanso ?? [0],
    hoje,
  });
}

export const catalogoDe = (dados) => new Map(dados.exercicios.map((e) => [e.codigo, e]));

/** 5 cores para as fases, repetindo se o plano tiver mais. */
export const corDaFase = (fase) => `cor-${[0, 1, 2, 3, 4][fase % 5]}`;
