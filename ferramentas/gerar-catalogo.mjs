// Gera, a partir do catálogo (banco/catalogo.json, o único lugar onde se
// edita um exercício) e dos desenhos (js/dominio/figuras.js):
//   banco/002_exercicios.sql           carga do catálogo no banco
//   imagens/exercicios/<codigo>-N.svg  imagens provisórias, só se o exercício
//                                      ainda não tiver imagem na lista
//   imagens/exercicios/lista.json      quais arquivos cada exercício mostra
//   modelos/exercicios.json            catálogo para as IAs (códigos e nomes)
//   modelos/treino.schema.json         regras do arquivo de treino
// Rode depois de mudar o catálogo ou as imagens: node ferramentas/gerar-catalogo.mjs
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { POSES, desenharPose } from '../js/dominio/figuras.js';

const raiz = new URL('..', import.meta.url).pathname;
const caminho = (...partes) => join(raiz, ...partes);
const gravarJson = (arquivo, dados) => writeFileSync(caminho(arquivo), `${JSON.stringify(dados, null, 2)}\n`);

// 1. Catálogo e carga no banco.
const catalogo = JSON.parse(readFileSync(caminho('banco/catalogo.json'), 'utf8'));
const sql = (v) => `'${String(v).replace(/'/g, "''")}'`;
writeFileSync(caminho('banco/002_exercicios.sql'), [
  '-- Gerado por ferramentas/gerar-catalogo.mjs a partir de banco/catalogo.json. Não edite aqui.',
  '-- Pode rodar de novo: atualiza o que mudou e acrescenta o que é novo, sem apagar nada.',
  'alter table treino.exercicios add column if not exists grupo text;',
  'alter table treino.exercicios add column if not exists equipamento text;',
  '',
  'insert into treino.exercicios (codigo, nome, tipo, grupo, equipamento, dica) values',
  catalogo.map((e) => `  (${[e.codigo, e.nome, e.tipo, e.grupo, e.equipamento, e.dica].map(sql).join(', ')})`).join(',\n'),
  'on conflict (codigo) do update set nome = excluded.nome, tipo = excluded.tipo, grupo = excluded.grupo,',
  '  equipamento = excluded.equipamento, dica = excluded.dica;',
  '',
].join('\n'));

// 2. Imagens provisórias. Um exercício que já está na lista não é tocado,
//    para não apagar uma imagem trocada à mão.
const ESTILO = '<style>.fig-corpo{fill:none;stroke:#17181C;stroke-width:4.5;stroke-linecap:round;stroke-linejoin:round}'
  + '.fig-cabeca{fill:#F4F1EA}.fig-tras{opacity:.38}.fig-chao{stroke:#D3CEC4;stroke-width:2;stroke-linecap:round}'
  + '.fig-objeto{fill:none;stroke:#8A8F99;stroke-width:3;stroke-linecap:round}</style>';
const comoArquivo = (svg) => svg
  .replace('<svg ', '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="330" ')
  .replace(' class="figura" aria-hidden="true">', `>${ESTILO}`);

// Sem desenho, a imagem provisória é um cartão com o nome do exercício.
const escapar = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const cartao = ({ codigo, nome }) => '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="330" viewBox="0 0 480 330">'
  + '<rect x="12" y="12" width="456" height="306" rx="22" fill="none" stroke="#C9C3B8" stroke-width="3" stroke-dasharray="10 10"/>'
  + `<text x="240" y="160" text-anchor="middle" font-family="sans-serif" font-size="${Math.min(30, Math.floor(760 / nome.length))}" font-weight="700" fill="#17181C">${escapar(nome)}</text>`
  + `<text x="240" y="200" text-anchor="middle" font-family="monospace" font-size="18" fill="#8A8F99">${codigo}</text>`
  + '<text x="240" y="280" text-anchor="middle" font-family="sans-serif" font-size="16" fill="#8A8F99">imagem provisória</text></svg>';

const arquivoLista = caminho('imagens/exercicios/lista.json');
const lista = existsSync(arquivoLista) ? JSON.parse(readFileSync(arquivoLista, 'utf8')) : {};
let novas = 0;
for (const exercicio of catalogo) {
  const { codigo } = exercicio;
  if (lista[codigo]?.length) continue;
  const poses = POSES[codigo];
  if (!poses) {
    writeFileSync(caminho('imagens/exercicios', `${codigo}-1.svg`), `${cartao(exercicio)}\n`);
    lista[codigo] = [`${codigo}-1.svg`];
    novas += 1;
    continue;
  }
  lista[codigo] = poses.map((pose, i) => {
    const nome = `${codigo}-${i + 1}.svg`;
    writeFileSync(caminho('imagens/exercicios', nome), `${comoArquivo(desenharPose(pose))}\n`);
    novas += 1;
    return nome;
  });
}
const listaOrdenada = Object.fromEntries(Object.keys(lista).sort().map((k) => [k, lista[k]]));
gravarJson('imagens/exercicios/lista.json', listaOrdenada);

// 3. Catálogo para as IAs.
gravarJson('modelos/exercicios.json', catalogo.map((e) => ({ ...e, imagens: lista[e.codigo] ?? [] })));

// 4. Regras do arquivo de treino, as mesmas que o banco confere.
const codigos = (tipo) => catalogo.filter((e) => e.tipo === tipo).map((e) => e.codigo);
const inteiro = (minimo, descricao) => ({ type: 'integer', minimum: minimo, description: descricao });
gravarJson('modelos/treino.schema.json', {
  $schema: 'https://json-schema.org/draft/2020-12/schema',
  $id: 'https://paulosince.github.io/training/modelos/treino.schema.json',
  title: 'Plano de treino do app Training',
  description: 'Gerado por ferramentas/gerar-catalogo.mjs. As instruções estão em modelos/README.md.',
  type: 'object',
  required: ['formato', 'nome', 'fases'],
  additionalProperties: false,
  properties: {
    formato: { const: 1, description: 'Versão do formato. Sempre 1.' },
    nome: { type: 'string', minLength: 1, description: 'Nome do plano, mostrado no app.' },
    fases: {
      type: 'array', minItems: 1, description: 'Em ordem. Cada fase ganha uma cor no calendário.',
      items: {
        type: 'object', required: ['nome', 'treinos'], additionalProperties: false,
        properties: {
          nome: { type: 'string', minLength: 1, description: 'Nome da fase.' },
          treinos: {
            type: 'array', minItems: 1,
            description: 'Em ordem, um por dia de treino. A fase dura tantos dias de treino quantos forem os treinos.',
            items: {
              type: 'object', required: ['exercicios'], additionalProperties: false,
              properties: {
                nome: { type: 'string', description: 'Nome curto do treino (opcional).' },
                voltas: inteiro(1, 'Quantas vezes a lista de exercícios se repete em circuito. Padrão 1.'),
                descanso_entre_voltas_s: inteiro(0, 'Descanso entre voltas, em segundos.'),
                exercicios: {
                  type: 'array', minItems: 1,
                  items: {
                    type: 'object', required: ['codigo'], additionalProperties: false,
                    properties: {
                      codigo: { enum: catalogo.map((e) => e.codigo), description: 'Código do catálogo (modelos/exercicios.json).' },
                      series: inteiro(1, 'Séries. Padrão 1.'),
                      repeticoes: inteiro(1, 'Só para exercícios do tipo repeticoes.'),
                      duracao_s: inteiro(1, 'Só para exercícios do tipo tempo, em segundos.'),
                      descanso_s: inteiro(0, 'Descanso depois de cada série, em segundos.'),
                    },
                    allOf: [
                      {
                        if: { properties: { codigo: { enum: codigos('repeticoes') } } },
                        then: { required: ['repeticoes'], not: { required: ['duracao_s'] } },
                      },
                      {
                        if: { properties: { codigo: { enum: codigos('tempo') } } },
                        then: { required: ['duracao_s'], not: { required: ['repeticoes'] } },
                      },
                    ],
                  },
                },
              },
            },
          },
        },
      },
    },
  },
});

console.log(`${catalogo.length} exercícios no catálogo, ${novas} imagens novas.`);
