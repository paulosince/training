// Cadastro e edição de uma pessoa da família: nome, cor e foto.
import { h } from '../nucleo/dom.js';
import { avatar, atualizarAvatar } from './avatar.js';
import { abrirFolha } from './folha.js';
import { salvarPessoa } from '../dados/sincronizacao.js';

const TOTAL_CORES = 8;

/** Reduz a foto para 256×256 (JPEG), para caber no banco e abrir rápido. */
function reduzirFoto(arquivo) {
  return new Promise((resolver, rejeitar) => {
    const img = new Image();
    img.onload = () => {
      const lado = 256;
      const canvas = Object.assign(document.createElement('canvas'), { width: lado, height: lado });
      const menor = Math.min(img.width, img.height);
      canvas.getContext('2d').drawImage(img, (img.width - menor) / 2, (img.height - menor) / 2, menor, menor, 0, 0, lado, lado);
      URL.revokeObjectURL(img.src);
      resolver(canvas.toDataURL('image/jpeg', 0.82));
    };
    img.onerror = rejeitar;
    img.src = URL.createObjectURL(arquivo);
  });
}

export function editarPessoa(pessoa, { ordem = 0, aoSalvar } = {}) {
  const rascunho = { dias_descanso: [0], cor: ordem % TOTAL_CORES, foto: null, nome: '', ordem, ...pessoa };
  const previa = avatar(rascunho, 96);
  const nome = h('input', { type: 'text', value: rascunho.nome, maxlength: 40, autocomplete: 'off', required: true });
  const arquivo = h('input', { type: 'file', accept: 'image/*', class: 'so-leitor', id: 'foto-pessoa' });
  const cores = h('div', { class: 'escolha-cores', role: 'radiogroup', 'aria-label': 'Cor' },
    Array.from({ length: TOTAL_CORES }, (_, cor) => h('button', {
      type: 'button', role: 'radio', class: `bolinha-cor cor-${cor}`, 'aria-label': `Cor ${cor + 1}`,
      'aria-checked': String(cor === rascunho.cor),
      onclick: () => {
        rascunho.cor = cor;
        cores.querySelectorAll('button').forEach((b, i) => b.setAttribute('aria-checked', String(i === cor)));
        atualizarAvatar(previa, rascunho);
      },
    })));

  nome.addEventListener('input', () => {
    rascunho.nome = nome.value;
    atualizarAvatar(previa, rascunho);
  });
  const rotuloFoto = h('span', {});
  const removerFoto = h('button', { class: 'botao botao-texto', type: 'button', onclick: () => {
    rascunho.foto = null;
    arquivo.value = '';
    mostrarFoto();
  } }, 'Remover foto');
  function mostrarFoto() {
    atualizarAvatar(previa, rascunho);
    rotuloFoto.textContent = rascunho.foto ? 'Trocar foto' : 'Escolher foto';
    removerFoto.hidden = !rascunho.foto;
  }
  arquivo.addEventListener('change', async () => {
    if (!arquivo.files?.[0]) return;
    try {
      rascunho.foto = await reduzirFoto(arquivo.files[0]);
    } catch {
      rotuloFoto.textContent = 'Essa imagem não abriu. Tente outra.';
      return;
    }
    mostrarFoto();
  });
  mostrarFoto();

  const formulario = h('form', { class: 'editar-pessoa' },
    h('h2', {}, pessoa?.id ? 'Personalizar' : 'Nova pessoa'),
    h('div', { class: 'foto-e-acoes' },
      h('label', { class: 'previa-foto', for: 'foto-pessoa' }, previa, rotuloFoto, arquivo),
      removerFoto),
    h('label', { class: 'campo' }, 'Nome', nome),
    h('div', { class: 'campo' }, 'Cor', cores),
    h('button', { class: 'botao botao-principal botao-largo', type: 'submit' }, 'Salvar'),
  );
  const fechar = abrirFolha(pessoa?.id ? 'Personalizar' : 'Nova pessoa', formulario);
  formulario.addEventListener('submit', async (e) => {
    e.preventDefault();
    rascunho.nome = nome.value.trim();
    if (!rascunho.nome) return nome.focus();
    fechar();
    await salvarPessoa(rascunho);
    aoSalvar?.(rascunho);
  });
}
