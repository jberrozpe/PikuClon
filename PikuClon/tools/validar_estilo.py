#!/usr/bin/env python3
"""Validador de las reglas de estilo ¡Piku Chispazo! (docs/ESTILO_PIKUNIKU.md v3).

Uso:
    python tools/validar_estilo.py            # revisa recursos/sprites/*.svg y recursos/vestuario/*.svg
    python tools/validar_estilo.py --escenas  # además revisa repetición en escenas
    python tools/validar_estilo.py --verbose  # muestra cada sprite OK

Código de salida 1 si hay algún FAIL.
"""

import glob
import os
import re
import sys
import xml.etree.ElementTree as ET

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TAGS_PROHIBIDOS = ("text", "linearGradient", "radialGradient", "filter", "image")
ATRIBUTOS_PROHIBIDOS = ("style", "stroke-dasharray")
COLORES_PROHIBIDOS = {"#000000", "#000"}
PRIMITIVAS = {"rect", "circle", "ellipse", "path", "polygon", "polyline", "line"}

MAX_FORMAS = 28
MAX_FORMAS_COMPLEJO = 48
COMPLEJOS = {
    "dojo", "templo_tibetano", "pagoda", "casa_roja", "casa_azul",
    "casa_amarilla", "casita_bosque", "cabana_alpina", "cabina_inglesa",
    "entrada_cueva", "arco_piedra", "globo_viaje", "maquina_fuegos",
    "gradas_plaza", "tejado_espana", "casa_queso", "cofre_tesoro",
    "camello", "camello_detallado", "jeque", "palmera", "palmera_detallada",
    "oasis", "formacion_roca", "pared_cueva", "monton_monedas",
    "monton_monedas_b", "monton_monedas_c", "joyas_grandes", "tesoro_genio",
    "volcan_fuji", "montanas_alpes", "colinas_japon", "noche_espana",
    "big_ben", "buckingham", "tower_bridge", "tileset_londres_atlas",
    "casa_bavara", "torre_cuco", "cabana_alpina_hd", "castillo_fondo",
}
STROKE_MIN, STROKE_MAX = 1.4, 2.6
LINEA_MIN, LINEA_MAX = 1.8, 4.5


class Resultado:
    def __init__(self, ruta):
        self.ruta = ruta
        self.errores = []
        self.avisos = []

    def fail(self, msg):
        self.errores.append(msg)

    def warn(self, msg):
        self.avisos.append(msg)

    @property
    def estado(self):
        if self.errores:
            return "FAIL"
        return "WARN" if self.avisos else "OK"


def _hereda_atributo(nodo, padres, attr):
    actual = nodo
    while actual is not None:
        val = actual.get(attr)
        if val:
            return val
        actual = padres.get(actual)
    return ""


def revisar_svg(ruta):
    res = Resultado(os.path.relpath(ruta, RAIZ))
    try:
        arbol = ET.parse(ruta)
    except ET.ParseError as exc:
        res.fail(f"XML inválido: {exc}")
        return res

    raiz = arbol.getroot()
    padres = {hijo: padre for padre in raiz.iter() for hijo in padre}

    ancho = raiz.get("width", "")
    alto = raiz.get("height", "")
    view = raiz.get("viewBox", "")
    if not ancho or not alto:
        res.fail("sin width/height")
    if view:
        partes = view.replace(",", " ").split()
        if len(partes) == 4 and (
            partes[2] != ancho.replace("px", "").strip()
            or partes[3] != alto.replace("px", "").strip()
        ):
            res.warn("viewBox no coincide con width/height")

    formas = 0
    contornados = 0
    grosores = []
    grosores_ext = []
    sin_round = 0
    negros_puros = 0

    for nodo in raiz.iter():
        etiqueta = nodo.tag.split("}")[-1]
        if etiqueta in TAGS_PROHIBIDOS:
            res.fail(f"elemento prohibido <{etiqueta}>")
        for atributo in ATRIBUTOS_PROHIBIDOS:
            if nodo.get(atributo):
                res.fail(f"atributo prohibido {atributo}")
        opacidad = nodo.get("opacity")
        if opacidad:
            try:
                if float(opacidad) < 0.35:
                    res.fail(f"opacidad {opacidad} < 0.35")
            except ValueError:
                pass
        for campo in ("fill", "stroke"):
            color = (nodo.get(campo) or "").strip().lower()
            if color in COLORES_PROHIBIDOS:
                negros_puros += 1

        if etiqueta in PRIMITIVAS:
            formas += 1
            stroke_val = _hereda_atributo(nodo, padres, "stroke").lower()
            has_stroke = bool(stroke_val and stroke_val != "none")
            if has_stroke:
                contornados += 1
                cap = _hereda_atributo(nodo, padres, "stroke-linecap").lower()
                join = _hereda_atributo(nodo, padres, "stroke-linejoin").lower()
                fill_val = _hereda_atributo(nodo, padres, "fill").lower()
                es_trazo_suelto = etiqueta in ("line", "polyline") or fill_val == "none"
                if es_trazo_suelto:
                    if cap != "round":
                        sin_round += 1
                else:
                    if join != "round" or cap != "round":
                        sin_round += 1
                sw = _hereda_atributo(nodo, padres, "stroke-width")
                if sw:
                    try:
                        g = float(sw)
                        if es_trazo_suelto:
                            grosores_ext.append(g)
                        else:
                            grosores.append(g)
                    except ValueError:
                        pass

    if negros_puros > 0:
        res.fail(f"contiene {negros_puros} color(es) negro puro (#000/#000000)")
    if contornados == 0:
        res.fail("sin contornos visibles")
    if sin_round > 0:
        res.fail(f"{sin_round} trazo(s) sin stroke-linecap/linejoin='round'")

    nombre_archivo = os.path.splitext(os.path.basename(ruta))[0]
    limite = MAX_FORMAS_COMPLEJO if nombre_archivo in COMPLEJOS else MAX_FORMAS
    if formas > limite:
        res.fail(f"{formas} formas (máximo {limite})")

    for g in grosores:
        if g < STROKE_MIN or g > STROKE_MAX:
            res.fail(f"contorno relleno de {g} px (se espera {STROKE_MIN}-{STROKE_MAX})")
            break
    for g in grosores_ext:
        if g < LINEA_MIN or g > LINEA_MAX:
            res.fail(f"trazo sin relleno de {g} px (se espera {LINEA_MIN}-{LINEA_MAX})")
            break

    return res


def revisar_escenas():
    """Repetición por PANTALLA (ventana de 1152 px), no por nivel entero."""
    EXENTOS = {
        "tablon_madera.svg", "diana_madera.svg", "roca_nieve.svg",
        "yeti.svg", "pieza_brillante.svg", "estrella.svg",
        "confetti_objeto.svg", "jarron.svg", "monton_monedas.svg",
        "monton_monedas_b.svg", "monton_monedas_c.svg", "joyas.svg",
        "joyas_grandes.svg", "plataforma_madera.svg", "pared_cueva.svg",
        "hierba.svg", "edelweiss.svg", "farolillo.svg", "banderines.svg",
    }
    problemas = []
    for escena in sorted(glob.glob(os.path.join(RAIZ, "escenas", "*.tscn"))):
        texto = open(escena, encoding="utf-8", errors="ignore").read()
        if "ext_resource" not in texto:
            continue
        recursos = {}
        for m_ext in re.finditer(r'\[ext_resource\s+([^\]]+)\]', texto):
            attrs = m_ext.group(1)
            if 'type="Texture2D"' not in attrs:
                continue
            mp = re.search(r'(?:^|\s)path="([^"]+)"', attrs)
            mi = re.search(r'(?:^|\s)id="([^"]+)"', attrs)
            if mp and mi:
                recursos[mi.group(1)] = mp.group(1)

        pos_nodos = {}
        bloques = re.split(r"(?m)^\[node ", texto)[1:]
        for bloque in bloques:
            cabecera = bloque.split("\n", 1)[0]
            mn = re.search(r'name="([^"]+)"', cabecera)
            mparent = re.search(r'parent="([^"]+)"', cabecera)
            pos = re.search(r'position = Vector2\(([-\d.]+), ([-\d.]+)\)', bloque)
            if mn and pos:
                ruta_nodo = mn.group(1) if not mparent or mparent.group(1) == "." else f"{mparent.group(1)}/{mn.group(1)}"
                pos_nodos[ruta_nodo] = float(pos.group(1))

        elementos = []
        for bloque in bloques:
            cabecera = bloque.split("\n", 1)[0]
            if 'type="Sprite2D"' not in cabecera:
                continue
            m = re.search(r'texture = ExtResource\("([^"]+)"\)', bloque)
            pos = re.search(r'position = Vector2\(([-\d.]+), ([-\d.]+)\)', bloque)
            if not m or not pos:
                continue
            escala = re.search(r'scale = Vector2\(([-\d.]+), ([-\d.]+)\)', bloque)
            ruta = recursos.get(m.group(1), m.group(1))
            if os.path.basename(ruta) in EXENTOS:
                continue
            x_abs = float(pos.group(1))
            mparent = re.search(r'parent="([^"]+)"', cabecera)
            if mparent and mparent.group(1) != ".":
                x_abs += pos_nodos.get(mparent.group(1), 0.0)
            elementos.append((x_abs, os.path.basename(ruta),
                              escala.groups() if escala else ("1", "1")))

        elementos.sort()
        for i, (x, ruta, escala) in enumerate(elementos):
            ventana = [(x2, r2) for x2, r2, e2 in elementos[i:]
                       if x2 - x <= 1152.0 and (r2, e2) == (ruta, escala)]
            if len(ventana) > 2:
                problemas.append(
                    f"{os.path.basename(escena)}: {len(ventana)}× {ruta} "
                    f"juntos a escala {escala} (máximo 2 por pantalla)")
                break
    return problemas


def main():
    argumentos = sys.argv[1:]
    verbose = "--verbose" in argumentos

    rutas = sorted(
        glob.glob(os.path.join(RAIZ, "recursos", "sprites", "*.svg"))
        + glob.glob(os.path.join(RAIZ, "recursos", "vestuario", "*.svg"))
        + glob.glob(os.path.join(RAIZ, "assets", "**", "*.svg"), recursive=True)
    )
    resultados = [revisar_svg(r) for r in rutas]

    fallos = [r for r in resultados if r.estado == "FAIL"]
    avisos = [r for r in resultados if r.estado == "WARN"]

    print(f"Revisando {len(resultados)} SVGs (sprites + vestuario + assets)…\n")
    for res in resultados:
        if res.estado == "OK" and not verbose:
            continue
        print(f"[{res.estado}] {res.ruta}")
        for e in res.errores:
            print(f"    ✗ {e}")
        for a in res.avisos:
            print(f"    · {a}")

    if "--escenas" in argumentos:
        print("\nRepetición en escenas:")
        problemas = revisar_escenas()
        if problemas:
            for p in problemas:
                print(f"    ✗ {p}")
            fallos.append(True)
        else:
            print("    OK")

    print(f"\nResumen: {len(resultados) - len(fallos) - len(avisos)} OK, "
          f"{len(avisos)} WARN, {len(fallos)} FAIL")
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())
