import { aplicarTema } from './nucleo/tema.js';
import { iniciar } from './app.js';

aplicarTema();
iniciar();

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('./sw.js');
}
