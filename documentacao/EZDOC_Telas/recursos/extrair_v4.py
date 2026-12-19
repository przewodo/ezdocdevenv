"""Reconstitui os recursos visuais da versão 4 do EZ-Doc. Python 3.9+."""
import argparse
import base64
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
from xml.etree import ElementTree as XML
from zipfile import ZipFile

NAMESPACE = ' xmlns="http://www.w3.org/2000/svg"'
BASE = Path(__file__).resolve().parent


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def hash256(data):
    return sha256(data).hexdigest()


def json_bytes(payload):
    return (json.dumps(payload, ensure_ascii=False, indent=2) + "\n").encode("utf-8")


def unique(pattern, source):
    values = re.findall(pattern, source, flags=re.S)
    require(len(values) == 1, "Padrão ausente ou ambíguo na V4 — " + pattern)
    return values[0]


def extract(archive, page):
    html = page.read_bytes()
    files, provenance = {}, {}
    fragments = {}
    methods = Counter()

    def add(name, content, origin, method, **more):
        require(name not in files, "Caminho duplicado — " + name)
        if name.endswith(".svg"):
            tree = XML.fromstring(content)
            require(tree.tag == "{http://www.w3.org/2000/svg}svg", "SVG inválido — " + name)
            more["viewBox"] = tree.attrib["viewBox"]
        files[name] = content
        provenance[name] = dict(origem=origin, metodo=method, bytes=len(content),
                                sha256=hash256(content), **more)
        methods[method] += 1

    def inline(name, svg, origin):
        require(svg.startswith("<svg ") and NAMESPACE not in svg, "Rever namespace — " + name)
        data = svg.replace("<svg ", "<svg" + NAMESPACE + " ", 1)
        require(data.replace(NAMESPACE, "", 1) == svg, "Divergência no SVG — " + name)
        fragments[name] = svg
        add("svg/" + name + ".svg", data.encode(), origin, "inline_xmlns",
            sha256_inline=hash256(svg.encode()))

    with ZipFile(archive) as z:
        number_uris = re.findall(rb"data:([a-zA-Z0-9/+.~-]+);base64,([a-zA-Z0-9+/=]+)", html)
        urls = Counter((mime.decode(), base64.b64decode(body, validate=True))
                       for mime, body in number_uris)
        for mime, src, target in [
            ("image/svg+xml", "assets/court.svg", "svg/court.svg"),
            ("image/svg+xml", "assets/favicon.svg", "svg/favicon.svg"),
            ("font/woff2", "assets/fonts/plus-jakarta-sans-latin-wght-normal.woff2",
             "fontes/plus-jakarta-sans-latin-wght-normal.woff2"),
        ]:
            data = z.read(src)
            require(urls[(mime, data)] == 1, "Divergência ou duplicidade em Base64 — " + src)
            urls[(mime, data)] -= 1
            add(target, data, src, "base64_igual_ao_zip", mime=mime)
        require(not +urls, "A versão contém novos arquivos Base64. Rever o inventário.")
        require(set(p for p in z.namelist() if p.startswith("assets/") and not p.endswith("/")) ==
                {"assets/court.svg", "assets/favicon.svg", "assets/fonts/LICENSE",
                 "assets/fonts/plus-jakarta-sans-latin-wght-normal.woff2"}, "Pasta assets mudou.")
        add("fontes/LICENSE", z.read("assets/fonts/LICENSE"), "assets/fonts/LICENSE", "copia_binaria")

        def source(name):
            raw = z.read(name)
            require(raw in html, "Fonte avulsa diverge do ZIP — " + name)
            return raw.decode("utf-8")

        data, app, theme, commercial, maps = [
            source("js/" + name + ".js") for name in ["data", "app", "theme", "comercial", "map"]
        ]
        count = sum(z.read(p).count(b"<svg ") for p in z.namelist() if p.endswith(".js"))
        require(count == 6, "Revisar as seis fábricas de SVG da V4.")
        common = unique(r"const ic=[^`]+`(<svg .*?</svg>)`", data)
        for code, src in [
            (unique(r"const icons=\{(.*?)\};", data), "js/data.js"),
            (unique(r"Object\.assign\(icons,\{(.*?)\}\);", app), "js/app.js"),
        ]:
            finder = r"([a-zA-Z0-9_]+):'([^']+)'"
            require(re.sub(finder, "", code).replace(",", "").strip() == "",
                    "Há definições não reconhecidas em " + src)
            for key, path in re.findall(finder, code):
                glyph = common.replace("${extra}", "").replace("${icons[name]||icons.info}", path)
                require("${" not in glyph and path in glyph, "Falha ao montar ícone — " + key)
                inline("icons/" + key, glyph, src + " · icons." + key + " + js/data.js · ic")
        require(len(fragments) == 43, "O catálogo de ícones mudou.")
        inline("logo", unique(r'const logo=`.*?(<svg .*?</svg>)', app), "js/app.js · logo")
        inline("icons/whatsapp", unique(r"const content='(<svg .*?</svg>)", commercial),
               "js/comercial.js · whatsapp")
        tpl = unique(r"const icon = mode => `(<svg .*?</svg>)`", theme)
        for mode, name in [("light", "sun"), ("dark", "moon")]:
            path = unique(mode + r": \{ name: '[^']+', path: '([^']+)'", theme)
            glyph = tpl.replace("${options[mode].path}", path)
            require(path in glyph, "Ícone de tema não reconhecido.")
            inline("icons/" + name, glyph, "js/theme.js · options." + mode + " + icon")
        add("originais-inline.json", json_bytes(dict(sorted(fragments.items()))),
            "SVG literal e saídas das funções da V4", "fragmentos_exatos")
        add("mapas/map.js", maps.encode(), "js/map.js", "copia_binaria")
        # O mapa urbano da V4 chama e(venue) para escapar o nome do local.
        helper = unique(r"(?m)^(const e=\(x\)=>String\([^\n]+)", data)
        add("mapas/escape.js", helper.encode(), "js/data.js · e", "trecho_exato")
        scales = {}
        for mode in ["light", "dark"]:
            path = "css/themes/" + mode + ".css"
            css = source(path)
            add("temas/" + mode + ".css", css.encode(), path, "copia_binaria")
            pairs = re.findall(r"(?m)^\s*--([a-z0-9-]+):\s*([^;]+);", css)
            require(len(pairs) == len(dict(pairs)) == 134, "Catálogo CSS alterado — " + mode)
            scales[mode] = dict(pairs)
        require(scales["light"].keys() == scales["dark"].keys(), "As paletas divergem.")
        pairs = {key: {m: scales[m][key] for m in scales} for key in scales["light"]}
        require(sum(k.startswith("map-") for k in pairs) == 46, "Rever cores do mapa.")
        add("temas/tokens.v4.json", json_bytes(pairs), "css/themes/{light,dark}.css",
            "pares_por_nome_sem_prefixo")
    manifest = {
        "prototipo": "EZ-Doc V4",
        "sha256_zip": hash256(archive.read_bytes()),
        "sha256_html": hash256(html),
        "recursos_svg_estaticos": sum(k.endswith(".svg") for k in files),
        "fragmentos_inline": len(fragments),
        "alteracao_arquivos_avulsos_inline": NAMESPACE,
        "elementos_por_metodo": dict(methods),
        "arquivos": dict(sorted(provenance.items())),
    }
    files["manifesto.json"] = json_bytes(manifest)
    files["SHA256SUMS"] = "".join(
        f"{hash256(blob)}  {name}\n" for name, blob in sorted(files.items())
    ).encode()
    return files


def check(directory, expected):
    for name, original in expected.items():
        target = directory / name
        require(target.is_file() and target.read_bytes() == original,
                "Arquivo ausente ou divergente — " + name)
    print("Arquivos conferidos —", len(expected))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, nargs="?", help="ZIP original do código-fonte V4")
    parser.add_argument("html", type=Path, nargs="?", help="HTML avulso da V4")
    parser.add_argument("--saida", type=Path, help="Usar uma nova pasta de saída.")
    parser.add_argument("--conferir", action="store_true", help="Comparar extração com a pasta do script.")
    args = parser.parse_args()
    if not args.archive and not args.html and args.conferir:
        lines = (BASE / "SHA256SUMS").read_text(encoding="utf-8").splitlines()
        for line in lines:
            checksum, name = line.split("  ", 1)
            require((BASE / name).is_file() and hash256((BASE / name).read_bytes()) == checksum,
                    "Arquivo ausente ou alterado — " + name)
        print("SHA-256 confirmado em", len(lines), "arquivos.")
        return
    require(args.archive and args.html, "Informe o ZIP e o HTML ou apenas --conferir.")
    outputs = extract(args.archive, args.html)
    if args.conferir:
        require(not args.saida, "Escolha --saida ou --conferir.")
        check(BASE, outputs)
    else:
        require(args.saida is not None, "Informe uma pasta vazia em --saida.")
        for name, data in outputs.items():
            require(not (args.saida / name).exists(), "Destino já existe — " + name)
        for name, data in outputs.items():
            dest = args.saida / name
            dest.parent.mkdir(exist_ok=True, parents=True)
            dest.write_bytes(data)
        check(args.saida, outputs)


if __name__ == "__main__":
    main()

