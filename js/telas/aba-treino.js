// Aba Treino: o treino do dia, com os desenhos, as séries e o cronômetro.
import { h, svgDe } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { vibrar, movimentoReduzido } from '../nucleo/movimento.js';
import { avatar } from '../componentes/avatar.js';
import { quadrosDoExercicio } from '../componentes/figura-exercicio.js';
import { abrirFolha } from '../componentes/folha.js';
import { cronometro } from '../componentes/cronometro.js';
import { exerciciosDoTreino, resumoDoExercicio, formatarRelogio } from '../dominio/plano.js';
import { catalogoDe, corDaFase } from '../dominio/visao.js';
import { descreverDia, hoje as hojeChave } from '../dominio/datas.js';
import { lerProgresso, gravarProgresso, registrarTreino } from '../dados/sincronizacao.js';

const GUIAS_PRONTOS=new Set(["agachamento","agachamento_isometrico","afundo","ponte_gluteo","flexao","flexao_joelhos","flexao_inclinada","prancha","prancha_lateral","abdominal","escalador","polichinelo","marcha_no_lugar","corrida_parada","superman","elevacao_panturrilha","elevacao_bracos","rotacao_ombros","perdigueiro","alongamento_posterior","rosca_direta_halteres","rosca_martelo_halteres","rosca_concentrada","elevacao_lateral_halteres","elevacao_frontal_halteres","desenvolvimento_halteres","triceps_coice_halteres","triceps_frances_halteres","triceps_testa_halteres","supino_halteres_chao","remada_curvada_halteres","remada_unilateral_halteres","agachamento_goblet","agachamento_halteres","elevacao_panturrilha_halteres","afundo_halteres","subida_na_cadeira_halteres","levantamento_terra_romeno_halteres","elevacao_quadril_halteres","levantamento_terra_kettlebell","swing_kettlebell","crucifixo_halteres_chao","pullover_halteres","crucifixo_invertido_halteres","giro_russo_halter","flexao_lateral_halter","barra_fixa","barra_negativa","pendurado_na_barra","agachamento_elastico","extensao_joelho_elastico","caminhada_lateral_elastico","abducao_elastico","ponte_elastico","supino_elastico","crucifixo_elastico","remada_elastico","abertura_elastico","elevacao_lateral_elastico","rosca_elastico","triceps_elastico","rotacao_externa_elastico","pallof_elastico","puxada_elastico","coice_elastico","desenvolvimento_elastico","remada_baixa_polias","puxada_alta_maquina","elevacao_lateral_perna","inseto_morto","eliptico"]);
const normalizar=s=>String(s||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
async function abrirBiblioteca(){
 const busca=h('input',{type:'search',placeholder:'Ex.: rosca, supino, agachamento','aria-label':'Buscar exercício',class:'busca-guia'}),resultados=h('div',{class:'catalogo-guias'});let fechar=()=>{};
 const conteudo=h('div',{class:'biblioteca-exercicios'},h('div',{class:'topo-linha'},h('h2',{},'Biblioteca de exercícios'),h('button',{type:'button',class:'botao',onclick:()=>fechar()},'Fechar')),h('p',{class:'nota-guia'},'Demonstrações gerais. O instrutor orienta carga, aparelho e amplitude.'),busca,resultados);fechar=abrirFolha('Biblioteca de exercícios',conteudo);
 try{const resposta=await fetch('modelos/exercicios.json');if(!resposta.ok)throw Error();const catalogo=await resposta.json();
  function render(){const termo=normalizar(busca.value);resultados.replaceChildren();const itens=catalogo.filter(e=>normalizar(e.nome+' '+e.codigo+' '+e.grupo+' '+e.equipamento).includes(termo)).sort((x,y)=>Number(GUIAS_PRONTOS.has(y.codigo))-Number(GUIAS_PRONTOS.has(x.codigo))||x.nome.localeCompare(y.nome,'pt-BR'));
   for(const e of itens){const pronto=GUIAS_PRONTOS.has(e.codigo),corpo=h('div',{class:'guia-corpo'},h('p',{},e.dica||'')),linha=h('details',{class:'guia-cartao'},h('summary',{},h('span',{},e.nome),h('small',{},pronto?'Guia disponível':'Imagem em preparação')),corpo);
    linha.addEventListener('toggle',()=>{if(linha.open&&!corpo.dataset.aberto){corpo.dataset.aberto='sim';corpo.prepend(pronto?quadrosDoExercicio(e.codigo,e.nome):h('p',{class:'guia-indisponivel'},'Demonstração ainda indisponível. Peça ao instrutor.'))}});resultados.append(linha);}
   if(!itens.length)resultados.append(h('p',{},'Nenhum exercício encontrado.'));}
  busca.addEventListener('input',render);render();
 }catch{resultados.replaceChildren(h('p',{},'Não foi possível abrir a biblioteca. Tente novamente com internet.'))}
}
function botaoBiblioteca(){return h('button',{type:'button',class:'botao botao-largo botao-biblioteca',onclick:abrirBiblioteca},'Consultar exercícios')}
export function abaTreino({ ir, aoConcluir }) {
  const el = h('section', { class: 'aba aba-treino', 'aria-label': 'Treino' });
  let chaveAtual = null;
  let limpar = [];

  function vazio(pessoa, titulo, texto, classe = '') {
    limpar.forEach((fn) => fn());
    limpar = [];
    chaveAtual = null;
    el.className = 'aba aba-treino cor-1';
    el.replaceChildren(
      h('header', { class: 'treino-topo neutro' }, h('div', { class: 'topo-linha' },
        h('div', {}, h('p', { class: 'sobretitulo' }, descreverDia(hojeChave())), h('h1', {}, titulo)),
        h('button', { class: 'botao-avatar', type: 'button', 'aria-label': 'Trocar de perfil', onclick: () => ir.perfis() }, avatar(pessoa, 44)))),
      h('div', { class: `treino-vazio ${classe}` }, texto,botaoBiblioteca()));
  }

  async function montarTreino({ pessoa, jornada, dados }) {
    const proximo = jornada.proximo;
    const dia = hojeChave();
    const chave = `${pessoa.id}:${dia}:${proximo.plano.id}:${proximo.fase}:${proximo.posicao}`;
    if (chave === chaveAtual) return;
    chaveAtual = chave;
    limpar.forEach((fn) => fn());
    limpar = [];

    const exercicios = exerciciosDoTreino(proximo.treino, catalogoDe(dados));
    const guardado = await lerProgresso(pessoa.id, dia);
    const progresso = guardado.chave === chave ? guardado : { chave, feitas: {} };
    const feitas = (i) => progresso.feitas[i] ?? 0;
    const salvar = () => gravarProgresso(pessoa.id, dia, progresso);

    const segmentos = exercicios.map(() => h('span', { class: 'segmento' }));
    const concluir = h('button', { class: 'botao botao-cor botao-largo concluir', type: 'button', disabled: true }, 'Concluir treino');
    const notaConcluir = h('p', { class: 'nota-concluir' }, 'Fica disponível quando todas as séries estiverem marcadas.');
    const cartoes = exercicios.map((ex) => cartaoExercicio(ex));

    function cartaoExercicio(ex) {
      const corpo = h('div', { class: 'exercicio-corpo' });
      const cabeca = h('button', { class: 'exercicio-cabeca', type: 'button', 'aria-expanded': 'true' },
        h('span', { class: 'exercicio-nome' }, ex.nome),
        h('span', { class: 'exercicio-resumo' }, resumoDoExercicio(ex)),
        h('span', { class: 'exercicio-check', 'aria-hidden': 'true' }, svgDe(ICONES.check)));
      const cartao = h('article', { class: 'cartao exercicio' }, cabeca, h('div', { class: 'recolhe' }, corpo));
      cabeca.addEventListener('click', () => cartao.classList.toggle('aberto-a-mao'));
      const descanso = h('p', { class: 'descanso', 'aria-live': 'polite' });
      let relogioDescanso = null;

      const mostrarDescanso = () => {
        clearInterval(relogioDescanso);
        if (!ex.descanso || feitas(ex.indice) >= ex.series) { descanso.textContent = ''; return; }
        const fim = Date.now() + ex.descanso * 1000;
        const tic = () => {
          const resta = (fim - Date.now()) / 1000;
          if (resta <= 0) { clearInterval(relogioDescanso); descanso.textContent = 'Pode ir para a próxima série.'; vibrar(30); return; }
          descanso.textContent = `Descanso: ${formatarRelogio(resta)}`;
        };
        tic();
        relogioDescanso = setInterval(tic, 250);
      };
      limpar.push(() => clearInterval(relogioDescanso));

      let controles;
      if (ex.tipo === 'tempo') {
        const pontos = Array.from({ length: ex.series }, () => h('span', { class: 'ponto-serie' }));
        const rotuloSerie = h('span', { class: 'rotulo-serie' });
        const crono = cronometro({
          duracao: ex.duracao,
          aoTerminar: () => {
            progresso.feitas[ex.indice] = Math.min(ex.series, feitas(ex.indice) + 1);
            salvar();
            atualizarTudo();
            mostrarDescanso();
          },
        });
        limpar.push(crono.parar);
        controles = h('div', { class: 'controles-tempo' }, crono.el,
          h('div', { class: 'series-tempo' }, rotuloSerie, h('div', { class: 'pontos', 'aria-hidden': 'true' }, pontos)));
        controles.atualizar = () => {
          const n = feitas(ex.indice);
          pontos.forEach((p, i) => p.classList.toggle('feito', i < n));
          rotuloSerie.textContent = n >= ex.series ? 'Séries feitas' : `Série ${n + 1} de ${ex.series}`;
          crono.el.classList.toggle('terminado', n >= ex.series);
        };
      } else {
        const botoes = Array.from({ length: ex.series }, (_, i) => h('button', {
          class: 'serie', type: 'button',
          onclick: () => {
            const n = feitas(ex.indice);
            // Marca até esta série; tocar na última marcada desmarca.
            progresso.feitas[ex.indice] = i + 1 === n ? i : i + 1;
            vibrar(12);
            salvar();
            atualizarTudo();
            mostrarDescanso();
          },
        }, h('span', { class: 'serie-check', 'aria-hidden': 'true' }, svgDe(ICONES.check)), h('span', { class: 'serie-rotulo' })));
        controles = h('div', { class: 'controles-series' },
          h('p', { class: 'instrucao' }, 'Toque em cada série quando terminar'),
          h('div', { class: `series series-${Math.min(ex.series, 4)}` }, botoes));
        controles.atualizar = () => {
          const n = feitas(ex.indice);
          botoes.forEach((b, i) => {
            const feita = i < n;
            b.classList.toggle('feita', feita);
            b.setAttribute('aria-pressed', String(feita));
            b.setAttribute('aria-label', `${i + 1}ª série de ${ex.repeticoes}${feita ? ', feita' : ''}`);
            b.querySelector('.serie-rotulo').textContent = feita ? `${i + 1}ª feita` : `${i + 1}ª · ${ex.repeticoes}`;
          });
        };
      }

      corpo.append(quadrosDoExercicio(ex.codigo, ex.nome), ex.dica ? h('p', { class: 'dica' }, ex.dica) : null, controles, descanso);
      return { ex, cartao, controles };
    }

    function atualizarTudo() {
      let atualMarcado = false;
      cartoes.forEach(({ ex, cartao, controles }, i) => {
        const completo = feitas(ex.indice) >= ex.series;
        const eAtual = !completo && !atualMarcado;
        if (eAtual) atualMarcado = true;
        cartao.classList.toggle('completo', completo);
        cartao.classList.toggle('atual', eAtual);
        cartao.querySelector('.exercicio-cabeca').setAttribute('aria-expanded', String(!completo || cartao.classList.contains('aberto-a-mao')));
        segmentos[i].classList.toggle('feito', completo);
        controles.atualizar();
      });
      const tudo = cartoes.every(({ ex }) => feitas(ex.indice) >= ex.series);
      concluir.disabled = !tudo;
      notaConcluir.hidden = tudo;
      const atual = el.querySelector('.exercicio.atual');
      if (atual && document.visibilityState === 'visible' && el.dataset.visivel === 'sim') {
        setTimeout(() => atual.scrollIntoView({ block: 'nearest', behavior: movimentoReduzido() ? 'instant' : 'smooth' }), 240);
      }
    }

    concluir.addEventListener('click', async () => {
      concluir.disabled = true;
      await registrarTreino({
        pessoa: pessoa.id, plano: proximo.plano.id, fase: proximo.fase, posicao: proximo.posicao, dia,
        series: exercicios.map((ex) => ({ codigo: ex.codigo, feitas: feitas(ex.indice), de: ex.series })),
      });
      vibrar([30, 50, 30]);
      aoConcluir();
    });

    el.className = `aba aba-treino ${corDaFase(proximo.fase)}`;
    el.replaceChildren(
      h('header', { class: 'treino-topo' },
        h('div', { class: 'topo-linha' },
          h('div', {},
            h('p', { class: 'fase-nome' }, `${proximo.faseNome} · treino ${proximo.posicao + 1} de ${proximo.totalNaFase}`),
            h('h1', {}, jornada.feitosHoje.length ? 'Mais um hoje' : proximo.treino.nome || 'Treino de hoje'),
            h('p', { class: 'data' }, descreverDia(dia))),
          h('button', { class: 'botao-avatar', type: 'button', 'aria-label': 'Trocar de perfil', onclick: () => ir.perfis() }, avatar(pessoa, 44))),
        h('div', { class: 'segmentos-treino', 'aria-hidden': 'true' }, segmentos)),
      h('div', { class: 'lista-exercicios' }, botaoBiblioteca(),cartoes.map((c) => c.cartao), concluir, notaConcluir));
    atualizarTudo();
  }

  return {
    el,
    atualizar(estado) {
      const { pessoa, jornada } = estado;
      if (!jornada.proximo && jornada.proximoPlano) {
        return vazio(pessoa, 'Plano novo a caminho',
          `O plano "${jornada.proximoPlano.conteudo.nome}" começa ${descreverDia(jornada.proximoPlano.inicio).toLowerCase()}.`);
      }
      if (!jornada.proximo) {
        const temPlano = estado.dados.planos.some((p) => p.pessoa_id === pessoa.id);
        return vazio(pessoa, temPlano ? 'Plano concluído' : 'Sem treino ainda',
          temPlano
            ? 'Você fez todos os treinos deste plano. Quando um plano novo subir no Neon, ele aparece aqui.'
            : 'Monte o plano com o ChatGPT ou o Claude e peça para subir no Neon. O treino do dia aparece aqui.');
      }
      if (jornada.feitosHoje.length && !jornada.recuperacao) {
        return vazio(pessoa, 'Treino feito', h('div', {},
          h('span', { class: 'selo-feito' }, svgDe(ICONES.check)),
          h('p', {}, `O próximo é ${jornada.proximo.nome.toLowerCase()} de ${jornada.proximo.faseNome}, no próximo dia de treino.`)), 'feito');
      }
      return montarTreino(estado);
    },
    visivel(sim) { el.dataset.visivel = sim ? 'sim' : 'nao'; },
    desmontar: () => limpar.forEach((fn) => fn()),
  };
}
