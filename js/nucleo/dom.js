// Criação de elementos sem framework.

/**
 * h('button', { class: 'x', onclick: fn, 'aria-label': '…' }, 'texto', filho)
 * Propriedades que começam com "on" viram eventos; `dataset` e `style` aceitam objetos.
 */
export function h(tag, props = {}, ...filhos) {
  const el = document.createElement(tag);
  for (const [chave, valor] of Object.entries(props ?? {})) {
    if (valor == null || valor === false) continue;
    if (chave.startsWith('on') && typeof valor === 'function') el.addEventListener(chave.slice(2), valor);
    else if (chave === 'dataset') Object.assign(el.dataset, valor);
    else if (chave === 'style' && typeof valor === 'object') {
      for (const [nome, v] of Object.entries(valor)) {
        if (nome.startsWith('--')) el.style.setProperty(nome, v); else el.style[nome] = v;
      }
    }
    else if (chave === 'class') el.className = valor;
    else if (chave in el && typeof valor !== 'string') el[chave] = valor;
    else el.setAttribute(chave, valor === true ? '' : valor);
  }
  anexar(el, filhos);
  return el;
}

export function anexar(el, filhos) {
  for (const filho of filhos.flat(Infinity)) {
    if (filho == null || filho === false) continue;
    el.append(filho instanceof Node ? filho : document.createTextNode(String(filho)));
  }
  return el;
}

/** Elemento a partir de um SVG estático do próprio app (nunca texto do usuário). */
export function svgDe(texto) {
  const t = document.createElement('template');
  t.innerHTML = texto.trim();
  return t.content.firstElementChild;
}

export function trocarFilhos(el, ...filhos) {
  el.replaceChildren();
  return anexar(el, filhos);
}
