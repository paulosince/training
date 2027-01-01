// Conta Google que ainda não faz parte de uma família: entra com um convite.
import { h } from '../nucleo/dom.js';
import { usarConvite, sincronizar, sairDaConta } from '../dados/sincronizacao.js';
import { marcarFamilia } from '../dados/autenticacao.js';

export function telaConvite({ ir }) {
  const codigo = h('input', { type: 'text', inputmode: 'text', autocomplete: 'off', autocapitalize: 'characters', maxlength: 12, placeholder: 'ABCD2345' });
  const aviso = h('p', { class: 'convite-aviso', role: 'alert' });
  const botao = h('button', { class: 'botao botao-principal botao-largo', type: 'submit' }, 'Entrar na família');
  const formulario = h('form', { class: 'convite-form' },
    h('label', { class: 'campo' }, 'Código do convite', codigo), botao, aviso);

  formulario.addEventListener('submit', async (e) => {
    e.preventDefault();
    if (!codigo.value.trim()) return codigo.focus();
    botao.disabled = true;
    try {
      const aceito = await usarConvite(codigo.value);
      if (!aceito) {
        aviso.textContent = 'Esse código não vale mais. Peça um novo a quem já usa o app.';
        return;
      }
      await marcarFamilia();
      await sincronizar();
      ir.perfis();
    } catch (erro) {
      aviso.textContent = erro.semRede ? 'Sem internet. Tente de novo quando conectar.' : 'Não deu certo. Tente de novo.';
    } finally {
      botao.disabled = false;
    }
  });

  const el = h('main', { class: 'tela tela-convite' },
    h('div', { class: 'convite-texto' },
      h('h1', {}, 'Quase lá'),
      h('p', {}, 'Esta conta Google ainda não está numa família. Quem já usa o app gera um convite na aba Perfil; digite o código aqui.')),
    formulario,
    h('button', { class: 'botao botao-texto', type: 'button', onclick: async () => { await sairDaConta(); ir.entrar(); } }, 'Usar outra conta Google'));
  return { el, aoMostrar: () => codigo.focus({ preventScroll: true }) };
}
