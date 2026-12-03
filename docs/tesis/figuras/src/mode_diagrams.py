"""Draw one sequence diagram per mode: what runs on the device, what runs in the app and what
travels between them (and the cloud), over which link and with what payload.

Outputs, next to this folder: modo-omnibus-diagrama.png and modo-supermercado-diagrama.png.
Renders SVG through headless Chrome, with the brand fonts from app/node_modules:
    python3 docs/tesis/figuras/src/mode_diagrams.py
"""
import os, subprocess, tempfile, html

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../../.."))
FONTS = os.path.join(ROOT, "app/node_modules/@expo-google-fonts")
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

INK = "#061D3A"; INK2 = "#33475E"; BLUE = "#1256D4"; GREEN = "#1FB57A"; GREEN_TXT = "#105E3F"
FOG = "#F4F6F8"; DEV_BG = "#E4EDFB"; APP_BG = "#E3F6EE"; CLOUD_BG = "#EEF0F3"; GRAY = "#5B6B7D"
LINKS = {"BLE": (BLUE, ""), "WiFi": (GREEN_TXT, ""), "Internet": (GRAY, "7 5")}

W = 1400
TOP = 20           # first row
LANE_HEAD = 70


def esc(s):
    return html.escape(s, quote=True)


def text_lines(x, y, lines, size=19, weight="400", fill=INK, anchor="middle", family="Plex", lh=1.3):
    out = []
    for i, ln in enumerate(lines):
        fam = {"Plex": "IBM Plex Sans", "Mono": "IBM Plex Mono", "Grot": "Space Grotesk"}[family]
        w = "600" if weight == "600" else weight
        out.append(f'<text x="{x}" y="{y + i * size * lh:.1f}" font-family="{fam}" font-size="{size}" '
                   f'font-weight="{w}" fill="{fill}" text-anchor="{anchor}">{esc(ln)}</text>')
    return "\n".join(out)


def render(title, lanes, rows, legend, out_png, note=None):
    """lanes: list of (key, name, sub, bg). rows: dicts with kind 'act' or 'msg'."""
    n = len(lanes)
    margin = 40
    lane_w = (W - 2 * margin) / n
    cx = {k: margin + lane_w * i + lane_w / 2 for i, (k, *_r) in enumerate(lanes)}
    y = TOP + LANE_HEAD + 24
    body = []
    step = 0
    for r in rows:
        if r["kind"] in ("act", "acts"):
            boxes = r["boxes"] if r["kind"] == "acts" else [r]
            h = 22 + 25 * max(len(b["text"]) for b in boxes)
            for b in boxes:
                bw = lane_w - 70
                x0 = cx[b["lane"]] - bw / 2
                stroke = GREEN if b.get("accent") else INK2
                body.append(f'<rect x="{x0}" y="{y}" width="{bw}" height="{h}" rx="12" fill="#FFFFFF" stroke="{stroke}" stroke-width="{3 if b.get("accent") else 1.6}"/>')
                body.append(text_lines(cx[b["lane"]], y + 31, b["text"], size=19))
            y += h + 18
        elif r["kind"] == "msg":
            step += 1
            col, dash = LINKS[r["link"]]
            x1, x2 = cx[r["src"]], cx[r["dst"]]
            label = r["text"]
            ly = y + 22
            body.append(text_lines((x1 + x2) / 2, ly, label, size=18, family="Mono", fill=INK))
            ay = ly + 18 * 1.3 * (len(label) - 1) + 30
            d = 1 if x2 > x1 else -1
            pad = 14
            body.append(f'<line x1="{x1 + d * pad}" y1="{ay}" x2="{x2 - d * (pad + 14)}" y2="{ay}" stroke="{col}" stroke-width="3.2" stroke-dasharray="{dash}"/>')
            tip = x2 - d * pad
            body.append(f'<path d="M{tip},{ay} L{tip - d * 18},{ay - 9} L{tip - d * 18},{ay + 9} Z" fill="{col}"/>')
            # channel chip at the arrow origin side
            chip = r["link"] + (" · " + r["proto"] if r.get("proto") else "")
            cw = 11.5 * len(chip) + 26
            chx = (x1 + x2) / 2 - cw / 2
            body.append(f'<rect x="{chx}" y="{ay - 15}" width="{cw}" height="30" rx="15" fill="{col}"/>')
            body.append(text_lines((x1 + x2) / 2, ay + 6, [chip], size=16, weight="600", fill="#FFFFFF"))
            y = ay + 30
        elif r["kind"] == "sep":
            body.append(f'<line x1="{margin + 10}" y1="{y + 8}" x2="{W - margin - 10}" y2="{y + 8}" stroke="{INK2}" stroke-width="1" stroke-dasharray="3 6"/>')
            body.append(f'<rect x="{W / 2 - 11 * len(r["text"]) / 2 - 18}" y="{y - 10}" width="{11 * len(r["text"]) + 36}" height="36" rx="8" fill="{FOG}"/>')
            body.append(text_lines(W / 2, y + 15, [r["text"]], size=18, weight="600", fill=INK2))
            y += 42
    bottom = y + 10
    # legend
    lx = margin + 10
    leg = []
    ly = bottom + 34
    for name, desc in legend:
        col, dash = LINKS[name]
        leg.append(f'<line x1="{lx}" y1="{ly}" x2="{lx + 60}" y2="{ly}" stroke="{col}" stroke-width="3.2" stroke-dasharray="{dash}"/>')
        leg.append(text_lines(lx + 74, ly + 6, [f"{name}: {desc}"], size=17, anchor="start", fill=INK2))
        ly += 32
    if note:
        leg.append(text_lines(lx, ly + 10, [note], size=17, anchor="start", fill=INK2, weight="600"))
        ly += 34
    H = int(ly + 20)
    lanes_svg = []
    for i, (k, name, sub, bg) in enumerate(lanes):
        x0 = margin + lane_w * i + 8
        lanes_svg.append(f'<rect x="{x0}" y="{TOP}" width="{lane_w - 16}" height="{bottom - TOP}" rx="18" fill="{bg}"/>')
        lanes_svg.append(text_lines(cx[k], TOP + 38, [name], size=24, family="Grot", weight="700"))
        lanes_svg.append(text_lines(cx[k], TOP + 64, [sub], size=16, fill=INK2))
        lanes_svg.append(f'<line x1="{cx[k]}" y1="{TOP + LANE_HEAD + 14}" x2="{cx[k]}" y2="{bottom - 10}" stroke="{INK2}" stroke-opacity="0.25" stroke-width="2"/>')
    head = ""
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<rect width="{W}" height="{H}" fill="#FFFFFF"/>
{head}
{"".join(lanes_svg)}
{"".join(body)}
{"".join(leg)}
</svg>'''
    css = "".join(
        f'@font-face{{font-family:"{fam}";font-weight:{wt};src:url("file://{os.path.join(FONTS, p)}");}}'
        for fam, wt, p in [("IBM Plex Sans", 400, "ibm-plex-sans/400Regular/IBMPlexSans_400Regular.ttf"),
                           ("IBM Plex Sans", 600, "ibm-plex-sans/600SemiBold/IBMPlexSans_600SemiBold.ttf"),
                           ("IBM Plex Mono", 400, "ibm-plex-mono/400Regular/IBMPlexMono_400Regular.ttf"),
                           ("Space Grotesk", 700, "space-grotesk/700Bold/SpaceGrotesk_700Bold.ttf")])
    page = f'<!doctype html><html><head><meta charset="utf-8"><style>{css}html,body{{margin:0;background:#fff}}</style></head><body>{svg}</body></html>'
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False, encoding="utf-8") as f:
        f.write(page)
        tmp = f.name
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                    f"--screenshot={out_png}", f"--window-size={W},{H}", "--force-device-scale-factor=2",
                    "--virtual-time-budget=3000", "file://" + tmp], check=True, capture_output=True)
    os.unlink(tmp)
    print(out_png, W, H)


def omnibus():
    lanes = [("dev", "Dispositivo", "en la patilla, sin internet", DEV_BG),
             ("app", "Aplicación", "en el teléfono", APP_BG)]
    rows = [
        {"kind": "act", "lane": "dev", "text": ["El usuario hace un clic en el botón"]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "BLE", "proto": "notificación", "text": ["modo = 1 (ómnibus)"]},
        {"kind": "act", "lane": "app", "text": ["Confirma «Modo ómnibus activado»"]},
        {"kind": "act", "lane": "dev", "accent": True, "text": ["En cada cuadro, el sensor IMX500", "detecta ómnibus y carteles",
                                                               "y la placa sigue cada vehículo"]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "BLE", "proto": "evento JSON", "text": ["{ t: \"bus\" }  se acerca un ómnibus"]},
        {"kind": "act", "lane": "dev", "accent": True, "text": ["Zoom sobre el cartel, recorte,", "OCR y validación contra",
                                                               "el catálogo de líneas"]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "BLE", "proto": "evento JSON", "text": ["línea y destino (texto)", "ej.: 115, Luis Braille"]},
        {"kind": "sep", "text": "Por dónde se escucha, según la elección del usuario"},
        {"kind": "acts", "boxes": [{"lane": "dev", "text": ["Salida por el dispositivo:", "reproduce los audios", "pregrabados en el transductor"]},
                                   {"lane": "app", "text": ["Salida por el teléfono:", "lo dice con la voz", "del sistema operativo"]}]},
        {"kind": "sep", "text": "Sólo para revisar el sistema (evidencia)"},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "BLE", "proto": "evento JSON", "text": ["hay evidencia de esta lectura"]},
        {"kind": "msg", "src": "app", "dst": "dev", "link": "WiFi", "proto": "HTTP GET", "text": ["pide /evidence/..."]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "WiFi", "proto": "HTTP", "text": ["cuadro y recorte (JPEG) y registro (JSON)"]},
    ]
    legend = [("BLE", "plano de control, siempre conectado; mensajes pequeños"),
              ("WiFi", "red propia del dispositivo, bajo demanda; imágenes y audio")]
    render("Modo ómnibus: el reconocimiento ocurre en el dispositivo", lanes, rows, legend,
           os.path.join(HERE, "..", "modo-omnibus-diagrama.png"),
           note="Todo el reconocimiento funciona sin conexión a internet.")


def supermercado():
    lanes = [("dev", "Dispositivo", "en la patilla", DEV_BG),
             ("app", "Aplicación", "en el teléfono", APP_BG),
             ("cloud", "Nube", "intermediario propio y modelo", CLOUD_BG)]
    rows = [
        {"kind": "act", "lane": "dev", "text": ["El usuario hace", "doble clic en el botón"]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "BLE", "proto": "evento JSON", "text": ["se pide una lectura"]},
        {"kind": "act", "lane": "app", "text": ["Tono breve de", "confirmación"]},
        {"kind": "msg", "src": "app", "dst": "dev", "link": "WiFi", "proto": "HTTP GET", "text": ["pide /photos/latest"]},
        {"kind": "act", "lane": "dev", "accent": True, "text": ["Saca la fotografía"]},
        {"kind": "msg", "src": "dev", "dst": "app", "link": "WiFi", "proto": "HTTP", "text": ["fotografía JPEG", "(1024 px)"]},
        {"kind": "msg", "src": "app", "dst": "cloud", "link": "Internet", "proto": "HTTPS", "text": ["imagen + instrucción"]},
        {"kind": "act", "lane": "cloud", "accent": True, "text": ["El modelo de visión", "identifica el producto"]},
        {"kind": "msg", "src": "cloud", "dst": "app", "link": "Internet", "proto": "HTTPS", "text": ["respuesta JSON:", "tipo, marca, detalle"]},
        {"kind": "act", "lane": "app", "text": ["Arma la frase", "(tipo, marca, detalle)"]},
        {"kind": "sep", "text": "Salida por el teléfono"},
        {"kind": "act", "lane": "app", "text": ["La dice con la voz", "del sistema operativo"]},
        {"kind": "sep", "text": "Salida por el dispositivo"},
        {"kind": "msg", "src": "app", "dst": "cloud", "link": "Internet", "proto": "HTTPS", "text": ["texto de la frase"]},
        {"kind": "msg", "src": "cloud", "dst": "app", "link": "Internet", "proto": "HTTPS", "text": ["audio sintetizado (MP3)"]},
        {"kind": "msg", "src": "app", "dst": "dev", "link": "WiFi", "proto": "HTTP POST", "text": ["audio (MP3) a /audio"]},
        {"kind": "act", "lane": "dev", "text": ["Lo reproduce", "en el transductor"]},
    ]
    legend = [("BLE", "plano de control, siempre conectado; mensajes pequeños"),
              ("WiFi", "red propia del dispositivo, bajo demanda; imágenes y audio"),
              ("Internet", "datos móviles del teléfono, hacia el intermediario propio")]
    render("Modo supermercado: el teléfono lleva la foto a la nube", lanes, rows, legend,
           os.path.join(HERE, "..", "modo-supermercado-diagrama.png"))


if __name__ == "__main__":
    omnibus()
    supermercado()
