import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const css = readFileSync(new URL('../css/telas.css', import.meta.url), 'utf8');
const tela = readFileSync(new URL('../js/telas/aba-treino.js', import.meta.url), 'utf8');
const sw = readFileSync(new URL('../sw.js', import.meta.url), 'utf8');
test('Treino: cabeçalho fora da rolagem, lista autônoma e espaço para barra inferior', () => {
  assert.match(css, /\.aba-treino\s*\{[^}]*overflow:\s*hidden[^}]*display:\s*flex[^}]*flex-direction:\s*column[^}]*padding-bottom:\s*0/);
  assert.match(css, /\.aba-treino > \.treino-topo\s*\{[^}]*flex-shrink:\s*0/);
  assert.match(css, /\.lista-exercicios\s*\{[^}]*min-height:\s*0[^}]*overflow-y:\s*auto[^}]*110px\s*\+\s*var\(--seguro-baixo\)/);
  assert.match(css, /\.lista-exercicios > \*\s*\{[^}]*flex-shrink:\s*0/);
  assert.match(tela, /class: 'treino-topo'[\s\S]*?class: 'botao-avatar'[\s\S]*?class: 'segmentos-treino'[\s\S]*?class: 'lista-exercicios'/);
  assert.match(sw, /const VERSAO = 'training-\d+';/);
});
