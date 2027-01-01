import { aplicarTema } from './nucleo/tema.js';
import { iniciar } from './app.js';
import { prepararImagens } from './componentes/figura-exercicio.js';

aplicarTema();
prepararImagens().finally(iniciar);

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('./sw.js');
}
