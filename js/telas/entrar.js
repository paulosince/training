// Entrar, criar conta, confirmar o e-mail e trocar a senha: um formulário só,
// que muda de campos deslizando.
import { h } from '../nucleo/dom.js';
import { entrarEmSequencia, movimentoReduzido, DURACAO, CURVA } from '../nucleo/movimento.js';
import {
  entrar, criarConta, confirmarEmail, reenviarCodigo, pedirCodigoDeSenha, trocarSenha,
} from '../dados/autenticacao.js';

const campo = (rotulo, atributos) => {
  const input = h('input', { required: true, ...atributos });
  return { input, el: h('label', { class: 'campo' }, rotulo, input) };
};

export function telaEntrar({ mensagem = '', aoEntrar }) {
  const dados = { nome: '', email: '', senha: '' };
  const caixa = h('div', { class: 'entrar-caixa' });
  const aviso = h('p', { class: 'entrar-erro', role: 'alert' }, mensagem);
  const avisar = (texto, tipo = 'erro') => {
    aviso.textContent = texto;
    aviso.className = tipo === 'erro' ? 'entrar-erro' : 'entrar-info';
  };
  let modoAtual = null;

  // Cada modo diz seus campos, o botão principal, o que ele faz e os links.
  const MODOS = {
    entrar: {
      titulo: 'Entrar',
      campos: () => [
        campo('E-mail', { type: 'email', name: 'email', autocomplete: 'username', inputmode: 'email', value: dados.email }),
        campo('Senha', { type: 'password', name: 'senha', autocomplete: 'current-password', minlength: 8 }),
      ],
      botao: 'Entrar',
      acao: async (v) => {
        Object.assign(dados, { email: v.email });
        try {
          return await entrar(v.email, v.senha);
        } catch (erro) {
          if (erro.precisaConfirmar) { mudar('codigo', 'Enviamos um código para confirmar o seu e-mail.'); return null; }
          throw erro;
        }
      },
      links: [['Criar conta', 'criar'], ['Esqueci a senha', 'esqueci']],
    },
    criar: {
      titulo: 'Criar conta',
      campos: () => [
        campo('Seu nome', { type: 'text', name: 'nome', autocomplete: 'given-name', maxlength: 40, value: dados.nome }),
        campo('E-mail', { type: 'email', name: 'email', autocomplete: 'username', inputmode: 'email', value: dados.email }),
        campo('Senha (pelo menos 8 caracteres)', { type: 'password', name: 'senha', autocomplete: 'new-password', minlength: 8 }),
      ],
      botao: 'Criar conta',
      acao: async (v) => {
        Object.assign(dados, { nome: v.nome, email: v.email });
        const sessao = await criarConta(v.nome, v.email, v.senha);
        if (!sessao) mudar('codigo', `Enviamos um código para ${v.email}.`);
        return sessao;
      },
      links: [['Já tenho conta', 'entrar']],
    },
    codigo: {
      titulo: 'Confirme o e-mail',
      explicacao: () => `Digite o código de 6 dígitos que chegou em ${dados.email}. Se não achar, olhe no spam.`,
      campos: () => [campo('Código', { type: 'text', name: 'codigo', inputmode: 'numeric', autocomplete: 'one-time-code', maxlength: 8 })],
      botao: 'Confirmar',
      acao: (v) => confirmarEmail(dados.email, v.codigo),
      links: [['Enviar outro código', async () => { await reenviarCodigo(dados.email); avisar('Código novo enviado.', 'info'); }], ['Voltar', 'entrar']],
    },
    esqueci: {
      titulo: 'Trocar a senha',
      explicacao: () => 'Vamos enviar um código para o seu e-mail.',
      campos: () => [campo('E-mail', { type: 'email', name: 'email', autocomplete: 'username', inputmode: 'email', value: dados.email })],
      botao: 'Enviar código',
      acao: async (v) => {
        dados.email = v.email;
        await pedirCodigoDeSenha(v.email);
        mudar('nova-senha');
        return null;
      },
      links: [['Voltar', 'entrar']],
    },
    'nova-senha': {
      titulo: 'Nova senha',
      explicacao: () => `Digite o código que chegou em ${dados.email} e a senha nova.`,
      campos: () => [
        campo('Código', { type: 'text', name: 'codigo', inputmode: 'numeric', autocomplete: 'one-time-code', maxlength: 8 }),
        campo('Senha nova (pelo menos 8 caracteres)', { type: 'password', name: 'senha', autocomplete: 'new-password', minlength: 8 }),
      ],
      botao: 'Trocar e entrar',
      acao: (v) => trocarSenha(dados.email, v.codigo, v.senha),
      links: [['Voltar', 'entrar']],
    },
  };

  function montarModo(nome) {
    const modo = MODOS[nome];
    const campos = modo.campos();
    const botao = h('button', { class: 'botao botao-principal botao-largo', type: 'submit' }, modo.botao);
    const form = h('form', { class: 'entrar-form', novalidate: false },
      h('h2', {}, modo.titulo),
      modo.explicacao ? h('p', { class: 'entrar-explicacao' }, modo.explicacao()) : null,
      campos.map((c) => c.el),
      botao,
      h('div', { class: 'entrar-links' }, modo.links.map(([texto, destino]) => h('button', {
        class: 'botao botao-texto', type: 'button',
        onclick: async () => {
          aviso.textContent = '';
          if (typeof destino === 'string') return mudar(destino);
          try { await destino(); } catch (erro) { avisar(erro.message); }
        },
      }, texto))));

    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      const valores = Object.fromEntries(new FormData(form));
      botao.disabled = true;
      aviso.textContent = '';
      try {
        const sessao = await modo.acao(valores);
        if (sessao) await aoEntrar(sessao);
      } catch (erro) {
        avisar(erro.message);
      } finally {
        botao.disabled = false;
      }
    });
    return { form, primeiro: campos.find((c) => !c.input.value)?.input ?? campos[0].input };
  }

  function mudar(nome, texto = '') {
    const anterior = caixa.firstElementChild;
    const alturaAntes = caixa.offsetHeight;
    const { form, primeiro } = montarModo(nome);
    const indo = Object.keys(MODOS).indexOf(nome) >= Object.keys(MODOS).indexOf(modoAtual ?? 'entrar');
    modoAtual = nome;
    caixa.replaceChildren(form);
    avisar(texto, nome === 'entrar' && texto === mensagem ? 'erro' : 'info');
    primeiro.focus({ preventScroll: true });
    if (!anterior || movimentoReduzido()) return;
    const lado = indo ? 1 : -1;
    caixa.animate([{ height: `${alturaAntes}px` }, { height: `${caixa.offsetHeight}px` }], { duration: DURACAO.media, easing: CURVA });
    form.animate([{ transform: `translateX(${lado * 40}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: DURACAO.media, easing: CURVA });
  }

  const marca = h('div', { class: 'entrar-marca' },
    h('div', { class: 'entrar-bolinhas', 'aria-hidden': 'true' },
      [0, 1, 2].map((c) => h('span', { class: `cor-${c}` })), h('span', { class: 'vazia' })),
    h('h1', {}, 'Training'),
    h('p', {}, 'O treino da família, um dia depois do outro.'));

  const el = h('main', { class: 'tela tela-entrar' }, marca, h('div', { class: 'entrar-acoes' }, caixa, aviso));
  mudar('entrar', mensagem);
  return { el, aoMostrar: () => entrarEmSequencia([...marca.children, caixa]) };
}
