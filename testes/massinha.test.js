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

test('os dois novos guias de costas constam no catálogo e na biblioteca',()=>{
 const catalogo=JSON.parse(readFileSync(new URL('../modelos/exercicios.json',import.meta.url),'utf8'));
 const fonte=JSON.parse(readFileSync(new URL('../banco/catalogo.json',import.meta.url),'utf8'));
 const lista=JSON.parse(readFileSync(new URL('../imagens/exercicios/lista.json',import.meta.url),'utf8'));
 const schema=JSON.parse(readFileSync(new URL('../modelos/treino.schema.json',import.meta.url),'utf8'));
 const codigos=schema.properties.fases.items.properties.treinos.items.properties.exercicios.items;
 const tela=readFileSync(new URL('../js/telas/aba-treino.js',import.meta.url),'utf8');
 for(const codigo of ['remada_baixa_polias','puxada_alta_maquina']){
  const item=catalogo.find(x=>x.codigo===codigo);assert.ok(item);assert.equal(item.tipo,'repeticoes');assert.equal(item.grupo,'costas');
  assert.equal(fonte.find(x=>x.codigo===codigo).nome,item.nome);
  assert.deepEqual(lista[codigo],[MASSINHA[codigo].arquivo]);assert.deepEqual(item.imagens,lista[codigo]);
  assert.ok(codigos.properties.codigo.enum.includes(codigo));assert.ok(codigos.allOf[0].if.properties.codigo.enum.includes(codigo));assert.ok(tela.includes('"'+codigo+'"'));
 }
});
