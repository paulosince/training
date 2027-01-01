import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

const raiz = new URL('..', import.meta.url).pathname;
const listar = (pasta) => readdirSync(join(raiz, pasta)).flatMap((nome) => {
  const caminho = join(raiz, pasta, nome);
  return statSync(caminho).isDirectory() ? listar(relative(raiz, caminho)) : [relative(raiz, caminho)];
});

test('o service worker guarda todos os arquivos do app, para abrir sem internet', () => {
  const sw = readFileSync(join(raiz, 'sw.js'), 'utf8');
  const arquivos = ['css', 'js', 'fontes', 'icones'].flatMap(listar).filter((a) => !a.endsWith('.txt'));
  const faltando = arquivos.filter((a) => !sw.includes(`'${a}'`));
  assert.deepEqual(faltando, []);
});
