// Cronômetro de uma série por tempo: anel que gira, iniciar, pausar, continuar.
import { h, svgDe } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { formatarRelogio } from '../dominio/plano.js';
import { vibrar } from '../nucleo/movimento.js';

const RAIO = 54;
const VOLTA = 2 * Math.PI * RAIO;

export function cronometro({ duracao, aoTerminar }) {
  let acumulado = 0;
  let inicio = null;
  let quadro = null;
  let avisados = new Set();

  const arco = svgDe(`<svg viewBox="0 0 128 128" class="anel" aria-hidden="true">
    <circle class="anel-fundo" cx="64" cy="64" r="${RAIO}"/>
    <circle class="anel-frente" cx="64" cy="64" r="${RAIO}" stroke-dasharray="${VOLTA}" stroke-dashoffset="${VOLTA}" transform="rotate(-90 64 64)"/>
  </svg>`);
  const frente = arco.querySelector('.anel-frente');
  const relogio = h('span', { class: 'relogio', role: 'timer', 'aria-live': 'off' }, formatarRelogio(duracao));
  const botao = h('button', { class: 'botao botao-cor cronometro-botao', type: 'button', onclick: alternar });
  const el = h('div', { class: 'cronometro' }, h('div', { class: 'anel-caixa' }, arco, relogio), botao);

  const decorrido = () => acumulado + (inicio ? (performance.now() - inicio) / 1000 : 0);

  function desenhar() {
    const t = Math.min(decorrido(), duracao);
    frente.style.strokeDashoffset = String(VOLTA * (1 - t / duracao));
    relogio.textContent = formatarRelogio(duracao - t);
    const faltam = Math.ceil(duracao - t);
    if (inicio && faltam <= 3 && faltam > 0 && !avisados.has(faltam)) {
      avisados.add(faltam);
      vibrar(20);
    }
    if (t >= duracao && inicio) return terminar();
    if (inicio) quadro = requestAnimationFrame(desenhar);
  }

  function rotular() {
    const rodando = Boolean(inicio);
    const texto = rodando ? 'Pausar' : acumulado > 0 ? 'Continuar' : 'Iniciar';
    botao.replaceChildren(svgDe(rodando ? ICONES.pausa : ICONES.play), texto);
    botao.classList.toggle('rodando', rodando);
  }

  function alternar() {
    if (inicio) {
      acumulado = decorrido();
      inicio = null;
      cancelAnimationFrame(quadro);
    } else {
      inicio = performance.now();
      quadro = requestAnimationFrame(desenhar);
    }
    rotular();
  }

  function terminar() {
    inicio = null;
    acumulado = 0;
    avisados = new Set();
    vibrar([40, 60, 40]);
    rotular();
    aoTerminar?.();
    requestAnimationFrame(() => { frente.style.strokeDashoffset = String(VOLTA); relogio.textContent = formatarRelogio(duracao); });
  }

  rotular();
  return { el, parar: () => { cancelAnimationFrame(quadro); inicio = null; } };
}
