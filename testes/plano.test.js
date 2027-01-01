import { test } from 'node:test';
import assert from 'node:assert/strict';
import { filaDeTreinos, exerciciosDoTreino, formatarRelogio, resumoDoExercicio } from '../js/dominio/plano.js';
import { POSES, desenharPose, posesDe } from '../js/dominio/figuras.js';
import { readFileSync } from 'node:fs';

const plano = JSON.parse(readFileSync(new URL('../docs/TRAINING_FORMAT.md', import.meta.url), 'utf8')
  .match(/```json\n(\{\n  "formato": 1,\n  "nome"[\s\S]*?)```/)[1]);

test('a fila segue as fases e os treinos na ordem do plano', () => {
  const fila = filaDeTreinos(plano);
  assert.equal(fila.length, 2);
  assert.deepEqual(fila.map((t) => [t.fase, t.posicao, t.nome]), [[0, 0, 'Treino A'], [0, 1, 'Treino B']]);
});

test('voltas de circuito viram séries a mais', () => {
  const catalogo = new Map([['marcha_no_lugar', { nome: 'Marcha no lugar', tipo: 'tempo' }], ['elevacao_bracos', { nome: 'Elevação dos braços', tipo: 'repeticoes' }]]);
  const [marcha, elevacao] = exerciciosDoTreino(plano.fases[0].treinos[1], catalogo);
  assert.equal(marcha.series, 2);
  assert.equal(marcha.descanso, 45);
  assert.equal(resumoDoExercicio(marcha), '2 × 40 s');
  assert.equal(resumoDoExercicio(elevacao), '2 × 8');
});

test('relógio em minutos e segundos', () => {
  assert.equal(formatarRelogio(65), '1:05');
  assert.equal(formatarRelogio(0.2), '0:01');
});

test('todo exercício do catálogo inicial tem desenho', () => {
  const sql = readFileSync(new URL('../banco/002_exercicios.sql', import.meta.url), 'utf8');
  const codigos = [...sql.matchAll(/\('([a-z_0-9]+)', '/g)].map((m) => m[1]);
  assert.equal(codigos.length, 20);
  assert.deepEqual(codigos.filter((c) => !POSES[c]), []);
  for (const c of codigos) for (const pose of posesDe(c)) assert.match(desenharPose(pose), /^<svg/);
});
