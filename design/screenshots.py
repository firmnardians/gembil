"""Assembles the README images from the output of ReadmePictures. Run through screenshots.sh.
The windows are the real interface. The menu bars are drawn, because Gembil cannot take pictures of the screen."""
import base64, sys
src, out = sys.argv[1:3]

def data(path): return "data:image/png;base64," + base64.b64encode(open(path, "rb").read()).decode()
def at(x, y, body): return f'<div style="position:absolute;left:{x}px;top:{y}px">{body}</div>'

def page(name, body):
    open(f"{out}/{name}.html", "w").write(
        f'<!doctype html><meta charset="utf-8"><body style="margin:0;overflow:hidden;font-family:-apple-system,sans-serif">{body}')

def window(name, width):
    return (f'<img src="{data(f"{src}/{name}.png")}" style="width:{width}px;display:block;border-radius:14px;'
            'box-shadow:0 0 0 .5px rgba(0,0,0,.3),0 18px 40px rgba(20,16,70,.32)">')

HIDDEN = ["envelope.fill", "bell.fill", "calendar", "paperplane.fill", "cloud.sun.fill", "externaldrive.fill", "key.fill",
          "bolt.fill", "camera.fill", "doc.on.clipboard", "thermometer.medium", "timer"]
CHOSEN = ["music.note", "bubble.left.fill"]
SYSTEM = ["wifi", "battery.75percent", "switch.2"]
TINT = "linear-gradient(90deg,rgba(79,69,230,.85),rgba(5,181,212,.85))"

SCENE = f"url({data(f'{src}/scene.png')}) 0 0/1200px 34px"

def symbols(names): return "".join(f'<img src="{data(f"{src}/symbol-{n}.png")}" style="height:20px;display:block">' for n in names)
def hamster(mood): return f'<img src="{data(f"Resources/Mascot/menubar-{mood}@2x.png")}" style="height:22px;display:block">'
def text(t, weight=500): return f'<span style="font-size:13px;font-weight:{weight};white-space:nowrap">{t}</span>'
LINE = '<i style="width:1px;height:14px;background:rgba(255,255,255,.6)"></i>'

def bar(width, items, back, radius=0):
    return (f'<div style="width:{width}px;height:34px;box-sizing:border-box;padding:0 14px;display:flex;align-items:center;justify-content:flex-end;'
            f'gap:16px;color:#fff;background:{back};border-radius:{radius}px">{items}</div>')

clock = text("Wed 30 Dec&ensp;09:41")
page("hero", '<div style="position:absolute;width:1200px;height:760px;background:linear-gradient(135deg,#8e8bff,#5a7df0 50%,#5cc9dc)"></div>'
     + at(0, 0, bar(1200, text("Work") + LINE + symbols(CHOSEN) + hamster("full") + symbols(SYSTEM) + clock, SCENE))
     + at(80, 116, window("compact", 580)) + at(540, 72, window("background", 580)))

def row(y, title, note, items, back):
    return (at(40, y, f'<div style="font-size:19px;font-weight:700;color:#1d1b3a">{title}<span style="font-size:15px;font-weight:400;color:#65628a;margin-left:10px">{note}</span></div>')
            + at(40, y + 34, bar(860, items, back, 10)))
page("before-after", '<div style="position:absolute;width:940px;height:330px;background:#eeedff;border-radius:18px"></div>'
     + row(26, "Before", "every icon, all the time", symbols(HIDDEN + CHOSEN + SYSTEM) + clock, "#5b5f7d")
     + row(124, "Compact", "only the icons you choose", symbols(CHOSEN) + hamster("full") + symbols(SYSTEM) + clock, TINT)
     + row(222, "One click on Gembil", "the hidden icons take their turn", symbols(HIDDEN) + hamster("open") + symbols(SYSTEM) + clock, TINT))

for name in ["modes", "separators", "background"]:
    page(name, at(40, 24, window(name, 580)))
page("download", '<div style="margin:4px;width:252px;height:56px;border-radius:28px;background:linear-gradient(#8e8bff,#4632c8);color:#fff;'
     'display:flex;align-items:center;justify-content:center;gap:10px;font-size:19px;font-weight:700;font-family:-apple-system,sans-serif">'
     '<svg width="18" height="20" viewBox="0 0 18 20" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'
     '<path d="M9 2v10M4.5 8 9 12.5 13.5 8M2 17.5h14"/></svg>Download for Mac</div>')
