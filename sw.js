// Service worker: guarda o app no aparelho para abrir sem internet.
// Os dados não passam por aqui: ficam no IndexedDB (js/dados/).
// Mudou um arquivo? Suba a VERSAO para o aparelho baixar de novo.
const VERSAO = 'training-14';
const ARQUIVOS = [
  './',
  'index.html',
  'manifest.webmanifest',
  'imagens/exercicios/lista.json',
  'modelos/exercicios.json',
  'css/base.css',
  'css/componentes.css',
  'css/telas.css',
  'css/temas.css',
  'fontes/bricolage-grotesque.woff2',
  'fontes/figtree.woff2',
  'icones/apple-touch-icon.png',
  'icones/icone-192.png',
  'icones/icone-512.png',
  'icones/icone-mascaravel-512.png',
  'js/app.js',
  'js/componentes/avatar.js',
  'js/componentes/cronometro.js',
  'js/componentes/editar-pessoa.js',
  'js/componentes/figura-exercicio.js',
  'js/componentes/folha.js',
  'js/config.js',
  'js/dados/api.js',
  'js/dados/armazenamento.js',
  'js/dados/autenticacao.js',
  'js/dados/sincronizacao.js',
  'js/dominio/datas.js',
  'js/dominio/figuras.js',
  'js/dominio/massinha.js',
  'js/dominio/jornada.js',
  'js/dominio/plano.js',
  'js/dominio/visao.js',
  'js/main.js',
  'js/nucleo/dom.js',
  'js/nucleo/icones.js',
  'js/nucleo/loja.js',
  'js/nucleo/movimento.js',
  'js/nucleo/tema.js',
  'js/telas/aba-calendario.js',
  'js/telas/aba-perfil.js',
  'js/telas/aba-treino.js',
  'js/telas/convite.js',
  'js/telas/entrar.js',
  'js/telas/perfis.js',
  'js/telas/principal.js',
];

self.addEventListener('install', (evento) => {
  evento.waitUntil(caches.open(VERSAO).then((cache) => cache.addAll(ARQUIVOS)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (evento) => {
  evento.waitUntil((async () => {
    for (const nome of await caches.keys()) if (nome !== VERSAO) await caches.delete(nome);
    await self.clients.claim();
  })());
});

// Arquivos do app: responde com o guardado e atualiza por trás (os de fora, como login e banco, passam direto).
self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET' || new URL(pedido.url).origin !== self.location.origin) return;
  evento.respondWith((async () => {
    const cache = await caches.open(VERSAO);
    const guardado = await cache.match(pedido, { ignoreSearch: pedido.mode === 'navigate' });
    const daRede = fetch(pedido).then((resposta) => {
      if (resposta.ok) cache.put(pedido, resposta.clone());
      return resposta;
    }).catch(() => null);
    if (guardado) {
      evento.waitUntil(daRede);
      return guardado;
    }
    return (await daRede) ?? (pedido.mode === 'navigate' ? cache.match('./') : Response.error());
  })());
});
