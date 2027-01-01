// Guardado no aparelho (IndexedDB), para o app funcionar sem internet.
const BANCO = 'training';
const LOJA = 'chave-valor';
let aberto = null;

function abrir() {
  aberto ??= new Promise((resolver, rejeitar) => {
    const pedido = indexedDB.open(BANCO, 1);
    pedido.onupgradeneeded = () => pedido.result.createObjectStore(LOJA);
    pedido.onsuccess = () => resolver(pedido.result);
    pedido.onerror = () => rejeitar(pedido.error);
  });
  return aberto;
}

async function operar(modo, acao) {
  const db = await abrir();
  return new Promise((resolver, rejeitar) => {
    const tx = db.transaction(LOJA, modo);
    const pedido = acao(tx.objectStore(LOJA));
    tx.oncomplete = () => resolver(pedido?.result);
    tx.onerror = () => rejeitar(tx.error);
  });
}

export const ler = (chave) => operar('readonly', (loja) => loja.get(chave));
export const gravar = (chave, valor) => operar('readwrite', (loja) => loja.put(valor, chave));
export const apagar = (chave) => operar('readwrite', (loja) => loja.delete(chave));
export const limparTudo = () => operar('readwrite', (loja) => loja.clear());
