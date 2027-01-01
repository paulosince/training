// Aba Perfil: dias de descanso, tema, pessoas da família e conta.
import { h, svgDe } from '../nucleo/dom.js';
import { ICONES } from '../nucleo/icones.js';
import { trocarTela } from '../nucleo/movimento.js';
import { aplicarTema, temaEscolhido, OPCOES_TEMA } from '../nucleo/tema.js';
import { avatar } from '../componentes/avatar.js';
import { editarPessoa } from '../componentes/editar-pessoa.js';
import { abrirFolha } from '../componentes/folha.js';
import { salvarPessoa, criarConvite, sairDaConta } from '../dados/sincronizacao.js';
import { nomeDoDia } from '../dominio/datas.js';

const SIGLAS = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

export function abaPerfil({ ir }) {
  let pessoaAtual = null;
  const foto = h('span', { class: 'perfil-foto' });
  const personalizar = () => editarPessoa(pessoaAtual);
  const botaoFoto = h('button', { class: 'perfil-foto-botao', type: 'button', 'aria-label': 'Trocar sua foto', onclick: personalizar },
    foto, h('span', { class: 'selo-camera', 'aria-hidden': 'true' }, svgDe(ICONES.camera)));
  const nome = h('h1', {});
  const sub = h('p', { class: 'perfil-sub' });

  const dias = SIGLAS.map((sigla, dia) => h('button', {
    type: 'button', 'aria-label': nomeDoDia(dia),
    onclick: () => {
      const atuais = new Set(pessoaAtual.dias_descanso);
      if (atuais.has(dia)) atuais.delete(dia); else atuais.add(dia);
      if (atuais.size === 7) return;
      salvarPessoa({ ...pessoaAtual, dias_descanso: [...atuais].sort() });
    },
  }, sigla));

  const temas = OPCOES_TEMA.map(({ valor, rotulo }) => h('button', {
    type: 'button', 'aria-pressed': String(temaEscolhido() === valor),
    onclick: () => {
      temas.forEach((b, i) => b.setAttribute('aria-pressed', String(OPCOES_TEMA[i].valor === valor)));
      trocarTela(() => aplicarTema(valor), 'tema');
    },
  }, rotulo));

  const listaPessoas = h('div', { class: 'lista-pessoas' });
  const estadoSync = h('p', { class: 'estado-sync' });

  async function convidar() {
    const caixa = h('div', { class: 'convite-caixa' }, h('h2', {}, 'Convidar alguém da família'), h('p', {}, 'Gerando o código…'));
    abrirFolha('Convite', caixa);
    try {
      const codigo = await criarConvite();
      caixa.replaceChildren(
        h('h2', {}, 'Convidar alguém da família'),
        h('p', {}, 'A pessoa cria a conta dela no app, com e-mail e senha, e digita este código. Ele vale por 7 dias e serve uma vez.'),
        h('p', { class: 'codigo-convite', 'aria-label': `Código ${codigo.split('').join(' ')}` }, codigo));
    } catch (erro) {
      caixa.replaceChildren(h('h2', {}, 'Sem internet'), h('p', {}, 'O convite precisa de internet. Tente de novo quando conectar.'));
    }
  }

  let pendentes = 0;
  async function sairComCuidado() {
    if (pendentes && !confirm(`${pendentes} ${pendentes === 1 ? 'registro ainda não subiu' : 'registros ainda não subiram'} por falta de internet e vão se perder se você sair agora. Sair mesmo assim?`)) return;
    await sairDaConta();
    ir.entrar();
  }

  const el = h('section', { class: 'aba aba-perfil', 'aria-label': 'Perfil' },
    h('header', { class: 'perfil-topo' }, botaoFoto, h('div', {}, nome, sub)),
    h('button', { class: 'botao botao-linha botao-largo', type: 'button', onclick: personalizar }, 'Personalizar perfil'),
    h('section', { class: 'cartao' },
      h('h2', { class: 'cartao-titulo' }, 'Dias de descanso'),
      h('div', { class: 'segmentos dias-semana' }, dias),
      h('p', { class: 'nota' }, 'Os treinos se encaixam nos outros dias.')),
    h('section', { class: 'cartao' },
      h('h2', { class: 'cartao-titulo' }, 'Aparência'),
      h('div', { class: 'segmentos temas' }, temas)),
    h('section', { class: 'cartao' },
      h('h2', { class: 'cartao-titulo' }, 'Pessoas da família'),
      listaPessoas,
      h('button', { class: 'botao botao-linha botao-largo', type: 'button', onclick: convidar }, 'Convidar outra pessoa')),
    h('div', { class: 'perfil-acoes' },
      h('button', { class: 'botao botao-largo', type: 'button', onclick: () => ir.perfis() }, 'Trocar de perfil'),
      h('button', { class: 'botao botao-texto', type: 'button', onclick: sairComCuidado }, 'Sair da conta'),
      estadoSync));

  return {
    el,
    atualizar({ pessoa, dados, situacao, jornada }) {
      pessoaAtual = pessoa;
      pendentes = situacao.pendentes;
      foto.replaceChildren(avatar(pessoa, 72));
      nome.textContent = pessoa.nome;
      sub.textContent = jornada.proximo
        ? `${jornada.proximo.faseNome} · ${jornada.sequencia} ${jornada.sequencia === 1 ? 'dia seguido' : 'dias seguidos'}`
        : `${jornada.sequencia} ${jornada.sequencia === 1 ? 'dia seguido' : 'dias seguidos'}`;
      dias.forEach((b, dia) => b.setAttribute('aria-pressed', String(pessoa.dias_descanso.includes(dia))));
      listaPessoas.replaceChildren(...dados.pessoas.map((p) => h('button', {
        class: 'linha-pessoa', type: 'button', onclick: () => editarPessoa(p),
      }, avatar(p, 36), h('span', {}, p.nome), p.id === pessoa.id ? h('span', { class: 'voce' }, 'você') : null)),
      h('button', { class: 'linha-pessoa adicionar', type: 'button', onclick: () => editarPessoa(null, { ordem: dados.pessoas.length }) },
        h('span', { class: 'avatar-vazio' }, '+'), h('span', {}, 'Adicionar pessoa')));
      estadoSync.textContent = situacao.pendentes
        ? `${situacao.pendentes} ${situacao.pendentes === 1 ? 'alteração espera' : 'alterações esperam'} a internet para subir.`
        : situacao.sincronizado ? 'Tudo salvo no banco.' : situacao.online ? 'Conectando…' : 'Sem internet. O que você fizer fica guardado aqui.';
    },
  };
}
