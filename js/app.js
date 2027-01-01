// Controla qual tela aparece e entrega a cada uma os dados atuais.
import { criarLoja } from './nucleo/loja.js';
import { trocarTela } from './nucleo/movimento.js';
import { h } from './nucleo/dom.js';
import { telaEntrar } from './telas/entrar.js';
import { telaConvite } from './telas/convite.js';
import { telaPerfis } from './telas/perfis.js';
import { telaPrincipal } from './telas/principal.js';
import {
  carregarDoAparelho, dadosAtuais, ouvirDados, situacaoAtual, sincronizar, esquecerDados, sairDaConta,
} from './dados/sincronizacao.js';
import { concluirLogin, sessaoGuardada, voltandoDoLogin } from './dados/autenticacao.js';

const raiz = document.getElementById('app');
const aviso = h('div', { class: 'aviso', role: 'status', 'aria-live': 'polite' });
const loja = criarLoja({ dados: dadosAtuais(), situacao: situacaoAtual() });
let tela = null;

async function mostrar(nova, direcao = 'frente') {
  await trocarTela(() => {
    tela?.desmontar?.();
    tela = nova;
    raiz.replaceChildren(nova.el, aviso);
    nova.atualizar?.(loja.get());
    nova.aoMostrar?.();
  }, direcao);
}

const ir = {
  entrar: (opcoes) => mostrar(telaEntrar(opcoes), 'tras'),
  convite: () => mostrar(telaConvite({ ir }), 'frente'),
  perfis: () => mostrar(telaPerfis({ loja, ir }), tela?.pessoaId ? 'tras' : 'cima'),
  principal: (pessoaId) => {
    localStorage.setItem('training.pessoa', pessoaId);
    return mostrar(telaPrincipal({ pessoaId, ir }), 'frente');
  },
};

function mostrarAviso(situacao) {
  const texto = !situacao.online ? 'Sem internet · tudo fica guardado aqui'
    : situacao.pendentes ? 'Enviando…' : '';
  if (texto) aviso.textContent = texto;
  aviso.classList.toggle('visivel', Boolean(texto));
}

async function tratarErroDeSessao(erro) {
  if (erro?.sessaoInvalida) {
    await sairDaConta({ subirAntes: false });
    ir.entrar({ mensagem: 'Este aparelho saiu da conta. Entre de novo.' });
  } else if (erro?.semFamilia) {
    ir.convite();
  }
}

export async function iniciar() {
  ouvirDados((dados, situacao) => {
    loja.set({ dados, situacao });
    tela?.atualizar?.(loja.get());
    mostrarAviso(situacao);
  });
  await carregarDoAparelho();

  if (voltandoDoLogin()) {
    await mostrar(telaEntrar({ ocupado: true }), 'cima');
    try {
      // Um login novo nunca herda dados de outra conta que usou o aparelho.
      await esquecerDados();
      const sessao = await concluirLogin();
      if (!sessao.temFamilia) return ir.convite();
      await sincronizar();
      return ir.perfis();
    } catch (erro) {
      return ir.entrar({ mensagem: erro.message });
    }
  }

  const sessao = await sessaoGuardada();
  if (!sessao) return mostrar(telaEntrar(), 'cima');
  if (!sessao.temFamilia) return ir.convite();
  await mostrar(telaPerfis({ loja, ir }), 'cima');
  sincronizar().catch(tratarErroDeSessao);
}
