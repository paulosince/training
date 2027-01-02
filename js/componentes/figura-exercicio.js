// Quadros (1 a 3) de como o exercício é feito.
//
// As imagens ficam em imagens/exercicios/ e a lista diz quais arquivos cada
// exercício mostra. Aceita SVG, PNG, JPG, GIF e WebP (animados também) e
// vídeos curtos MP4 ou WebM, que tocam mudos e em repetição. Um exercício
// fora da lista ganha um boneco desenhado na hora.
import { h, svgDe } from '../nucleo/dom.js';
import { desenharPose, POSES } from '../dominio/figuras.js';
import { MASSINHA } from '../dominio/massinha.js';

const PASTA = 'imagens/exercicios/';
const VIDEO = /\.(mp4|webm)$/i;
let lista = {};

/** Carrega a lista uma vez, ao abrir o app. Sem ela, o app usa os bonecos. */
export async function prepararImagens() {
  try {
    const resposta = await fetch(`${PASTA}lista.json`);
    if (resposta.ok) {
      lista = await resposta.json();
      // Se a lista chegou depois dos dados, baixa agora as imagens dos planos.
      if (ultimosCodigos.length) guardarImagens(ultimosCodigos);
    }
  } catch {
    // sem lista: bonecos desenhados na hora
  }
}

const guardadas = new Set();
let ultimosCodigos = [];

// Um service worker novo apaga o que o antigo guardou: baixa de novo.
navigator.serviceWorker?.addEventListener('controllerchange', () => {
  guardadas.clear();
  guardarImagens(ultimosCodigos);
});

/**
 * Baixa em segundo plano as imagens dos exercícios dos planos, para o
 * service worker guardá-las e o treino abrir sem internet. Só baixa o que os
 * planos usam, porque GIFs e vídeos podem ser pesados.
 */
export function guardarImagens(codigos) {
  ultimosCodigos = [...codigos];
  // Sem service worker no controle, o download não ficaria guardado.
  if (!navigator.onLine || !navigator.serviceWorker?.controller) return;
  for (const codigo of codigos) {
    for (const arquivo of MASSINHA[codigo] ? [MASSINHA[codigo].arquivo] : (lista[codigo] ?? [])) {
      if (guardadas.has(arquivo)) continue;
      guardadas.add(arquivo);
      fetch(PASTA + arquivo).catch(() => guardadas.delete(arquivo));
    }
  }
}

// Vídeo toca quando aparece na tela e pausa quando sai, inclusive quando o
// cartão é movido na página (mover um vídeo o pausa).
const vigia = 'IntersectionObserver' in window
  ? new IntersectionObserver((entradas) => {
    for (const { target, isIntersecting } of entradas) {
      if (isIntersecting) target.play().catch(() => {});
      else target.pause();
    }
  }, { threshold: 0.25 })
  : null;

function video(src) {
  // mudo e em linha antes do src, senão o iPhone não toca sozinho
  const el = h('video', { muted: true, defaultMuted: true, playsinline: true, loop: true, autoplay: true, preload: 'auto', class: 'midia', src });
  vigia?.observe(el);
  return el;
}

function midia(arquivo) {
  const src = PASTA + arquivo;
  return VIDEO.test(arquivo) ? video(src) : h('img', { src, alt: '', decoding: 'async', class: 'midia' });
}

function quadrosMassinha(guia) {
  const src = PASTA + guia.arquivo;
  return guia.etapas.map((etapa, i) => h('div', { class: 'pose-massinha', role: 'img', 'aria-label': etapa,
    style: { backgroundImage: `url("${src}")`, backgroundSize: `${100*guia.etapas.length}% 100%`,
      backgroundPosition: `${100*i/(guia.etapas.length-1)}% center`, aspectRatio: String(guia.proporcao) } }));
}

function quadros(codigo) {
  if (MASSINHA[codigo]) return quadrosMassinha(MASSINHA[codigo]);
  const arquivos = lista[codigo];
  return arquivos?.length
    ? arquivos.map(midia)
    : POSES[codigo]?.map((pose) => svgDe(desenharPose(pose))) || [h('p', { class: 'guia-indisponivel' }, 'Demonstração ainda indisponível. Peça ao instrutor.')];
}

export function quadrosDoExercicio(codigo, nome) {
  const itens = quadros(codigo);
  const guia = MASSINHA[codigo];
  return h('div', { class: `quadros quadros-${itens.length}${guia ? ' quadros-massinha' : ''}`, role: 'img', 'aria-label': `Como fazer: ${nome}` },
    itens.map((item, i) => h('figure', { class: 'quadro' },
      item,
      guia ? h('figcaption', { class: 'etapa-massinha' }, guia.etapas[i]) : (itens.length > 1 ? h('span', { class: 'quadro-numero', 'aria-hidden': 'true' }, String(i + 1)) : null))));
}

export function miniaturaDoExercicio(codigo) {
  return h('span', { class: 'miniatura', 'aria-hidden': 'true' }, quadros(codigo)[0]);
}
