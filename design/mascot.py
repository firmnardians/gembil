"""Draws Gembil's mascot, a hamster that keeps menu bar icons in its cheeks. Same soft style as Bonbil.
python3 mascot.py <folder> writes one HTML page per image."""
import sys

LIGHT, MAIN, DARK, SHADE, INK = "#FFE9A8", "#FFC247", "#F5970F", "#A85400", "#3A1F05"
CREAM, PINK, BLUSH = "#FFF6E3", "#FF9FA0", "#FF7A45"
MOODS = ("full", "blink", "open", "asleep")


def blur(n):
    return f'<filter id="b{n}" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="{n}"/></filter>'


def ellipse(x, y, rx, ry, fill, more=""):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" {more}/>'


def both(x, y, *shape):
    """The same ellipse left and right. Not mirrored, so the light comes from one side."""
    return ellipse(x, y, *shape) + ellipse(320 - x, y, *shape)


# Light from the top left, darker edges below: this makes the flat shape look like a soft toy.
PUFF = f'''<filter id="puff" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB">
<feComponentTransfer in="SourceAlpha" result="inv"><feFuncA type="table" tableValues="1 0"/></feComponentTransfer>
<feGaussianBlur in="inv" stdDeviation="14" result="a"/><feOffset in="a" dx="-8" dy="-16" result="b"/><feFlood flood-color="{SHADE}" flood-opacity=".6"/><feComposite in2="b" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="dark"/>
<feGaussianBlur in="inv" stdDeviation="7" result="c"/><feOffset in="c" dx="5" dy="8" result="d"/><feFlood flood-color="#fff" flood-opacity=".7"/><feComposite in2="d" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="lite"/>
<feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="dark"/><feMergeNode in="lite"/></feMerge></filter>
<filter id="paw" x="-20%" y="-50%" width="140%" height="200%"><feDropShadow dx="0" dy="3" stdDeviation="3" flood-color="{SHADE}" flood-opacity=".45"/></filter>'''


def eye(x, y, rx, ry):
    return (ellipse(x, y, rx, ry, INK) + ellipse(x - rx * .3, y - ry * .36, rx * .38, ry * .34, "#fff")
            + ellipse(x + rx * .36, y + ry * .34, rx * .16, rx * .16, "#fff", 'opacity=".85"'))


def line(d, w=7):
    return f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def hamster(mood, x=0, y=0, size=320, holds_bar=False, in_menu_bar=False):
    is_open = mood == "open"
    k = 1.3 if in_menu_bar else 1  # larger eyes stay readable at 22 points
    ears = both(92, 76, 31, 31, "url(#fur)") + both(93, 80, 16, 16, PINK, 'opacity=".9"')
    if is_open:  # the cheeks are empty, so the face is taller and slimmer
        body = ellipse(160, 164, 100, 106, "url(#fur)")
        muzzle = ellipse(160, 212, 62, 48, CREAM, 'opacity=".95" filter="url(#b6)"')
        cheeks = both(84, 186, 17, 11, BLUSH, 'opacity=".5" filter="url(#b6)"')
        eyes = eye(120, 138, 16 * k, 20 * k) + eye(200, 138, 16 * k, 20 * k)
        mouth = (ellipse(160, 169, 9, 6.5, PINK)
                 + f'<path d="M124 188Q160 180 196 188Q204 248 160 248Q116 248 124 188Z" fill="{INK}"/>'
                 + ellipse(160, 236, 21, 11, "#FF7C86")
                 + '<path d="M146 184.500h28v13q0 5 -5 5h-18q-5 0 -5 -5z" fill="#fff"/>')
    else:
        body = ellipse(160, 160, 104, 100, "url(#fur)") + both(80, 198, 62, 56, "url(#fur)")
        muzzle = both(88, 204, 47, 40, CREAM, 'opacity=".95" filter="url(#b6)"') + ellipse(160, 206, 40, 34, CREAM, 'opacity=".95" filter="url(#b6)"')
        cheeks = both(64, 190, 18, 12, BLUSH, 'opacity=".5" filter="url(#b6)"')
        if mood == "full":
            eyes = eye(121, 146, 16 * k, 20 * k) + eye(199, 146, 16 * k, 20 * k)
        elif mood == "blink":
            eyes = line("M105 150q16 -15 32 0", 7 * k) + line("M183 150q16 -15 32 0", 7 * k)
        else:
            eyes = line("M105 146q16 14 32 0", 7 * k * k) + line("M183 146q16 14 32 0", 7 * k * k)
        mouth = ellipse(160, 174, 9, 6.5, PINK) + line("M144 188q8 9 16 0q8 9 16 0", 6)
    held = ""
    if holds_bar:  # a small menu bar with icons, held in both paws
        held = ('<rect x="78" y="231" width="164" height="42" rx="21" fill="#3A2A8C" opacity=".35" filter="url(#b6)" transform="translate(0 7)"/>'
                '<rect x="78" y="231" width="164" height="42" rx="21" fill="#fff"/>'
                + "".join(f'<circle cx="{cx}" cy="252" r="9.500" fill="{c}"/>' for cx, c in ((130, "#FF6B6B"), (160, "#4C8DFF"), (190, "#27B98A")))
                + f'<g filter="url(#paw)">{both(84, 250, 21, 18, "url(#fur)")}</g>')
    shadow = ellipse(160, 278, 92, 11, SHADE, 'opacity=".3" filter="url(#b8)"') if not in_menu_bar else ""
    return f'''<svg x="{x}" y="{y}" width="{size}" height="{size}" viewBox="0 0 320 320" overflow="visible">{shadow}
<g filter="url(#puff)">{ears}{body}</g>
{ellipse(118, 84, 34, 12, "#fff", 'opacity=".5" transform="rotate(-18 118 84)" filter="url(#b6)"')}
{muzzle}{cheeks}{eyes}{mouth}{held}</svg>'''


def page(view, body):
    return f'''<!doctype html><meta charset=utf-8><style>*{{margin:0}}svg{{display:block}}</style>
<svg xmlns="http://www.w3.org/2000/svg" width="100vw" height="100vh" viewBox="{view}"><defs>{blur(6)}{blur(8)}{PUFF}
<radialGradient id="fur" gradientUnits="userSpaceOnUse" cx="124" cy="80" r="230"><stop offset="0" stop-color="{LIGHT}"/><stop offset=".45" stop-color="{MAIN}"/><stop offset="1" stop-color="{DARK}"/></radialGradient>
<linearGradient id="back" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8E8BFF"/><stop offset="1" stop-color="#4632C8"/></linearGradient></defs>{body}</svg>'''


def icon(inner):
    # macOS icon grid: the tile fills 824 of 1024 points
    return page("0 0 1024 1024", f'''<rect x="100" y="112" width="824" height="824" rx="186" fill="#1b1030" opacity=".3" filter="url(#b8)"/>
<rect x="100" y="100" width="824" height="824" rx="186" fill="url(#back)"/>
<rect x="103" y="103" width="818" height="818" rx="183" fill="none" stroke="#fff" stroke-opacity=".35" stroke-width="6"/>{inner}''')


if __name__ == "__main__":
    pages = {"icon": icon(hamster("full", 137, 128, 750, holds_bar=True)),
             "icon-small": icon(hamster("full", 112, 92, 800))}
    for mood in MOODS:
        pages[f"mascot-{mood}"] = page("0 0 320 320", hamster(mood))
        if mood == "blink":
            continue  # only the settings window blinks
        # The menu bar is small: no shadow, and the face fills the image, centered like the icons next to it.
        pages[f"menubar-{mood}"] = page("14 12 292 292" if mood == "open" else "10 1 300 300", hamster(mood, in_menu_bar=True))
    for name, html in pages.items():
        open(f"{sys.argv[1]}/{name}.html", "w").write(html)
