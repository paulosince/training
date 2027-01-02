import {test} from 'node:test';import assert from 'node:assert/strict';import {readFileSync} from 'node:fs';import {MASSINHA} from '../js/dominio/massinha.js';
test('guias Massinha consistem em duas ou três poses estáticas de um mesmo personagem',()=>{
for(const [codigo,g] of Object.entries(MASSINHA)){
 assert.equal(typeof codigo,'string');
 assert.ok(g.etapas.length===2||g.etapas.length===3);
 assert.equal(new Set(g.etapas).size,g.etapas.length);
 assert.match(g.arquivo,/^massinha\/[a-z_]+\.png$/);
 const b=readFileSync(new URL('../imagens/exercicios/'+g.arquivo,import.meta.url));
 assert.equal(b.subarray(0,8).toString('hex'),'89504e470d0a1a0a');
 const w=b.readUInt32BE(16),h=b.readUInt32BE(20);
 assert.ok(w>=g.etapas.length*300&&h>=400);
 assert.ok(g.proporcao>=.45&&g.proporcao<=1.1);
 assert.ok(Math.abs((w/h)/g.etapas.length-g.proporcao)<.01);
 assert.ok(g.etapas.every(e=>typeof e==='string'&&e.length>0));
}
});
