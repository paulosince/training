// Tema claro, escuro ou o do aparelho. A escolha fica salva no aparelho.
const CHAVE = 'training.tema';
const escuroNoAparelho = matchMedia('(prefers-color-scheme: dark)');
export const OPCOES_TEMA = [
  { valor: 'sistema', rotulo: 'Aparelho' },
  { valor: 'claro', rotulo: 'Claro' },
  { valor: 'escuro', rotulo: 'Escuro' },
];

export const temaEscolhido = () => localStorage.getItem(CHAVE) ?? 'sistema';

export function aplicarTema(escolha = temaEscolhido()) {
  localStorage.setItem(CHAVE, escolha);
  const efetivo = escolha === 'sistema' ? (escuroNoAparelho.matches ? 'escuro' : 'claro') : escolha;
  const raiz = document.documentElement;
  raiz.dataset.tema = efetivo;
  const fundo = getComputedStyle(raiz).getPropertyValue('--fundo').trim();
  document.querySelector('meta[name="theme-color"]')?.setAttribute('content', fundo);
}

escuroNoAparelho.addEventListener('change', () => {
  if (temaEscolhido() === 'sistema') aplicarTema('sistema');
});
