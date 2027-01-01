// Tela da pessoa: três abas que deslizam de lado, com a barra embaixo.
import { h, svgDe } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { movimentoReduzido } from '../nucleo/movimento.js';
import { abaCalendario } from './aba-calendario.js';
import { abaTreino } from './aba-treino.js';
import { abaPerfil } from './aba-perfil.js';
import { jornadaDaPessoa } from '../dominio/visao.js';
import { hoje } from '../dominio/datas.js';

const ABAS = [
  { id: 'calendario', rotulo: 'Calendário', icone: ICONES.calendario },
  { id: 'treino', rotulo: 'Treino', icone: ICONES.treino },
  { id: 'perfil', rotulo: 'Perfil', icone: ICONES.perfil },
];

export function telaPrincipal({ pessoaId, ir, abaInicial = 'calendario' }) {
  const calendario = abaCalendario({ ir, aoAbrirTreino:()=>irPara('treino') });
  const treino = abaTreino({ ir, aoConcluir: () => irPara('calendario', () => calendario.irParaHoje(true)) });
  const perfil = abaPerfil({ ir });
  const abas = [calendario, treino, perfil];

  const trilho = h('div', { class: 'trilho' }, abas.map((a) => a.el));
  const pilula = h('span', { class: 'pilula', 'aria-hidden': 'true' });
  const botoes = ABAS.map((aba, i) => h('button', {
    type: 'button', role: 'tab', 'aria-selected': 'false', 'aria-controls': `aba-${aba.id}`,
    onclick: () => irPara(aba.id),
  }, svgDe(aba.icone), aba.rotulo));
  abas.forEach((a, i) => Object.assign(a.el, { id: `aba-${ABAS[i].id}`, role: 'tabpanel' }));
  const barra = h('nav', { class: 'barra-abas', role: 'tablist', 'aria-label': 'Abas' }, pilula, botoes);
  const el = h('main', { class: 'tela tela-principal' }, trilho, barra);

  let indiceAtual = -1;
  function marcar(indice) {
    if (indice === indiceAtual) return;
    indiceAtual = indice;
    botoes.forEach((b, i) => b.setAttribute('aria-selected', String(i === indice)));
    treino.visivel(indice === 1);
  }

  // A pílula acompanha o dedo enquanto o trilho desliza.
  trilho.addEventListener('scroll', () => {
    const progresso = trilho.scrollLeft / trilho.clientWidth;
    barra.style.setProperty('--progresso', progresso);
    marcar(Math.round(progresso));
  }, { passive: true });

  function irPara(id, depois) {
    const indice = ABAS.findIndex((a) => a.id === id);
    trilho.scrollTo({ left: indice * trilho.clientWidth, behavior: movimentoReduzido() ? 'instant' : 'smooth' });
    marcar(indice);
    if (depois) setTimeout(depois, movimentoReduzido() ? 0 : 450);
  }

  return {
    el,
    pessoaId,
    atualizar({ dados, situacao }) {
      const pessoa = dados.pessoas.find((p) => p.id === pessoaId);
      if (!pessoa) return ir.perfis();
      const estado = { pessoa, dados, situacao, jornada: jornadaDaPessoa(dados, pessoaId, hoje()) };
      abas.forEach((a) => a.atualizar(estado));
    },
    aoMostrar() {
      calendario.montar();
      const indice = ABAS.findIndex((a) => a.id === abaInicial);
      trilho.scrollLeft = indice * trilho.clientWidth;
      barra.style.setProperty('--progresso', indice);
      marcar(indice);
      calendario.irParaHoje();
    },
    desmontar: () => abas.forEach((a) => a.desmontar?.()),
  };
}
