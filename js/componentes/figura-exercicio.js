// Quadros (1 a 3) de como o exercício é feito.
import { h, svgDe } from '../nucleo/dom.js';
import { desenharPose, posesDe } from '../dominio/figuras.js';

export function quadrosDoExercicio(codigo, nome) {
  const poses = posesDe(codigo);
  return h('div', { class: `quadros quadros-${poses.length}`, role: 'img', 'aria-label': `Como fazer: ${nome}` },
    poses.map((pose, i) => h('figure', { class: 'quadro' },
      svgDe(desenharPose(pose)),
      poses.length > 1 ? h('span', { class: 'quadro-numero', 'aria-hidden': 'true' }, String(i + 1)) : null)));
}

export function miniaturaDoExercicio(codigo) {
  const [pose] = posesDe(codigo);
  return h('span', { class: 'miniatura', 'aria-hidden': 'true' }, svgDe(desenharPose(pose)));
}
