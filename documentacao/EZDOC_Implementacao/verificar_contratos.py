"""Conferência estrutural local do contrato. Não executa chamadas de rede."""
from pathlib import Path
import re, json, yaml
from jsonschema import Draft202012Validator
p=Path(__file__).resolve().parent
api=yaml.safe_load((p/'openapi.yaml').read_text(encoding='utf-8'))
if api['openapi']!='3.1.0' or api['servers'][0]['url']!='/app-api/v1':
    raise ValueError('Versão ou prefixo divergente')
def verify(node):
    if isinstance(node,list):
        for child in node:verify(child)
    elif isinstance(node,dict):
        if '$ref' in node:
            ref=node['$ref']
            if not ref.startswith('#/'): raise ValueError(ref)
            branch=api
            for key in ref[2:].split('/'):branch=branch[key]
        for child in node.values():verify(child)
verify(api)
schemas=api['components']['schemas']
for schema in schemas.values():
    Draft202012Validator.check_schema(schema)
    if set(schema.get('required',[]))-set(schema.get('properties',{})):
        raise ValueError('Campo obrigatório sem definição')
ids=set()
for path,ops in api['paths'].items():
    for method,op in ops.items():
        k=op['operationId']
        if k in ids or op['x-phase'] not in (1,2):raise ValueError(k)
        ids.add(k)
        params={(r['name'],r['in']):r for r in op['parameters']}
        if len(params)!=len(op['parameters']):raise ValueError(k)
        if set(re.findall(r'{(\w+)}',path))!={a for a,b in params if b=='path'}:raise ValueError(path)
        if method!='get' and ('Idempotency-Key','header') not in params:raise ValueError(k)
        if '204' in op['responses'] and 'content' in op['responses']['204']:raise ValueError(k)
        for rule in op['security']:
            if set(rule)-set(api['components']['securitySchemes']):raise ValueError(k)
t=json.loads((p/'config'/'tempos.json').read_text())
if t['zone']!='America/Sao_Paulo' or t['timeSource']!='SERVER':raise ValueError('Relógio')
a=t['attendance']
if not (a['opensBeforeMinutes']>a['dueBeforeMinutes']>0 and a['individualReminderMinutes']>0):raise ValueError('Janela de presença')
if not 0<t['offers']['warningFraction']<1:raise ValueError('Aviso de oferta')
if any(v<=0 for obj in t.values() if type(obj)==dict for v in obj.values() if type(v) in (int,float)):raise ValueError('Duração inválida')
print(len(ids),'operações com IDs únicos,',len(schemas),'esquemas e parâmetros conferidos.')
