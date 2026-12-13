#!/usr/bin/env python3
"""Render docs/splash.gif — an animated preview of the codex-free-splash boot sequence.

Mirrors bin/codex-free-splash (matrix rain, a typed ./codex-free --engage prompt,
a glitching title, a [ OK ] boot log, then READY) as a looping GIF for the README.

    python3 scripts/make-splash-gif.py
"""
import os
import random

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs", "splash.gif")
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"

W, H = 900, 480
FPS = 14
DUR = 4.8
BG = (5, 8, 11)
GREEN = (0, 255, 65)
DIM = (16, 120, 60)
PALE = (159, 252, 196)
WHITE = (214, 255, 230)
CYAN = (0, 229, 255)
AMBER = (255, 176, 0)
RED = (255, 51, 85)
GREY = (47, 155, 106)
RAIN = "01</>|=+*xΣλ7F#%&$"

CMD = "./codex-free --engage"
PROMPT = "root@tokenquest:~# "
SUB = "// CODEX EDITION — red team"
BOOT = [
    ("[ OK ]", GREEN, "free-model translator online", "::4001", CYAN),
    ("[ OK ]", GREEN, "8 providers linked", "auto-routing", PALE),
    ("[ OK ]", GREEN, "policy.py loaded", "user-controlled", PALE),
    ("[ OK ]", GREEN, "toolkit: nmap nuclei sqlmap ffuf", "16 tools", PALE),
    ("[ OK ]", GREEN, "air-gapped core", "offline ready", PALE),
    ("[ >> ]", AMBER, "awaiting engagement", "SCOPE.md required", AMBER),
]

f = ImageFont.truetype(FONT, 20)
fb = ImageFont.truetype(FONTB, 44)
fsub = ImageFont.truetype(FONT, 20)
CW = f.getbbox("0")[2]            # monospace cell width
LH = 26                          # line height for rain
MX, MY = 34, 24                  # text margin


def shade(c, k):
    return (int(c[0] * k), int(c[1] * k), int(c[2] * k))


def main():
    random.seed(11)
    cols = W // CW + 1
    grows = H // LH + 1
    heads = [random.uniform(-grows, 0) for _ in range(cols)]
    speeds = [random.uniform(0.15, 0.6) for _ in range(cols)]
    tails = [random.randint(4, 9) for _ in range(cols)]
    glyph = [[random.choice(RAIN) for _ in range(grows)] for _ in range(cols)]

    n_frames = int(DUR * FPS)
    frames = []
    for fi in range(n_frames):
        t = fi / FPS
        img = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(img)

        # matrix rain
        for x in range(cols):
            heads[x] += speeds[x]
            if heads[x] - tails[x] > grows:
                heads[x] = random.uniform(-6, 0)
                speeds[x] = random.uniform(0.15, 0.6)
                tails[x] = random.randint(4, 9)
            if random.random() < 0.18:
                glyph[x][random.randrange(grows)] = random.choice(RAIN)
            hy = int(heads[x])
            for k in range(tails[x] + 1):
                gy = hy - k
                if 0 <= gy < grows:
                    col = WHITE if k == 0 else shade(DIM, max(0.12, 1 - k / (tails[x] + 1)))
                    d.text((x * CW, gy * LH), glyph[x][gy], font=f, fill=col)

        # scanlines
        for y in range(0, H, 3):
            d.line([(0, y), (W, y)], fill=(0, 0, 0), width=1)

        def put(x, y, s, col, font=f, glitch=0.0):
            if not glitch:
                d.text((x, y), s, font=font, fill=col)
                return
            for i, ch in enumerate(s):
                c = GREY if random.random() < glitch else col
                g = random.choice("#%&$*/<>") if random.random() < glitch else ch
                d.text((x + i * CW, y), g, font=font, fill=c)

        y_prompt = MY
        put(MX, y_prompt, PROMPT, GREY)
        type_t = 0.9
        n = len(CMD) if t >= type_t else int(len(CMD) * (t / type_t))
        put(MX + len(PROMPT) * CW, y_prompt, CMD[:n], WHITE)
        if int(t * 2) % 2 == 0:
            d.rectangle([MX + (len(PROMPT) + n) * CW, y_prompt + 2,
                         MX + (len(PROMPT) + n) * CW + CW - 3, y_prompt + 22], fill=GREEN)

        if t > 0.9:
            g = max(0.0, 0.5 - (t - 0.9)) if t < 1.4 else 0.0
            put(MX, MY + 44, "TOKEN QUEST", GREEN, font=fb, glitch=g)
        if t > 1.05:
            put(MX + 2, MY + 100, SUB, CYAN, font=fsub, glitch=max(0.0, 0.4 - (t - 1.05)))

        y0 = MY + 150
        for i, (tag, tc, txt, ext, ec) in enumerate(BOOT):
            if t >= 1.35 + i * 0.22:
                y = y0 + i * LH
                put(MX, y, tag, tc)
                put(MX + 7 * CW, y, txt, PALE)
                put(MX + 46 * CW, y, ext, ec)

        if t > 3.05:
            y = y0 + len(BOOT) * LH + 10
            put(MX, y, "[ READY ]", GREEN, glitch=max(0.0, 0.3 - (t - 3.05)))
            put(MX + 11 * CW, y, "free-AI pentest agent", PALE)
            put(MX + 33 * CW, y, "// authorized targets only", RED)

        frames.append(img.quantize(colors=128, method=Image.FASTOCTREE))

    durs = [int(1000 / FPS)] * len(frames)
    durs[-1] = 1200                      # hold the final frame before looping
    frames[0].save(OUT, save_all=True, append_images=frames[1:], loop=0,
                   duration=durs, disposal=2, optimize=True)
    print(f"Wrote {OUT} ({len(frames)} frames, {os.path.getsize(OUT)//1024} KB)")


if __name__ == "__main__":
    main()
