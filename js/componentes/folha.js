// Folha que sobe de baixo, sobre a tela atual.
import { h } from '../nucleo/dom.js';
import { DURACAO, movimentoReduzido } from '../nucleo/movimento.js';

export function abrirFolha(titulo, conteudo) {
  const anterior = document.activeElement;
  const folha = h('div', { class: 'folha', role: 'dialog', 'aria-modal': 'true', 'aria-label': titulo },
    h('div', { class: 'alca', 'aria-hidden': 'true' }),
    conteudo);
  const fundo = h('div', { class: 'folha-fundo', onclick: (e) => { if (e.target === fundo) fechar(); } }, folha);
  const aoTeclar = (e) => { if (e.key === 'Escape') fechar(); };

  function fechar() {
    fundo.classList.remove('aberta');
    document.removeEventListener('keydown', aoTeclar);
    setTimeout(() => fundo.remove(), movimentoReduzido() ? 0 : DURACAO.longa);
    anterior?.focus?.();
  }

  document.getElementById('app').append(fundo);
  document.addEventListener('keydown', aoTeclar);
  requestAnimationFrame(() => requestAnimationFrame(() => {
    fundo.classList.add('aberta');
    folha.querySelector('input, button')?.focus({ preventScroll: true });
  }));
  return fechar;
}
