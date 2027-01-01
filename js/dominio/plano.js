// Leitura do plano de treino (formato em docs/TRAINING_FORMAT.md).

/** Lista os treinos do plano na ordem em que são feitos. */
export function filaDeTreinos(conteudo) {
  const fila = [];
  (conteudo?.fases ?? []).forEach((fase, indiceFase) => {
    (fase.treinos ?? []).forEach((treino, posicao) => {
      fila.push({
        fase: indiceFase,
        faseNome: fase.nome,
        posicao,
        totalNaFase: fase.treinos.length,
        nome: treino.nome || `Treino ${posicao + 1}`,
        treino,
      });
    });
  });
  return fila;
}

/**
 * Exercícios de um treino prontos para a tela: as voltas de um circuito
 * viram séries a mais do mesmo exercício.
 */
/** Códigos de exercício usados em qualquer um dos planos. */
export function codigosDosPlanos(planos) {
  const codigos = new Set();
  for (const { conteudo } of planos ?? []) {
    for (const fase of conteudo?.fases ?? []) {
      for (const treino of fase.treinos ?? []) {
        for (const ex of treino.exercicios ?? []) codigos.add(ex.codigo);
      }
    }
  }
  return codigos;
}

export function exerciciosDoTreino(treino, catalogo) {
  const voltas = Math.max(1, treino.voltas ?? 1);
  return (treino.exercicios ?? []).map((item, indice) => {
    const info = catalogo.get(item.codigo);
    const tipo = info?.tipo ?? (item.duracao_s ? 'tempo' : 'repeticoes');
    return {
      indice,
      codigo: item.codigo,
      nome: info?.nome ?? item.codigo,
      dica: info?.dica ?? '',
      tipo,
      series: Math.max(1, item.series ?? 1) * voltas,
      repeticoes: item.repeticoes ?? null,
      duracao: item.duracao_s ?? null,
      descanso: item.descanso_s ?? (voltas > 1 ? treino.descanso_entre_voltas_s ?? null : null),
    };
  });
}

export function resumoDoExercicio(ex) {
  const quanto = ex.tipo === 'tempo' ? formatarDuracao(ex.duracao) : String(ex.repeticoes);
  return `${ex.series} × ${quanto}`;
}

export function formatarDuracao(segundos) {
  if (segundos < 60) return `${segundos} s`;
  const m = Math.floor(segundos / 60);
  const s = segundos % 60;
  return s ? `${m} min ${s} s` : `${m} min`;
}

export function formatarRelogio(segundos) {
  const s = Math.max(0, Math.ceil(segundos));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
}
