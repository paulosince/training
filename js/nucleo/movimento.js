// Movimento: nada surge nem some do nada. Trocas de tela deslizam, listas
// reorganizam com FLIP e tudo respeita "reduzir movimento" do aparelho.

const consulta = matchMedia('(prefers-reduced-motion: reduce)');
export const movimentoReduzido = () => consulta.matches;

export const DURACAO = { curta: 220, media: 380, longa: 560 };
export const CURVA = 'cubic-bezier(.2,.8,.2,1)';

/**
 * Troca o conteúdo da tela com a View Transitions API quando existe.
 * `direcao` ('frente' | 'tras') escolhe o sentido do deslizamento.
 */
export async function trocarTela(atualizar, direcao = 'frente') {
  document.documentElement.dataset.direcao = direcao;
  if (!document.startViewTransition || movimentoReduzido()) {
    await atualizar();
    return;
  }
  const transicao = document.startViewTransition(atualizar);
  // Uma troca que começa antes da anterior acabar pula a animação da anterior: não é erro.
  transicao.ready.catch(() => {});
  await transicao.finished.catch(() => {});
}

/** Anima elementos da posição antiga para a nova (First, Last, Invert, Play). */
export function flip(elementos, mudar) {
  const antes = new Map(elementos.map((el) => [el, el.getBoundingClientRect()]));
  mudar();
  if (movimentoReduzido()) return;
  for (const [el, a] of antes) {
    if (!el.isConnected) continue;
    const d = el.getBoundingClientRect();
    const dx = a.left - d.left;
    const dy = a.top - d.top;
    if (!dx && !dy) continue;
    el.animate(
      [{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'none' }],
      { duration: DURACAO.media, easing: CURVA },
    );
  }
}

/** Entrada deslizando de baixo, em sequência (para listas que chegam). */
export function entrarEmSequencia(elementos, atraso = 45) {
  if (movimentoReduzido()) return;
  elementos.forEach((el, i) => {
    el.animate(
      [{ transform: 'translateY(24px)', opacity: 0 }, { transform: 'none', opacity: 1 }],
      { duration: DURACAO.longa, delay: i * atraso, easing: CURVA, fill: 'backwards' },
    );
  });
}

/** Número que rola como um odômetro quando muda. */
export function rolarNumero(el, novo) {
  const antigo = el.textContent;
  const texto = String(novo);
  if (antigo === texto) return;
  el.textContent = texto;
  if (movimentoReduzido() || antigo === '') return;
  const subindo = Number(texto) >= Number(antigo);
  el.animate(
    [{ transform: `translateY(${subindo ? 40 : -40}%)`, opacity: 0.2 }, { transform: 'none', opacity: 1 }],
    { duration: DURACAO.media, easing: CURVA },
  );
}

export function vibrar(padrao = 12) {
  navigator.vibrate?.(padrao);
}
