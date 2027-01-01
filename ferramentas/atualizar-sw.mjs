// Reescreve a lista de arquivos que o service worker guarda no aparelho.
// Rode depois de criar, apagar ou renomear arquivos: node ferramentas/atualizar-sw.mjs
import { readFileSync, writeFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

const raiz = new URL('..', import.meta.url).pathname;
const listar = (pasta) => readdirSync(join(raiz, pasta)).flatMap((nome) => {
  const caminho = join(raiz, pasta, nome);
  return statSync(caminho).isDirectory() ? listar(relative(raiz, caminho)) : [relative(raiz, caminho)];
});

// As imagens dos exercícios não entram: o app guarda só as que os planos usam.
const arquivos = ['./', 'index.html', 'manifest.webmanifest', 'imagens/exercicios/lista.json', 'modelos/exercicios.json',
  ...['css', 'js', 'fontes', 'icones'].flatMap(listar).filter((a) => !a.endsWith('.txt')).sort()];
const caminhoSw = join(raiz, 'sw.js');
const sw = readFileSync(caminhoSw, 'utf8').replace(
  /const ARQUIVOS = \[[\s\S]*?\];/,
  `const ARQUIVOS = [\n${arquivos.map((a) => `  '${a}',`).join('\n')}\n];`,
);
writeFileSync(caminhoSw, sw);
console.log(`${arquivos.length} arquivos no service worker.`);
