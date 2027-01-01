import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { codigosDosPlanos } from '../js/dominio/plano.js';

const raiz = new URL('..', import.meta.url).pathname;
const ler = (arquivo) => readFileSync(join(raiz, arquivo), 'utf8');
const json = (arquivo) => JSON.parse(ler(arquivo));
const catalogo = json('banco/catalogo.json');
const porCodigo = new Map(catalogo.map((e) => [e.codigo, e]));

test('catálogo: códigos únicos, no formato certo e com tipo conhecido', () => {
  assert.equal(porCodigo.size, catalogo.length);
  for (const e of catalogo) {
    assert.match(e.codigo, /^[a-z0-9]+(_[a-z0-9]+)*$/);
    assert.ok(['tempo', 'repeticoes'].includes(e.tipo), e.codigo);
    assert.ok(e.nome && e.grupo && e.equipamento && e.dica, e.codigo);
  }
});

test('arquivos gerados estão em dia com o catálogo (rode ferramentas/gerar-catalogo.mjs)', () => {
  const sql = ler('banco/002_exercicios.sql');
  const exportado = json('modelos/exercicios.json');
  const schema = json('modelos/treino.schema.json');
  const lista = json('imagens/exercicios/lista.json');
  const enumCodigos = schema.properties.fases.items.properties.treinos.items.properties.exercicios.items.properties.codigo.enum;
  assert.deepEqual(exportado.map((e) => e.codigo), catalogo.map((e) => e.codigo));
  assert.deepEqual([...enumCodigos].sort(), [...porCodigo.keys()].sort());
  for (const e of catalogo) {
    assert.ok(sql.includes(`('${e.codigo}', `), `${e.codigo} fora do SQL`);
    assert.ok(lista[e.codigo]?.length >= 1 && lista[e.codigo].length <= 3, `${e.codigo}: 1 a 3 imagens`);
    for (const arquivo of lista[e.codigo]) assert.ok(existsSync(join(raiz, 'imagens/exercicios', arquivo)), arquivo);
  }
});

test('o modelo de treino segue as mesmas regras que o banco confere', () => {
  const plano = json('modelos/treino.modelo.json');
  assert.equal(plano.formato, 1);
  assert.ok(plano.nome && plano.fases.length);
  for (const fase of plano.fases) {
    assert.ok(fase.nome && fase.treinos.length);
    for (const treino of fase.treinos) {
      assert.ok(treino.exercicios.length);
      for (const ex of treino.exercicios) {
        const item = porCodigo.get(ex.codigo);
        assert.ok(item, `código ${ex.codigo} não existe`);
        const campo = item.tipo === 'tempo' ? 'duracao_s' : 'repeticoes';
        const outro = item.tipo === 'tempo' ? 'repeticoes' : 'duracao_s';
        assert.ok(Number.isInteger(ex[campo]) && ex[campo] >= 1, `${ex.codigo} precisa de ${campo}`);
        assert.equal(ex[outro], undefined, `${ex.codigo} não leva ${outro}`);
        if (ex.series !== undefined) assert.ok(ex.series >= 1);
      }
    }
  }
  assert.ok(codigosDosPlanos([{ conteudo: plano }]).has('agachamento'));
});
