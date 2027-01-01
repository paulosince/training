// Aba Calendário: sequência, congelamentos e o calendário vertical sem fim.
import { h, svgDe } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { rolarNumero } from '../nucleo/movimento.js';
import { avatar } from '../componentes/avatar.js';
import { corDaFase } from '../dominio/visao.js';
import { CONGELAMENTOS_POR_SEMANA } from '../dominio/jornada.js';
import {
  diasDoMes, diaDaSemana, hoje as hojeChave, mesDe, nomeDoMes, somarMeses, descreverDia, dataDe,
} from '../dominio/datas.js';

const MESES_INICIAIS = { antes: 2, depois: 3 };
const MESES_POR_VEZ = 2;
const SIGLAS = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

export function abaCalendario({ ir, aoAbrirTreino }) {
  const numero = h('span', { class: 'sequencia-numero' }, '');
  const rotulo = h('span', { class: 'sequencia-rotulo' }, 'dias seguidos');
  const gelos = h('div', { class: 'gelos' }, Array.from({ length: CONGELAMENTOS_POR_SEMANA }, () => svgDe(ICONES.gelo)));
  const gelosRotulo = h('span', { class: 'gelos-rotulo' });
  const lugarAvatar = h('button', { class: 'botao-avatar', type: 'button', 'aria-label': 'Trocar de perfil', onclick: () => ir.perfis() });
  const recuperacao = h('p', { class: 'recuperacao', hidden: true });
  const fase = h('div', { class: 'cartao-fase' });
  const atalhoHoje=h('button',{type:'button',class:'botao atalho-treino',onclick:()=>aoAbrirTreino()},'Abrir treino de hoje');

  const cabecalho = h('header', { class: 'calendario-topo' },
    h('div', { class: 'sequencia' },
      h('div', { class: 'sequencia-linha' }, svgDe(ICONES.chama), h('span', { class: 'sequencia-janela' }, numero)),
      rotulo),
    h('div', { class: 'topo-direita' }, lugarAvatar, h('div', { class: 'gelos-caixa' }, gelos, gelosRotulo)));

  const legenda = h('ul', { class: 'legenda', 'aria-label': 'Legenda' },
    [['feito', 'Feito'], ['congelado', 'Congelado'], ['hoje', 'Hoje'], ['pendente', 'A fazer'], ['descanso', 'Descanso']]
      .map(([tipo, texto]) => h('li', {}, h('span', { class: `legenda-marca legenda-${tipo}` }), texto)));

  const meses = h('div', { class: 'meses' });
  const sentinelaTopo = h('div', { class: 'sentinela', 'aria-hidden': 'true' });
  const sentinelaFim = h('div', { class: 'sentinela', 'aria-hidden': 'true' });
  const rolagem = h('div', { class: 'meses-rolagem' }, sentinelaTopo, meses, sentinelaFim);
  const aba = h('section', { class: 'aba aba-calendario', 'aria-label': 'Calendário' },
    h('div', { class: 'calendario-fixo' }, cabecalho, recuperacao, fase, atalhoHoje, legenda), rolagem);

  const montados = new Map(); // "ano-mes" -> { el, celulas: Map(dia -> el) }
  let primeiro;
  let ultimo;
  let jornada = null;
  let hoje = hojeChave();

  function montarMes(m) {
    const chave = `${m.ano}-${m.mes}`;
    const dias = diasDoMes(m);
    const grade = h('div', { class: 'mes-grade', role: 'grid' });
    const celulas = new Map();
    for (let i = 0; i < diaDaSemana(dias[0]); i++) grade.append(h('span', { class: 'dia vazio', 'aria-hidden': 'true' }));
    for (const dia of dias) {
      const faixa = h('span', { class: 'faixa', 'aria-hidden': 'true' });
      const bola = h('span', { class: 'bola' }, String(dataDe(dia).getDate()));
      const celula = h('span', { class: 'dia', role: 'gridcell', dataset: { dia } }, faixa, bola);celula.addEventListener('click',()=>{if(dia===hoje)aoAbrirTreino()});celula.addEventListener('keydown',e=>{if(dia===hoje&&['Enter',' '].includes(e.key)){e.preventDefault();aoAbrirTreino()}});
      celulas.set(dia, celula);
      grade.append(celula);
    }
    const subtitulo = h('span', { class: 'mes-fases' });
    const el = h('section', { class: 'mes', dataset: { mes: chave } },
      h('div', { class: 'mes-titulo' },
        h('h2', {}, `${nomeDoMes(m.mes)[0].toUpperCase()}${nomeDoMes(m.mes).slice(1)} ${m.ano}`), subtitulo),
      h('div', { class: 'mes-semana', 'aria-hidden': 'true' }, SIGLAS.map((s) => h('span', {}, s))),
      grade);
    const registro = { el, celulas, subtitulo, dias };
    montados.set(chave, registro);
    pintarMes(registro);
    return el;
  }

  function pintarMes({ celulas, subtitulo, dias }) {
    const fases = new Set();
    for (const dia of dias) {
      const info = jornada?.diaDe(dia) ?? null;
      const celula = celulas.get(dia);
      const tipo = !info ? 'nada'
        : info.tipo === 'treino' ? (info.feito ? 'feito' : 'pendente')
          : info.tipo;
      const anterior = dia === dias[0] || diaDaSemana(dia) === 0 ? null : jornada?.diaDe(dias[dias.indexOf(dia) - 1]);
      const seguinte = dia === dias.at(-1) || diaDaSemana(dia) === 6 ? null : jornada?.diaDe(dias[dias.indexOf(dia) + 1]);
      const temFase = info?.fase != null;
      if (info?.faseNome) fases.add(info.faseNome);
      celula.className = [
        'dia', `dia-${tipo}`, dia === hoje ? 'dia-hoje' : '', dia < hoje ? 'dia-passado' : '',
        temFase ? `com-faixa ${corDaFase(info.fase)}` : '',
        temFase && anterior?.fase !== info.fase ? 'faixa-inicio' : '',
        temFase && seguinte?.fase !== info.fase ? 'faixa-fim' : '',
      ].filter(Boolean).join(' ');
      celula.setAttribute('aria-label', `${descreverDia(dia)}: ${descricao(tipo, info)}`);
      if(dia===hoje){celula.setAttribute('aria-current','date');celula.tabIndex=0;}else{celula.removeAttribute('aria-current');celula.tabIndex=-1;}
    }
    subtitulo.textContent = [...fases].join(' · ');
  }

  const descricao = (tipo, info) => ({
    feito: `treino feito${info?.quantidade > 1 ? ` (${info.quantidade})` : ''}`,
    pendente: `treino de ${info?.faseNome ?? ''}`,
    congelado: 'congelado, a sequência continua',
    perdido: 'perdido',
    descanso: 'descanso',
    nada: 'sem treino',
  }[tipo]);

  function adicionar(emCima) {
    const alturaAntes = rolagem.scrollHeight;
    const topoAntes = rolagem.scrollTop;
    for (let i = 0; i < MESES_POR_VEZ; i++) {
      if (emCima) {
        primeiro = somarMeses(primeiro, -1);
        meses.prepend(montarMes(primeiro));
      } else {
        ultimo = somarMeses(ultimo, 1);
        meses.append(montarMes(ultimo));
      }
    }
    // Ao pôr meses em cima, mantém na tela o que já estava: nada pula.
    if (emCima) rolagem.scrollTop = topoAntes + (rolagem.scrollHeight - alturaAntes);
  }

  const observador = new IntersectionObserver((entradas) => {
    for (const e of entradas) if (e.isIntersecting) adicionar(e.target === sentinelaTopo);
  }, { root: rolagem, rootMargin: '900px 0px' });

  function iniciarMeses() {
    const atual = mesDe(hoje);
    primeiro = somarMeses(atual, -MESES_INICIAIS.antes);
    ultimo = somarMeses(atual, MESES_INICIAIS.depois);
    for (let m = primeiro; ; m = somarMeses(m, 1)) {
      meses.append(montarMes(m));
      if (m.ano === ultimo.ano && m.mes === ultimo.mes) break;
    }
  }

  function atualizarFase(info) {
    if (!info) {
      fase.className = 'cartao-fase vazio';
      fase.replaceChildren(
        h('strong', {}, 'Nenhum plano de treino ainda'),
        h('p', {}, 'Monte o plano com o ChatGPT ou o Claude e peça para subir no Neon. Ele aparece aqui.'));
      return;
    }
    const pct = Math.round(((info.posicao) / info.totalNaFase) * 100);
    fase.className = `cartao-fase ${corDaFase(info.fase)}`;
    fase.replaceChildren(
      h('div', { class: 'fase-linha' }, h('strong', {}, info.faseNome), h('span', {}, `treino ${info.posicao + 1} de ${info.totalNaFase}`)),
      h('div', { class: 'barra', role: 'progressbar', 'aria-valuemin': 0, 'aria-valuemax': info.totalNaFase, 'aria-valuenow': info.posicao },
        h('span', { style: { width: `${pct}%` } })));
  }

  return {
    el: aba,
    montar() {
      iniciarMeses();
      observador.observe(sentinelaTopo);
      observador.observe(sentinelaFim);
    },
    irParaHoje(suave = false) {
      const celula = montados.get(`${mesDe(hoje).ano}-${mesDe(hoje).mes}`)?.celulas.get(hoje);
      celula?.scrollIntoView({ block: 'center', behavior: suave ? 'smooth' : 'instant' });
    },
    atualizar({ pessoa, jornada: j }) {
      jornada = j;
      hoje = hojeChave();
      rolarNumero(numero, j.sequencia);
      rotulo.textContent = j.sequencia === 1 ? 'dia seguido' : 'dias seguidos';
      [...gelos.children].forEach((g, i) => g.classList.toggle('gasto', i >= j.congelamentosRestantes));
      gelosRotulo.textContent = `${j.congelamentosRestantes} de ${CONGELAMENTOS_POR_SEMANA} congelamentos`;
      lugarAvatar.replaceChildren(avatar(pessoa, 44, { style: { viewTransitionName: `avatar-${pessoa.id}` } }));
      recuperacao.hidden = !j.recuperacao;
      if (j.recuperacao) {
        recuperacao.textContent = `Dá para recuperar a sequência de ${j.recuperacao.sequenciaPerdida} dias: faça dois treinos no mesmo dia, com 4 horas entre eles, até ${descreverDia(j.recuperacao.prazo).toLowerCase()}.`;
      }
      atualizarFase(j.proximo);atalhoHoje.textContent=j.feitosHoje?.length?'Ver treino de hoje':j.proximo?'Abrir treino de hoje':'Consultar exercícios';
      montados.forEach(pintarMes);
    },
    desmontar: () => observador.disconnect(),
  };
}
