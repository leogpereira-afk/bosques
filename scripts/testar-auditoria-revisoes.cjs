// Somente dados fictícios; apresentação não deve modificar a auditoria.
const {test}=require('node:test'),assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs');
const ctx=vm.createContext({window:{},document:{addEventListener(){}},console,Intl});
for(const f of ['ui.js','conciliacao.js'])vm.runInContext(fs.readFileSync(f,'utf8'),ctx);
const render=ctx.window.BSQ_CONCILIACAO.pendenciasAuditoria;
test('exibe atualização e histórico anterior sem reabrir ou alterar registros',()=>{
 const a={quando:'2026-01-01T12:00:00Z',ultimaAtualizacaoAuditoria:'2026-02-02T12:00:00Z',itens:[{titulo:'Atual',situacao:'Resolvido · vínculo verificado',revisadoEm:'2026-02-02T12:00:00Z',historicoRevisoes:[{quando:'2026-02-02T12:00:00Z',motivo:'Evidência conferida',anterior:{titulo:'Antigo',descricao:'<img src=x onerror=alert(1)>',situacao:'Pendente',proximoPasso:'Conferir documento'}}]},{titulo:'Parcial',situacao:'Parcialmente resolvido; documento pendente'}]};
 const antes=JSON.stringify(a),html=render(a);
 assert.match(html,/Última atualização/);assert.match(html,/02\/02\/(?:2026|26)/);
 assert.match(html,/Histórico de revisões/);assert.match(html,/Antigo/);assert.match(html,/Conferir documento/);
 assert.ok(html.includes('&lt;img'));assert.ok(!html.includes('<img'));
 assert.ok(html.includes('Parcialmente resolvido; documento pendente'));
 assert.equal(JSON.stringify(a),antes);
});
test('auditorias legadas e revisões malformadas não quebram a leitura',()=>{
 assert.equal(render(null),'');
 for(const historicoRevisoes of [null,{},[null,{}, {anterior:null}]])assert.doesNotThrow(()=>render({itens:[{titulo:'Legado',historicoRevisoes}]}));
 assert.match(render({itens:[{titulo:'Legado'}]}),/data não informada/);
});
