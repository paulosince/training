import { h } from '../nucleo/dom.js';
import { entrarComGoogle } from '../dados/autenticacao.js';
import { entrarEmSequencia } from '../nucleo/movimento.js';

export function telaEntrar({ mensagem = '', ocupado = false } = {}) {
  const erro = h('p', { class: 'entrar-erro', role: 'alert' }, mensagem);
  const botao = h('button', {
    class: 'botao botao-principal botao-largo', type: 'button', disabled: ocupado,
    onclick: async () => {
      botao.disabled = true;
      botao.lastChild.textContent = 'Abrindo o Google…';
      try {
        await entrarComGoogle();
      } catch (e) {
        erro.textContent = navigator.onLine ? e.message : 'Sem internet. Conecte-se para entrar.';
        botao.disabled = false;
        botao.lastChild.textContent = 'Entrar com Google';
      }
    },
  }, h('span', { class: 'google-g', 'aria-hidden': 'true' }, 'G'), h('span', {}, ocupado ? 'Entrando…' : 'Entrar com Google'));

  const marca = h('div', { class: 'entrar-marca' },
    h('div', { class: 'entrar-bolinhas', 'aria-hidden': 'true' },
      [0, 1, 2].map((c) => h('span', { class: `cor-${c}` })), h('span', { class: 'vazia' })),
    h('h1', {}, 'Training'),
    h('p', {}, 'O treino da família, um dia depois do outro.'));

  const el = h('main', { class: 'tela tela-entrar' }, marca,
    h('div', { class: 'entrar-acoes' }, botao, erro,
      h('p', { class: 'entrar-nota' }, 'Uma conta para a família. Depois, cada um escolhe o seu perfil.')));
  return { el, aoMostrar: () => entrarEmSequencia([...marca.children, botao]) };
}
