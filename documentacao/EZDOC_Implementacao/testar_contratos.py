"""Verifica os exemplos EZ-Doc offline com o OpenAPI ao lado deste arquivo.

Uso: python testar_contratos.py
Dependências: PyYAML >= 6 e jsonschema[format] >= 4.18.
A camada 'regra' é um oráculo de negócio local. A autorização efetiva,
a concorrência e o processamento dos arquivos exigem testes contra o servidor.
"""
from copy import deepcopy
from pathlib import Path
from urllib.parse import parse_qsl
import json
import re

import yaml
from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parent
API = yaml.safe_load((ROOT / "openapi.yaml").read_text(encoding="utf-8"))
BASE = "URLROOT" + API["servers"][0]["url"]
OPS = {op["operationId"]: (path, method, op)
       for path, methods in API["paths"].items() for method, op in methods.items()}
FORMAT = FormatChecker()


class Rejeitado(ValueError):
    def __init__(self, categoria, detalhe):
        self.categoria = categoria
        super().__init__(f"{categoria} — {detalhe}")


def exigir(condicao, detalhe, categoria="regra"):
    if not condicao:
        raise Rejeitado(categoria, detalhe)


def validar(valor, schema, local):
    # Referências locais do documento OpenAPI 3.1, validadas no dialeto 2020-12.
    root = {"components": API["components"], "allOf": [schema]}
    val = Draft202012Validator(root, format_checker=FORMAT)
    erro = next(val.iter_errors(valor), None)
    if erro:
        raise Rejeitado("schema", f"{local} {erro.json_path} — {erro.validator}")


def cabecalhos_e_parametros(req, path, method, op):
    exigir(req["method"] == method.upper(), "método", "http")
    url, _, query = req["url"].partition("?")
    modelo = re.sub(r"\{(\w+)\}", r"(?P<\1>[^/?]+)", BASE + path)
    rota = re.fullmatch(modelo, url)
    exigir(rota, "URL ou prefixo incorreto", "http")
    nomes = parse_qsl(query, keep_blank_values=True)
    exigir(len(nomes) == len(dict(nomes)), "query repetida", "http")
    params = {"path": rota.groupdict(), "query": dict(nomes), "header": req["headers"]}
    for p in op["parameters"]:
        k, loc = p["name"], p["in"]
        if k not in params[loc]:
            exigir(not p["required"], f"ausente {k}", "http")
            continue
        v=params[loc][k]
        if p["schema"].get("type")=="integer" and isinstance(v,str) and v.isdecimal():
            v=int(v)
        validar(v, p["schema"], f"{loc}.{k}")
    permitidos = {p["name"] for p in op["parameters"] if p["in"] == "query"}
    exigir(not(set(params["query"]) - permitidos), "query desconhecida", "http")


def autorizacao(idx, op, ctx, req):
    acesso = ctx["access"]
    auth = req["headers"].get("Authorization")
    if acesso=="WEB":
        exigir(auth is None and any("WebCookie" in alt for alt in op["security"]) and req["headers"].get("Cookie")=="__Host-ezdoc=<SESSAO>", "cookie ausente", "escopo")
        if req["method"]!="GET":
            exigir(bool(req["headers"].get("X-CSRF-Token")), "CSRF ausente", "escopo")
        return
    if not op["security"]:
        exigir(acesso == "PUBLIC" and auth is None, "sem bearer", "escopo")
        return
    mecanismo = {"AUTHORIZED": "Sessao", "SUPPLEMENT": "Restrita",
                 "FIRST_ACCESS": "Restrita"}.get(acesso)
    exigir(auth == f"Bearer <{acesso}>" and any(mecanismo in alt for alt in op["security"]),
           "credencial incompatível com operação", "escopo")
    if acesso == "FIRST_ACCESS":
        exigir(idx == "A03", "ticket de troca de senha", "escopo")
    if acesso == "SUPPLEMENT":
        # Descreve as operações restritas exercitadas nestes exemplos.
        exigir(idx in {"P08", "U01"}, "ticket fora do fluxo documentado", "escopo")
        if idx == "P08":
            alvo = f'/people/{ctx["personId"]}/requests/{ctx["requestId"]}/responses'
            exigir(req["url"] == BASE + alvo, "exigência alheia", "escopo")
        else:
            b = req["body"]
            exigir(b["purpose"] == "SUPPLEMENT" and b["targetId"] == ctx["requestId"]
                   and ctx["kind"] == "DOCUMENT", "upload de outro destino", "escopo")


def regras(idx, ctx, b, r, status):
    if idx=="E11" and status==200:
        exigir(("incidentId" in r)==(r["state"] in ("CREATED","EXISTING")), "inconsistência do incidente")
    if idx == "V01":
        libera = status == 200 and all(ctx["installed"][k] == r[k]
                    for k in ("platform", "channel", "version", "build"))
        exigir(ctx["expectedGate"] == ("ALLOW" if libera else "BLOCK"), "gate invertido")
    if status >= 400:
        exigir(r["status"] == status, "status divergente na resposta de problema")
        return
    if idx in {"E06", "O04"}:
        a, p = b["lawyerIds"], b["representativeIds"]
        dono = ctx["actorId"]
        if b["mode"] == "SOLO":
            exigir(a == [dono] and b["leadLawyerId"] == dono, "individual não é o titular")
        else:
            exigir(dono not in a+p and not set(a).intersection(p), "papéis incompatíveis")
            if ctx["kind"] == "HEARING":
                exigir(a and p, "audiência sem advogado ou preposto")
            for grupo, campo in [(a, "leadLawyerId"), (p, "leadRepresentativeId")]:
                exigir(not grupo or b[campo] in grupo, "executor fora da equipe")
        if idx == "E06":
            ids = [m["person"]["id"] for m in r["participants"]]
            exigir(len(set(ids)) == len(ids) and set(ids) == {dono, *a, *p},
                   "participantes divergentes")
    if idx == "P08":
        if ctx["kind"] == "DOCUMENT":
            exigir(b.get("uploadIds"), "documento obrigatório")
        else:
            exigir(b.get("text") and "uploadIds" not in b, "somente informação")
    if idx == "E07":
        exigir(r["method"] in {"DECLARATION", "ONLINE"} and
               not {"distanceMeters", "accuracyMeters", "justification"}.intersection(r),
               "dados de GPS em presença da fase 1")
    if idx == "U01":
        exigir(r["bytes"] == b["bytes"], "tamanho da reserva")
    if idx == "F05":
        exigir(r["preview"]["selection"] == b, "prévia divergente")
    if idx == "G02":
        exigir(r["method"] == b["method"], "modo de confirmação divergente")


def conferir(ex):
    idx = ex["operationId"]
    path, method, op = OPS[idx]
    req, res = ex["request"], ex["response"]
    exigir(ex["phase"] == op["x-phase"], "fase incorreta", "http")
    cabecalhos_e_parametros(req, path, method, op)
    if "requestBody" in op:
        exigir(req["headers"].get("Content-Type") == "application/json", "mídia", "http")
        validar(req.get("body"), op["requestBody"]["content"]["application/json"]["schema"], "entrada")
    else:
        exigir("body" not in req, "corpo imprevisto", "http")
    autorizacao(idx, op, ex["context"], req)
    status = res["status"]
    definicao = op["responses"].get(str(status))
    exigir(definicao, "status fora do contrato", "http")
    if "$ref" in definicao:
        definicao = API["components"]["responses"][definicao["$ref"].split("/")[-1]]
    media = res["headers"]["Content-Type"]
    exigir(media in definicao["content"], "mídia de resposta", "http")
    validar(res["body"], definicao["content"][media]["schema"], "saída")
    exigir(res["headers"]["X-Request-Id"] == req["headers"]["X-Request-Id"], "correlação")
    regras(idx, ex["context"], req.get("body"), res["body"], status)


def fluxo(ex):
    # Consistência entre exemplos sucessivos, sem transmitir nenhum arquivo.
    def resposta(nome):
        return ex[nome]["response"]["body"]
    def entrada(nome):
        return ex[nome]["request"]["body"]
    reserva = resposta("U01_ata")
    analise = resposta("U04_finalizar")
    pronto = resposta("U03_pronto")
    ata = resposta("E10_ata")
    ticket = resposta("A01_complemento")
    exigir(reserva["bytes"] > 15 * 1024**2, "ausente exemplo maior que 15 MiB")
    exigir(reserva["id"] == analise["id"] == pronto["id"] == entrada("E10_ata")["uploadId"],
           "upload divergente")
    exigir([x["state"] for x in (reserva, analise, pronto)] == ["OPEN", "SCANNING", "READY"],
           "transições do upload")
    exigir(analise["nextOffset"] == pronto["nextOffset"] == pronto["file"]["bytes"] == reserva["bytes"],
           "contagem de bytes")
    exigir(entrada("U04_finalizar")["sha256"] == pronto["file"]["sha256"] and
           ata["file"] == pronto["file"] and ata["eventId"] == entrada("U01_ata")["targetId"],
           "documento divergente")
    exigir(resposta("E07_declaracao") == resposta("E07_repetido"), "recibo duplicado")
    exigir(ticket["request"]["id"] == entrada("U01_complemento")["targetId"] ==
           resposta("P08_documento")["requestId"], "pedido divergente")
    exigir(entrada("P08_documento")["uploadIds"] == [resposta("U01_complemento")["id"]],
           "evidência divergente")


def negativos(ex):
    # Cada mutação isolada precisa falhar na camada indicada.
    pessoa = ex["E06_grupo"]["context"]["actorId"]
    invalido = [
        ("W01_sessao","escopo",{"request.headers.Cookie":""}),
        ("W02_renovar","escopo",{"request.headers.X-CSRF-Token":""}),
        ("W01_sessao","schema",{"response.body.refreshToken":"invalido"}),
        ("E11_alerta","regra",{"response.body.state":"COVERED"}),
        ("E11_alerta","schema",{"request.body.scheduleRevision":0}),
        ("E11_alerta","schema",{"request.body.phone":"proibido"}),
        ("U00_formatos","schema",{"response.body.formats":[]}),
        ("V01_ativa", "http", {"request.url":"URLROOT/app/version?platform=ANDROID&channel=TEST"}),
        ("V01_ativa", "schema", {"response.body.build":0}),
        ("V01_divergente", "regra", {"context.expectedGate":"ALLOW"}),
        ("V01_ativa", "escopo", {"request.headers.Authorization":"Bearer <AUTHORIZED>"}),
        ("A01_aprovada", "schema", {"request.body.cpf":"123"}),
        ("A01_aprovada", "schema", {"request.body.password":"abc"}),
        ("A01_aprovada", "schema", {"response.body.outcome":"REJECTED"}),
        ("A01_pendente", "schema", {"response.body.restrictedToken":"<INVALIDO>"}),
        ("A01_complemento", "schema", {"response.body.session":ex["A01_aprovada"]["response"]["body"]["session"]}),
        ("A03_troca", "escopo", {"context.access":"SUPPLEMENT","request.headers.Authorization":"Bearer <SUPPLEMENT>"}),
        ("P08_documento", "escopo", {"context.access":"FIRST_ACCESS","request.headers.Authorization":"Bearer <FIRST_ACCESS>"}),
        ("P08_documento", "escopo", {"context.personId":pessoa}),
        ("P08_documento", "regra", {"request.body":{"text":"Sem anexo"}}),
        ("P08_informacao", "schema", {"request.body.text":" "}),
        ("P08_informacao", "schema", {"request.body.text":"x"*701}),
        ("E06_grupo", "schema", {"request.headers.If-Match":"2"}),
        ("E06_grupo", "regra", {"request.body.leadLawyerId":pessoa}),
        ("E06_grupo", "regra", {"request.body":{"mode":"TEAM","lawyerIds":[pessoa],"representativeIds":[],"leadLawyerId":pessoa}}),
        ("E06_individual", "schema", {"request.body.representativeIds":[pessoa]}),
        ("E07_declaracao", "schema", {"request.body.latitude":0}),
        ("E07_declaracao", "schema", {"request.body.personId":pessoa}),
        ("E07_declaracao", "schema", {"request.body.confirmed":False}),
        ("E07_declaracao", "regra", {"response.body.distanceMeters":17}),
        ("E07_revogado", "regra", {"response.body.status":409}),
        ("E07_online", "escopo", {"context.access":"SUPPLEMENT","request.headers.Authorization":"Bearer <SUPPLEMENT>"}),
        ("O04_aceite", "schema", {"request.body.lawyerIds":[pessoa,pessoa]}),
        ("O04_aceite", "regra", {"request.body.representativeIds":[ex["O04_aceite"]["request"]["body"]["leadLawyerId"]]}),
        ("U01_ata", "schema", {"request.body.bytes":0}),
        ("U01_complemento", "escopo", {"request.body.targetId":pessoa}),
        ("U01_complemento", "escopo", {"request.body.purpose":"MINUTES"}),
        ("U04_finalizar", "schema", {"request.body.sha256":"digest-incompleto"}),
        ("E10_ata", "schema", {"request.body.uploadId":"id-invalido"}),
        ("E10_ata", "schema", {"request.body.author":pessoa}),
        ("F05_dia", "schema", {"request.body.paymentId":pessoa}),
        ("F05_comprovante", "schema", {"request.body.date":"2027-01-01"}),
        ("G02_gps", "schema", {"request.body.reading.latitude":91}),
        ("G02_gps", "schema", {"request.body":{"method":"GPS","confirmed":True}}),
        ("G02_negada", "schema", {"request.body.reading":ex["G02_gps"]["request"]["body"]["reading"]}),
        ("G02_fora", "schema", {"request.body.justification":"curta"}),
        ("G02_fora", "schema", {"request.body":{"method":"JUSTIFIED","confirmed":True,"reason":"OUTSIDE","justification":"Sem leitura do GPS."}}),
        ("C03_mensagem", "schema", {"request.body":{}}),
        ("C03_mensagem", "schema", {"request.body.text":" "}),
        ("C03_mensagem", "schema", {"request.body.text":"x"*2001}),
    ]
    for n, (nome, categoria, campos) in enumerate(invalido, 1):
        caso = deepcopy(ex[nome])
        for caminho, valor in campos.items():
            anterior = caso
            *partes, campo = caminho.split(".")
            for chave in partes:
                anterior = anterior[chave]
            anterior[campo] = valor
        try:
            conferir(caso)
        except Rejeitado as erro:
            if erro.categoria == categoria:
                continue
            raise RuntimeError(f"Negativo {n} de {nome} falhou na camada errada") from erro
        raise RuntimeError(f"Negativo {n} de {nome} foi aceito")
    return len(invalido)


def main():
    amostras = {p.stem: json.loads(p.read_text(encoding="utf-8"))
                for p in sorted((ROOT / "exemplos").glob("*.json"))}
    for nome, exemplo in amostras.items():
        try:
            conferir(exemplo)
        except Exception as erro:
            raise RuntimeError(f"Exemplo {nome} inválido") from erro
    fluxo(amostras)
    recusas = negativos(amostras)
    print(f"{len(amostras)} exemplos válidos em {len({e['operationId'] for e in amostras.values()})} operações.")
    print(f"{recusas} mutações inválidas rejeitadas. Consistência entre exemplos verificada.")
    print("Execução local, sem conexão com um servidor.")


if __name__ == "__main__":
    main()

