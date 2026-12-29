#!/usr/bin/env python3
"""Ridisegna logo e immagini dello store (disegni originali, SVG -> PNG)."""
import pathlib, subprocess

here = pathlib.Path(__file__).resolve().parent
out = here.parent
FONT = "font-family='Noto Sans, sans-serif'"
DEFS = """<defs>
<linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='#2b3a67'/><stop offset='1' stop-color='#101426'/></linearGradient>
<linearGradient id='tile' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#3daee9'/><stop offset='1' stop-color='#1d6fb8'/></linearGradient>
</defs>"""


def text(x, y, s, size=30, fill="#eff0f1", weight=400, anchor="start"):
    return f"<text x='{x}' y='{y}' {FONT} font-size='{size}' font-weight='{weight}' fill='{fill}' text-anchor='{anchor}'>{s}</text>"


def rect(x, y, w, h, fill, r=0, extra=""):
    return f"<rect x='{x}' y='{y}' width='{w}' height='{h}' rx='{r}' fill='{fill}' {extra}/>"


def mark(x, y, s):
    """Il simbolo: un monitor con il grafico, sopra una barra delle applicazioni."""
    return (f"<g transform='translate({x} {y}) scale({s / 512})'>"
            + rect(16, 16, 480, 480, "url(#tile)", 112)
            + rect(88, 100, 336, 232, "#14182b", 28)
            + "<polyline points='112,262 168,262 204,168 252,292 296,212 326,248 400,248' fill='none' stroke='#5ef2a0' stroke-width='22' stroke-linecap='round' stroke-linejoin='round'/>"
            + rect(88, 372, 336, 56, "#ffffff", 20)
            + "".join(rect(110 + i * 54, 386, 30, 28, "#1d6fb8", 8) for i in range(3))
            + rect(360, 394, 42, 12, "#9aa5b1", 6)
            + "</g>")


def save(name, w, h, body):
    svg = here / f"{name}.svg"
    svg.write_text(f"<svg xmlns='http://www.w3.org/2000/svg' width='{w}' height='{h}' viewBox='0 0 {w} {h}'>{DEFS}{body}</svg>\n")
    subprocess.run(["rsvg-convert", str(svg), "-o", str(out / f"{name}.png")], check=True)


def heading(title, subtitle):
    return (rect(0, 0, 1920, 1080, "url(#bg)") + mark(110, 80, 150)
            + text(300, 150, title, 62, weight=700) + text(300, 210, subtitle, 32, "#b8c2e0"))


def menu_row(x, y, label, icon="", highlight=False, dim="#eff0f1"):
    body = rect(x + 10, y, 620, 58, "#3daee9", 10, "fill-opacity='0.35'") if highlight else ""
    return body + icon + text(x + 80, y + 39, label, 28, dim)


save("logo", 512, 512, mark(0, 0, 512))
# La stessa copia va dentro il widget.
(here.parents[1] / "package/contents/images/logo.svg").write_text((here / "logo.svg").read_text())

x, y = 640, 400
dots = lambda yy: rect(x + 34, yy + 17, 24, 24, "#7f8c9d", 6)
save("anteprima-1-menu", 1920, 1080,
     heading("Task Manager Menu Entry", "Right-click the taskbar, open your system monitor")
     + rect(x, y, 640, 320, "#2a2e32", 18, "stroke='#565b61' stroke-width='2'")
     + menu_row(x, y + 16, "System Monitor", mark(x + 24, y + 22, 46), True)
     + rect(x + 20, y + 88, 600, 2, "#565b61")
     + menu_row(x, y + 100, "Add or Manage Widgets…", dots(y + 100))
     + menu_row(x, y + 164, "Configure Icons-Only Task Manager…", dots(y + 164))
     + menu_row(x, y + 228, "Show Panel Configuration", dots(y + 228))
     + rect(260, 900, 1400, 110, "#2a2e32", 24)
     + "".join(rect(300 + i * 100, 924, 62, 62, c, 14) for i, c in enumerate(["#3daee9", "#f67400", "#27ae60", "#9b59b6"]))
     + text(1610, 966, "14:30", 30, anchor="end")
     + f"<path d='M {x+320} {y+340} L {x+320} 890' stroke='#3daee9' stroke-width='3' stroke-dasharray='8 10' fill='none'/>"
     + text(1620, 1055, "Illustration", 22, "#7f8aa8", anchor="end"))

x, y = 560, 340
rows = ""
for i, (name, note) in enumerate([("System Monitor", "KDE Plasma"), ("Mission Center", "if installed"),
                                   ("btop++", "terminal"), ("Htop", "terminal")]):
    yy = y + 130 + i * 92
    rows += f"<circle cx='{x+80}' cy='{yy}' r='17' fill='none' stroke='#3daee9' stroke-width='4'/>"
    if i == 0:
        rows += f"<circle cx='{x+80}' cy='{yy}' r='9' fill='#3daee9'/>"
    rows += text(x + 130, yy + 12, name, 36) + text(x + 720, yy + 10, note, 26, "#9aa5b1", anchor="end")
save("anteprima-2-scelta", 1920, 1080,
     heading("You choose the monitor", "Name and icon in the menu follow your choice")
     + rect(x, y, 800, 540, "#2a2e32", 22, "stroke='#565b61' stroke-width='2'")
     + text(x + 60, y + 66, "Which monitor do you want to use?", 34, weight=700) + rows
     + rect(x + 600, y + 462, 150, 56, "#3daee9", 10) + text(x + 675, y + 500, "OK", 28, "#101426", 700, "middle")
     + text(1620, 1055, "Illustration", 22, "#7f8aa8", anchor="end"))
