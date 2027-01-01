import { aplicarTema } from './nucleo/tema.js';
import { iniciar } from './app.js';
import { prepararImagens } from './componentes/figura-exercicio.js';

aplicarTema();
// A lista de imagens é opcional: o app não espera por ela mais que um instante.
Promise.race([prepararImagens(), new Promise((r) => setTimeout(r, 1500))]).finally(iniciar);

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('./sw.js');
}
