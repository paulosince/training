import {test} from 'node:test';import assert from 'node:assert/strict';import {readFileSync} from 'node:fs';
test('elíptico tem catálogo de tempo, ilustração e entrada na biblioteca',()=>{
 const ler=p=>JSON.parse(readFileSync(new URL('../'+p,import.meta.url),'utf8'));
 const e=ler('modelos/exercicios.json').find(e=>e.codigo==='eliptico');assert.ok(e);assert.equal(e.tipo,'tempo');assert.equal(e.grupo,'cardio');assert.deepEqual(e.imagens,['massinha/eliptico.png']);
 assert.equal(ler('banco/catalogo.json').find(e=>e.codigo==='eliptico').tipo,'tempo');assert.deepEqual(ler('imagens/exercicios/lista.json').eliptico,e.imagens);
 const b=readFileSync(new URL('../imagens/exercicios/'+e.imagens[0],import.meta.url));assert.equal(b.subarray(0,8).toString('hex'),'89504e470d0a1a0a');assert.equal(b.readUInt32BE(16),b.readUInt32BE(20));
 const schema=ler('modelos/treino.schema.json').properties.fases.items.properties.treinos.items.properties.exercicios.items;assert.ok(schema.properties.codigo.enum.includes('eliptico'));assert.ok(schema.allOf[1].if.properties.codigo.enum.includes('eliptico'));assert.ok(!schema.allOf[0].if.properties.codigo.enum.includes('eliptico'));
});
