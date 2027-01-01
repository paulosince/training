import { test } from 'node:test';
import assert from 'node:assert/strict';
import { calcularJornada } from '../js/dominio/jornada.js';

// Plano com duas fases: 3 treinos na primeira, 2 na segunda.
const treino = { exercicios: [{ codigo: 'agachamento', series: 1, repeticoes: 10 }] };
const plano = {
  id: 'p1', inicio: '2027-01-04', criado_em: '2027-01-03T10:00:00Z',
  conteudo: { formato: 1, nome: 'Teste', fases: [
    { nome: 'A', treinos: [treino, treino, treino] },
    { nome: 'B', treinos: [treino, treino] },
  ] },
};
let n = 0;
const feito = (dia, hora = '12:00') => ({
  id: `f${n++}`, plano_id: 'p1', fase: 0, posicao: 0, dia, feito_em: `${dia}T${hora}:00`,
});

// 2027-01-03 é domingo.
const base = { planos: [plano], diasDescanso: [0] };

test('sem treinos feitos, projeta a fila a partir do início e pula o descanso', () => {
  const j = calcularJornada({ ...base, feitos: [], hoje: '2027-01-04' });
  assert.equal(j.sequencia, 0);
  assert.equal(j.proximo.fase, 0);
  assert.deepEqual(
    ['2027-01-04', '2027-01-05', '2027-01-06', '2027-01-07', '2027-01-08'].map((d) => j.dias.get(d).fase),
    [0, 0, 0, 1, 1],
  );
  assert.equal(j.dias.get('2027-01-04').hoje, true);
  assert.equal(j.fim, '2027-01-08');
});

test('dias seguidos contam a sequência e o domingo de descanso não quebra', () => {
  const feitos = ['2027-01-04', '2027-01-05', '2027-01-06', '2027-01-07', '2027-01-08', '2027-01-09'].map((d) => feito(d));
  const p = { ...plano, conteudo: { ...plano.conteudo, fases: [{ nome: 'A', treinos: Array(10).fill(treino) }] } };
  const j = calcularJornada({ planos: [p], diasDescanso: [0], feitos, hoje: '2027-01-11' });
  assert.equal(j.dias.get('2027-01-10').tipo, 'descanso');
  assert.equal(j.sequencia, 6);
});

test('até 3 dias perdidos na semana viram congelamento', () => {
  const feitos = [feito('2027-01-04'), feito('2027-01-08')];
  const j = calcularJornada({ ...base, feitos, hoje: '2027-01-08' });
  for (const d of ['2027-01-05', '2027-01-06', '2027-01-07']) assert.equal(j.dias.get(d).tipo, 'congelado');
  assert.equal(j.sequencia, 2);
  assert.equal(j.congelamentosRestantes, 0);
});

test('o quarto dia perdido na semana zera a sequência e abre a recuperação', () => {
  const p = { ...plano, inicio: '2027-01-03', conteudo: { ...plano.conteudo, fases: [{ nome: 'A', treinos: Array(10).fill(treino) }] } };
  const feitos = [feito('2027-01-04')];
  const j = calcularJornada({ planos: [p], diasDescanso: [0], feitos, hoje: '2027-01-10' });
  assert.equal(j.dias.get('2027-01-07').tipo, 'congelado');
  assert.equal(j.dias.get('2027-01-08').tipo, 'perdido');
  assert.equal(j.sequencia, 0);
  assert.deepEqual(j.recuperacao, { sequenciaPerdida: 1, prazo: '2027-01-15' });
});

test('dois treinos no mesmo dia, com 4 horas entre eles, recuperam a sequência', () => {
  const p = { ...plano, inicio: '2027-01-03', conteudo: { ...plano.conteudo, fases: [{ nome: 'A', treinos: Array(10).fill(treino) }] } };
  const feitos = [feito('2027-01-04'), feito('2027-01-11', '08:00'), feito('2027-01-11', '12:30')];
  const j = calcularJornada({ planos: [p], diasDescanso: [0], feitos, hoje: '2027-01-11' });
  assert.equal(j.sequencia, 2);
  assert.equal(j.recuperacao, null);
});

test('dois treinos com menos de 4 horas não recuperam', () => {
  const p = { ...plano, inicio: '2027-01-03', conteudo: { ...plano.conteudo, fases: [{ nome: 'A', treinos: Array(10).fill(treino) }] } };
  const feitos = [feito('2027-01-04'), feito('2027-01-11', '08:00'), feito('2027-01-11', '10:00')];
  const j = calcularJornada({ planos: [p], diasDescanso: [0], feitos, hoje: '2027-01-11' });
  assert.equal(j.sequencia, 1);
  assert.notEqual(j.recuperacao, null);
});

test('treino feito hoje empurra a projeção para amanhã', () => {
  const j = calcularJornada({ ...base, feitos: [feito('2027-01-04')], hoje: '2027-01-04' });
  assert.equal(j.dias.get('2027-01-04').feito, true);
  assert.equal(j.dias.get('2027-01-05').feito, false);
  assert.equal(j.proximo.posicao, 1);
});

test('dia de descanso fora da projeção ainda aparece como descanso', () => {
  const j = calcularJornada({ ...base, feitos: [], hoje: '2027-01-04' });
  assert.equal(j.diaDe('2027-03-07').tipo, 'descanso');
  assert.equal(j.diaDe('2027-03-08'), null);
  assert.equal(j.diaDe('2026-12-27'), null);
});

test('sem plano não há fila nem sequência', () => {
  const j = calcularJornada({ planos: [], feitos: [], diasDescanso: [0], hoje: '2027-01-04' });
  assert.equal(j.proximo, null);
  assert.equal(j.sequencia, 0);
});

test('plano com início no futuro não substitui o atual antes da hora', () => {
  const novo = {
    id: 'p2', inicio: '2027-02-01', criado_em: '2027-01-05T10:00:00Z',
    conteudo: { formato: 1, nome: 'Novo', fases: [{ nome: 'Nova fase', treinos: [treino, treino] }] },
  };
  const longo = { ...plano, conteudo: { ...plano.conteudo, fases: [{ nome: 'A', treinos: Array(60).fill(treino) }] } };
  const j = calcularJornada({ planos: [longo, novo], diasDescanso: [0], feitos: [feito('2027-01-04')], hoje: '2027-01-06' });
  assert.equal(j.proximo.plano.id, 'p1');
  assert.equal(j.proximoPlano.id, 'p2');
  assert.equal(j.dias.get('2027-01-30').faseNome, 'A');
  assert.equal(j.dias.get('2027-02-01').faseNome, 'Nova fase');
  assert.equal(j.dias.get('2027-02-02').faseNome, 'Nova fase');
  assert.equal(j.dias.get('2027-02-03'), undefined);
});

test('plano que ainda não começou não vira o treino de hoje', () => {
  const futuro = { ...plano, inicio: '2027-01-11' };
  const j = calcularJornada({ planos: [futuro], diasDescanso: [0], feitos: [], hoje: '2027-01-06' });
  assert.equal(j.proximo, null);
  assert.equal(j.proximoPlano.id, 'p1');
  assert.equal(j.dias.get('2027-01-11').tipo, 'treino');
});
