// "Quem vai treinar?": uma fotinha para cada pessoa da família.
import { h } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { svgDe } from '../nucleo/dom.js';
import { avatar } from '../componentes/avatar.js';
import { editarPessoa } from '../componentes/editar-pessoa.js';
import { entrarEmSequencia, flip } from '../nucleo/movimento.js';
import { jornadaDaPessoa } from '../dominio/visao.js';
import { hoje } from '../dominio/datas.js';

function saudacao() {
  const hora = new Date().getHours();
  return hora < 12 ? 'Bom dia' : hora < 18 ? 'Boa tarde' : 'Boa noite';
}

export function telaPerfis({ loja, ir }) {
  const grade = h('div', { class: 'perfis-grade' });
  const botaoNovo = h('button', {
    class: 'perfil-item perfil-novo', type: 'button',
    onclick: () => editarPessoa(null, { ordem: loja.get().dados.pessoas.length }),
  }, h('span', { class: 'perfil-foto-vazia' }, svgDe(ICONES.mais)), h('span', { class: 'perfil-nome' }, 'Adicionar pessoa'));
  const itens = new Map();

  function item(pessoa) {
    const sequencia = h('span', { class: 'perfil-sequencia' });
    const foto = avatar(pessoa, 132, { style: { viewTransitionName: `avatar-${pessoa.id}` } });
    const nome = h('span', { class: 'perfil-nome' });
    const botao = h('button', {
      class: 'perfil-item', type: 'button',
      onclick: () => ir.principal(pessoa.id),
    }, foto, nome, sequencia);
    return { botao, foto, nome, sequencia };
  }

  function atualizar({ dados }) {
    const antes = [...itens.values()].map((i) => i.botao).concat(botaoNovo);
    flip(antes, () => {
      const ids = new Set(dados.pessoas.map((p) => p.id));
      for (const [id, i] of itens) if (!ids.has(id)) { i.botao.remove(); itens.delete(id); }
      const novos = [];
      for (const pessoa of dados.pessoas) {
        if (!itens.has(pessoa.id)) { itens.set(pessoa.id, item(pessoa)); novos.push(itens.get(pessoa.id).botao); }
        const i = itens.get(pessoa.id);
        i.foto.replaceWith((i.foto = avatar(pessoa, 132, { style: { viewTransitionName: `avatar-${pessoa.id}` } })));
        i.nome.textContent = pessoa.nome;
        i.botao.setAttribute('aria-label', `Entrar como ${pessoa.nome}`);
        const dias = jornadaDaPessoa(dados, pessoa.id, hoje()).sequencia;
        i.sequencia.replaceChildren(...(dias ? [svgDe(ICONES.chama), `${dias} ${dias === 1 ? 'dia' : 'dias'}`] : []));
        grade.append(i.botao);
      }
      grade.append(botaoNovo);
      if (antes.length > 1) entrarEmSequencia(novos);
    });
  }

  const titulo = h('div', { class: 'perfis-titulo' },
    h('p', { class: 'sobretitulo' }, saudacao()),
    h('h1', {}, 'Quem vai treinar?'));
  const el = h('main', { class: 'tela tela-perfis' }, titulo, grade);
  return {
    el,
    atualizar,
    aoMostrar: () => entrarEmSequencia([...titulo.children, ...grade.children]),
  };
}
