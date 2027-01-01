import { h } from '../nucleo/dom.js';

export function avatar(pessoa, tamanho = 44, extra = {}) {
  const el = h('span', { ...extra, class: `avatar cor-${pessoa.cor ?? 0} ${extra.class ?? ''}`, style: { '--tam': `${tamanho}px` } });
  atualizarAvatar(el, pessoa);
  return el;
}

export function atualizarAvatar(el, pessoa) {
  el.className = el.className.replace(/cor-\d/, `cor-${pessoa.cor ?? 0}`);
  el.replaceChildren(
    pessoa.foto
      ? h('img', { src: pessoa.foto, alt: '' })
      : (pessoa.nome?.trim()[0] ?? '?').toUpperCase(),
  );
}
