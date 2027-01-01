// Desenhos dos exercícios: um boneco de traço montado a partir de ângulos.
//
// Cada pose diz o ângulo de cada parte do corpo, em graus:
// 0 = para baixo, 90 = para a frente (direita), 180 = para cima, -90 = para trás.
// O boneco é montado a partir do quadril e depois encostado no chão, então
// uma pose só precisa dizer a forma do corpo, não a posição na imagem.
// As partes com "2" são as do lado de trás, desenhadas mais claras.

const MEDIDAS = { tronco: 30, pescoco: 11, braco: 14, antebraco: 14, coxa: 21, canela: 21, pe: 7 };
const EM_PE = { tronco: 180, braco: 12, antebraco: 22, coxa: 0, canela: 0, pe: 90 };
const LARGURA = 160;
const CHAO = 100;

const andar = ([x, y], angulo, comprimento) => {
  const r = (angulo * Math.PI) / 180;
  return [x + Math.sin(r) * comprimento, y + Math.cos(r) * comprimento];
};

function montar(pose) {
  const p = { ...EM_PE, ...pose };
  const lado = (sufixo) => ({
    braco: p[`braco${sufixo}`] ?? p.braco,
    antebraco: p[`antebraco${sufixo}`] ?? p.antebraco,
    coxa: p[`coxa${sufixo}`] ?? p.coxa,
    canela: p[`canela${sufixo}`] ?? p.canela,
    pe: p[`pe${sufixo}`] ?? p.pe,
  });
  const quadril = [0, 0];
  const ombro = andar(quadril, p.tronco, MEDIDAS.tronco);
  const cabeca = andar(ombro, p.cabeca ?? p.tronco, MEDIDAS.pescoco);
  const membros = (l) => {
    const cotovelo = andar(ombro, l.braco, MEDIDAS.braco);
    const mao = andar(cotovelo, l.antebraco, MEDIDAS.antebraco);
    const joelho = andar(quadril, l.coxa, MEDIDAS.coxa);
    const tornozelo = andar(joelho, l.canela, MEDIDAS.canela);
    const ponta = andar(tornozelo, l.pe, MEDIDAS.pe);
    return { cotovelo, mao, joelho, tornozelo, ponta };
  };
  return { quadril, ombro, cabeca, frente: membros(lado('')), tras: membros(lado('2')) };
}

function pontos(corpo) {
  const { frente, tras } = corpo;
  return [corpo.quadril, corpo.ombro, corpo.cabeca, ...Object.values(frente), ...Object.values(tras)];
}

/** Desloca o corpo para ficar centrado e com o ponto mais baixo no chão. */
function assentar(corpo) {
  const todos = pontos(corpo);
  const xs = todos.map(([x]) => x);
  const maxY = Math.max(...todos.map(([, y]) => y), corpo.cabeca[1] + 7);
  const dx = LARGURA / 2 - (Math.min(...xs) + Math.max(...xs)) / 2;
  const dy = CHAO - maxY;
  const mover = ([x, y]) => [x + dx, y + dy];
  const moverMembros = (m) => Object.fromEntries(Object.entries(m).map(([k, v]) => [k, mover(v)]));
  return {
    quadril: mover(corpo.quadril), ombro: mover(corpo.ombro), cabeca: mover(corpo.cabeca),
    frente: moverMembros(corpo.frente), tras: moverMembros(corpo.tras),
  };
}

const f = (n) => Math.round(n * 10) / 10;
const linha = (pts) => `M${pts.map(([x, y]) => `${f(x)} ${f(y)}`).join(' L')}`;

function membrosSvg(m, ombro, quadril) {
  return [
    linha([ombro, m.cotovelo, m.mao]),
    linha([quadril, m.joelho, m.tornozelo, m.ponta]),
  ];
}

function acessorio(tipo, c) {
  const todos = pontos(c);
  if (tipo === 'parede') {
    const x = Math.min(...todos.map(([px]) => px)) - 5;
    return `<path class="fig-objeto" d="M${f(x)} 12 L${f(x)} ${CHAO}"/>`;
  }
  if (tipo === 'apoio') {
    const [x, y] = c.frente.mao;
    return `<rect class="fig-objeto" x="${f(x - 14)}" y="${f(y + 2)}" width="24" height="${f(CHAO - y - 2)}" rx="3"/>`;
  }
  if (tipo === 'circulos') {
    return [c.frente.mao, c.tras.mao]
      .map(([x, y]) => `<circle class="fig-objeto" cx="${f(x)}" cy="${f(y)}" r="6"/>`).join('');
  }
  return '';
}

/** SVG de uma pose, como texto. O traço usa currentColor. */
export function desenharPose(pose) {
  const c = assentar(montar(pose));
  const de = (m, classe) =>
    membrosSvg(m, c.ombro, c.quadril).map((d) => `<path class="${classe}" d="${d}"/>`).join('');
  const tronco = `<path class="fig-corpo" d="${linha([c.quadril, c.ombro])}"/>`;
  const cabeca = `<circle class="fig-corpo fig-cabeca" cx="${f(c.cabeca[0])}" cy="${f(c.cabeca[1])}" r="7"/>`;
  const objetos = (pose.objetos ?? []).map((o) => acessorio(o, c)).join('');
  const classeTras = pose.deFrente ? 'fig-corpo' : 'fig-corpo fig-tras';
  return `<svg viewBox="0 0 ${LARGURA} 110" class="figura" aria-hidden="true">`
    + `<path class="fig-chao" d="M24 ${CHAO + 3} H${LARGURA - 24}"/>`
    + objetos + de(c.tras, classeTras) + tronco + cabeca + de(c.frente, 'fig-corpo')
    + '</svg>';
}

// Poses de cada exercício (1 a 3 quadros).
const deFrente = { deFrente: true, tronco: 180, coxa: -4, coxa2: 4, canela: -4, canela2: 4, braco: -16, braco2: 16, antebraco: -12, antebraco2: 12, pe: -90, pe2: 90 };
const flexaoAlta = { tronco: -100, braco: 0, antebraco: 0, coxa: 80, canela: 80, pe: 170 };
const flexaoBaixa = { tronco: -93, braco: 60, antebraco: -25, coxa: 87, canela: 87, pe: 175 };
const deitado = { tronco: -90, braco: 90, antebraco: 90 };

export const POSES = {
  agachamento: [
    { braco: 90, antebraco: 90 },
    { tronco: 150, coxa: 82, canela: -12, braco: 100, antebraco: 100 },
  ],
  agachamento_isometrico: [
    { tronco: 180, coxa: 90, canela: 0, braco: 60, antebraco: 90, objetos: ['parede'] },
  ],
  afundo: [
    { coxa2: -8, canela2: 0 },
    { coxa: 60, canela: 0, coxa2: -25, canela2: -95, pe2: -175 },
  ],
  ponte_gluteo: [
    { ...deitado, coxa: 125, canela: 40 },
    { ...deitado, tronco: -62, coxa: 100, canela: 15, braco: 62, antebraco: 90 },
  ],
  flexao: [flexaoAlta, flexaoBaixa],
  flexao_joelhos: [
    { ...flexaoAlta, tronco: -108, coxa: 75, canela: 100, pe: 120 },
    { ...flexaoBaixa, tronco: -96, coxa: 84, canela: 100, pe: 120 },
  ],
  flexao_inclinada: [
    { tronco: -142, braco: -8, antebraco: -8, coxa: 40, canela: 40, pe: 140, objetos: ['apoio'] },
    { tronco: -128, braco: 50, antebraco: -60, coxa: 52, canela: 52, pe: 150, objetos: ['apoio'] },
  ],
  prancha: [{ tronco: -96, braco: 0, antebraco: -90, coxa: 85, canela: 85, pe: 175 }],
  prancha_lateral: [{ tronco: -108, braco: 0, antebraco: -90, braco2: 180, antebraco2: 180, coxa: 76, canela: 76, coxa2: 76, canela2: 76, pe: 165, pe2: 165 }],
  abdominal: [
    { ...deitado, coxa: 135, canela: 30 },
    { ...deitado, tronco: -118, braco: 100, antebraco: 100, coxa: 135, canela: 30 },
  ],
  escalador: [
    { ...flexaoAlta, coxa2: -40, canela2: 70 },
    { ...flexaoAlta, coxa: -40, canela: 70, coxa2: 80, canela2: 80, pe2: 170 },
  ],
  polichinelo: [
    deFrente,
    { ...deFrente, braco: -140, antebraco: -165, braco2: 140, antebraco2: 165, coxa: -22, canela: -22, coxa2: 22, canela2: 22 },
  ],
  marcha_no_lugar: [
    { coxa: 95, canela: 0, coxa2: 0, canela2: 0, braco: -30, antebraco: 60, braco2: 30, antebraco2: 100 },
    { coxa: 0, canela: 0, coxa2: 95, canela2: 0, braco2: -30, antebraco2: 60, braco: 30, antebraco: 100 },
  ],
  corrida_parada: [
    { tronco: 172, coxa: 70, canela: -30, coxa2: -8, canela2: 0, braco: -40, antebraco: 60, braco2: 40, antebraco2: 130, pe: 120 },
    { tronco: 172, coxa2: 70, canela2: -30, coxa: -8, canela: 0, braco2: -40, antebraco2: 60, braco: 40, antebraco: 130, pe2: 120 },
  ],
  superman: [
    { tronco: -90, braco: -90, antebraco: -90, coxa: 90, canela: 90, pe: 180 },
    { tronco: -102, braco: -112, antebraco: -115, coxa: 97, canela: 102, pe: 185 },
  ],
  elevacao_panturrilha: [{ braco: 6, antebraco: 6 }, { braco: 6, antebraco: 6, pe: 35, pe2: 35 }],
  elevacao_bracos: [deFrente, { ...deFrente, braco: -170, antebraco: -175, braco2: 170, antebraco2: 175 }],
  rotacao_ombros: [{ ...deFrente, braco: -90, antebraco: -90, braco2: 90, antebraco2: 90, objetos: ['circulos'] }],
  perdigueiro: [
    { tronco: -90, braco: 0, antebraco: 0, coxa: 0, canela: 90, pe: 180 },
    { tronco: -90, cabeca: -75, braco: -108, antebraco: -104, braco2: 0, antebraco2: 0, coxa: 90, canela: 90, pe: 180, coxa2: 0, canela2: 90, pe2: 180 },
  ],
  alongamento_posterior: [{ tronco: 148, coxa: 90, canela: 90, pe: 180, braco: 112, antebraco: 112 }],
};

export const POSE_GENERICA = [{ braco: 30, antebraco: 80 }];

export const posesDe = (codigo) => POSES[codigo] ?? POSE_GENERICA;
