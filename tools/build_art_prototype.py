#!/usr/bin/env python3
"""
Handcrafted RPG Maker 2003 / Ib / The Witch's House style pixel art prototype generator
for Project Mutsuki (《睦月》).

Generates:
  1. 24x32 pixel character spritesheets (72x160, 3 cols x 5 rows):
       - assets/sprites/mutsuki_adult.png
       - assets/sprites/mutsuki_teen.png
       - assets/sprites/mutsuki_child.png
  2. Rich lived-in room backdrops & atmospheric lighting overlays:
       - assets/rooms/apartment.png & apartment_fg.png (14x10 tiles = 224x160)
       - assets/rooms/apartment_morning.png & apartment_morning_fg.png (224x160)
       - assets/rooms/childhood_bedroom.png & childhood_bedroom_fg.png (12x10 tiles = 192x160)
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITE_DIR = os.path.join(ROOT, "assets", "sprites")
ROOM_DIR = os.path.join(ROOT, "assets", "rooms")
os.makedirs(SPRITE_DIR, exist_ok=True)
os.makedirs(ROOM_DIR, exist_ok=True)


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def put(img, x, y, col):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def blend_px(img, x, y, col):
    if not (0 <= x < img.width and 0 <= y < img.height):
        return
    sr, sg, sb, sa = col
    if sa <= 0:
        return
    if sa >= 255:
        img.putpixel((x, y), col)
        return
    dr, dg, db, da = img.getpixel((x, y))
    af = sa / 255.0
    nr = int(sr * af + dr * (1.0 - af) + 0.5)
    ng = int(sg * af + dg * (1.0 - af) + 0.5)
    nb = int(sb * af + db * (1.0 - af) + 0.5)
    na = min(255, int(sa + da * (1.0 - af) + 0.5))
    img.putpixel((x, y), (nr, ng, nb, na))


def fill_rect(img, x, y, w, h, col):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            put(img, xx, yy, col)


def blend_rect(img, x, y, w, h, col):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            blend_px(img, xx, yy, col)


def draw_pattern(img, ox, oy, rows, pal):
    for ry, line in enumerate(rows):
        for rx, ch in enumerate(line):
            if ch != "." and ch != " ":
                col = pal.get(ch)
                if col:
                    put(img, ox + rx, oy + ry, col)


def mirror_pattern(rows):
    return [line[::-1] for line in rows]


# ============================================================================
# 1. 24x32 RPG MAKER 2003 / IB / WITCH'S HOUSE CHARACTER SPRITESHEETS
# ============================================================================
# Each frame is 24x32 pixels. Feet rest cleanly around y=29..30.
# Palette keys:
#   O = soft dark indigo-plum outline (#1f1928)
#   H = hair deep shadow, h = hair mid, L = hair sheen highlight
#   S = skin base, s = skin warm shadow, B = soft blush
#   E = eye dark iris, e = eye soft lower sheen
#   C = collar / shirt cream-white, c = collar shadow
#   R = ribbon / collar accent / scarf
#   T = top/coat/cardigan base, t = top shadow, u = top highlight
#   K = skirt base, k = skirt shadow
#   W = socks/tights base, w = socks/tights shadow
#   F = shoe dark, f = shoe highlight
#   A = hairclip / small accent
#   P = pillow light, p = pillow shadow, q = pillow outline

MUTSUKI_DOWN_IDLE = [
    "........OOOOOOOO........",  # 0
    "......OOHhLLLLhHOO......",  # 1
    ".....OHhLLhhhhLLhHO.....",  # 2
    "....OHhhhHHHHHHhhhHO....",  # 3
    "....OHhhHHHHHHHHhhHO....",  # 4
    "...OHhhHhhHhhHhhHhhHO...",  # 5  layered bangs
    "...OHhHSShHSSHhSShHhO...",  # 6  bang tips peeking forehead
    "...OHhHSSSSSSSSSSHhHO...",  # 7
    "...OHhHSSEsSSsESSHhHO...",  # 8  closer expressive vertical eyes (6px gap)
    "...OHhHSSeSSSSesSHhHO...",  # 9
    "...OHhHSBSSSSSSBSBHHO...",  # 10 soft blush & side locks
    "....OHhHssSSSSssHhHO....",  # 11 chin & cheek shade
    "....OOHhHssssssHhHOO....",  # 12
    ".....OOHhOCCCCOhHOO.....",  # 13 neck & collar
    ".....OOTcCRRRRCcTOO.....",  # 14 shoulders + ribbon/collar
    "....OOTtuTCCCCtTuTOO....",  # 15 cardigan/blazer lapel
    "....OOTtTTuTTuTTtTOO....",  # 16
    "....OTtTTTuTTuTTTtTO....",  # 17 sleeves & torso folds
    "....OTtTTTuTTuTTTtTO....",  # 18
    "....OSOTTTuTTuTTTOSO....",  # 19 delicate hands at sides
    "....OsOTttttttttTOsO....",  # 20 waist/hem
    ".....OOKKkKKKKkKKOO.....",  # 21 pleated skirt
    ".....OKKkKKKKKKkKKO.....",  # 22
    "....OKKkKKkKKkKKkKKO....",  # 23
    "....OkkKKKKKKKKKKkkO....",  # 24 skirt bottom shadow
    ".....OOOWwO..OwWOOO.....",  # 25 legs/socks
    ".......OWwO..OwWO.......",  # 26
    ".......OWwO..OwWO.......",  # 27
    ".......OFFO..OFFO.......",  # 28 shoes
    "......OFfFO..OFfFO......",  # 29
    "......OOOOO..OOOOO......",  # 30
    "........................",  # 31
]

MUTSUKI_DOWN_STEP1 = [
    "........................",  # 0  gentle 1px walk bob
    "........OOOOOOOO........",  # 1
    "......OOHhLLLLhHOO......",  # 2
    ".....OHhLLhhhhLLhHO.....",  # 3
    "....OHhhhHHHHHHhhhHO....",  # 4
    "....OHhhHHHHHHHHhhHO....",  # 5
    "...OHhhHhhHhhHhhHhhHO...",  # 6
    "...OHhHSShHSSHhSShHhO...",  # 7
    "...OHhHSSSSSSSSSSHhHO...",  # 8
    "...OHhHSSEsSSsESSHhHO...",  # 9
    "...OHhHSSeSSSSesSHhHO...",  # 10
    "...OHhHSBSSSSSSBSBHHO...",  # 11
    "....OHhHssSSSSssHhHO....",  # 12
    "....OOHhHssssssHhHOO....",  # 13
    ".....OOHhOCCCCOhHOO.....",  # 14
    ".....OOTcCRRRRCcTOO.....",  # 15
    "....OOTtuTCCCCtTuTOO....",  # 16
    "....OTtTTTuTTuTTTtTO....",  # 17
    "...OSTtTTTuTTuTTTtTOO...",  # 18 slight left arm swing
    "...OsOOTTTuTTuTTTOSO....",  # 19
    ".....OOTttttttttTOsO....",  # 20
    ".....OOKKkKKKKkKKOO.....",  # 21
    "....OKKkKKKKKKkKKkO.....",  # 22
    "....OKKkKKkKKkKKkKKO....",  # 23
    ".....OkkKKKKKKKKkkO.....",  # 24
    "......OOWwO..OwWOO......",  # 25
    "......OWwO....OwWO......",  # 26
    "......OFFO....OwWO......",  # 27 left foot forward, right lifted
    ".....OFfFO....OFFO......",  # 28
    ".....OOOOO....OOOO......",  # 29
    "........................",  # 30
    "........................",  # 31
]

MUTSUKI_DOWN_STEP2 = [
    "........................",
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhhHHHHHHhhhHO....",
    "....OHhhHHHHHHHHhhHO....",
    "...OHhhHhhHhhHhhHhhHO...",
    "...OHhHSShHSSHhSShHhO...",
    "...OHhHSSSSSSSSSSHhHO...",
    "...OHhHSSEsSSsESSHhHO...",
    "...OHhHSSeSSSSesSHhHO...",
    "...OHhHSBSSSSSSBSBHHO...",
    "....OHhHssSSSSssHhHO....",
    "....OOHhHssssssHhHOO....",
    ".....OOHhOCCCCOhHOO.....",
    ".....OOTcCRRRRCcTOO.....",
    "....OOTtuTCCCCtTuTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "...OOTtTTTuTTuTTTtTSO...",
    "....OSOTTTuTTuTTTOOsO...",
    "....OsOTttttttttTOO.....",
    ".....OOKKkKKKKkKKOO.....",
    ".....OkKKkKKKKKKkKKO....",
    "....OKKkKKkKKkKKkKKO....",
    ".....OkkKKKKKKKKkkO.....",
    "......OOWwO..OwWOO......",
    "......OWwO....OwWO......",
    "......OWwO....OFFO......",
    "......OFFO....OFfFO.....",
    "......OOOO....OOOOO.....",
    "........................",
    "........................",
]

MUTSUKI_UP_IDLE = [
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhHHHHHHHHhhHO....",
    "....OHhHHHHHHHHHHhHO....",
    "...OHhHHHhLLLLhHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "....OHhHhHHHHHHhHhHO....",
    "....OOHhHhHHHHhHhHOO....",
    ".....OOOHhHHHHhHOOO.....",
    ".....OOTtTTTTTTtTOO.....",
    "....OOTtTTuTTuTTtTOO....",
    "....OOTtTTuTTuTTtTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "....OTtTTTuTTuTTTtTO....",
    "....OSOTTTuTTuTTTOSO....",
    "....OsOTttttttttTOsO....",
    ".....OOKKkKKKKkKKOO.....",
    ".....OKKkKKKKKKkKKO.....",
    "....OKKkKKkKKkKKkKKO....",
    "....OkkKKKKKKKKKKkkO....",
    ".....OOOWwO..OwWOOO.....",
    ".......OWwO..OwWO.......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OFFO.......",
    "......OFfFO..OFfFO......",
    "......OOOOO..OOOOO......",
    "........................",
]

MUTSUKI_UP_STEP1 = [
    "........................",
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhHHHHHHHHhhHO....",
    "....OHhHHHHHHHHHHhHO....",
    "...OHhHHHhLLLLhHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "....OHhHhHHHHHHhHhHO....",
    "....OOHhHhHHHHhHhHOO....",
    ".....OOOHhHHHHhHOOO.....",
    ".....OOTtTTTTTTtTOO.....",
    "....OOTtTTuTTuTTtTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "...OSTtTTTuTTuTTTtTOO...",
    "...OsOOTTTuTTuTTTOSO....",
    ".....OOTttttttttTOsO....",
    ".....OOKKkKKKKkKKOO.....",
    "....OKKkKKKKKKkKKkO.....",
    "....OKKkKKkKKkKKkKKO....",
    ".....OkkKKKKKKKKkkO.....",
    "......OOWwO..OwWOO......",
    "......OWwO....OwWO......",
    "......OFFO....OwWO......",
    ".....OFfFO....OFFO......",
    ".....OOOOO....OOOO......",
    "........................",
    "........................",
]

MUTSUKI_UP_STEP2 = [
    "........................",
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhHHHHHHHHhhHO....",
    "....OHhHHHHHHHHHHhHO....",
    "...OHhHHHhLLLLhHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHHHHHHHHHHHhHO...",
    "...OHhHHhHHHHHHhHHhHO...",
    "....OHhHhHHHHHHhHhHO....",
    "....OOHhHhHHHHhHhHOO....",
    ".....OOOHhHHHHhHOOO.....",
    ".....OOTtTTTTTTtTOO.....",
    "....OOTtTTuTTuTTtTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "...OOTtTTTuTTuTTTtTSO...",
    "....OSOTTTuTTuTTTOOsO...",
    "....OsOTttttttttTOO.....",
    ".....OOKKkKKKKkKKOO.....",
    ".....OkKKkKKKKKKkKKO....",
    "....OKKkKKkKKkKKkKKO....",
    ".....OkkKKKKKKKKkkO.....",
    "......OOWwO..OwWOO......",
    "......OWwO....OwWO......",
    "......OWwO....OFFO......",
    "......OFFO....OFfFO.....",
    "......OOOO....OOOOO.....",
    "........................",
    "........................",
]

MUTSUKI_LEFT_IDLE = [
    ".......OOOOOOO..........",
    ".....OOHhLLLhHOO........",
    "....OHhLLhhhLLhHO.......",
    "....OHhHHHHHHHhhHO......",
    "...OHhHHHHHHHHHhhO......",
    "...OHhHhhHHHHHHhHHO.....",
    "...OHhHSShHHHHHHhHO.....",
    "....OSSSShHHHHHHhHO.....",
    "....OSEsShHHHHHHhHO.....",
    "....OSeSShHHHHHHhHO.....",
    "....OSBSShHHHHHHhHO.....",
    ".....OssShHHHHHhHO......",
    "......OOsSHHHHHhOO......",
    ".......OOCCHHHHHOO......",
    "......OORCTtTTtOO.......",
    "......OOCtTTuTTtO.......",
    ".....OOTtTTTuTTtTO......",
    ".....OOTtTTTuTTtTO......",
    ".....OOTtTTTuTTtTO......",
    "......OOTtOSOTttO.......",
    "......OOTtOsOTttO.......",
    "......OOKKkKKkKKO.......",
    ".....OOKKkKKKKkKKO......",
    ".....OKKkKKkKKkKKO......",
    ".....OkkKKKKKKKKkO......",
    ".......OOOWwWwOOO.......",
    ".........OWwWO..........",
    ".........OWwWO..........",
    "........OFFFO...........",
    ".......OFfFFO...........",
    ".......OOOOOO...........",
    "........................",
]

MUTSUKI_LEFT_STEP1 = [
    "........................",
    ".......OOOOOOO..........",
    ".....OOHhLLLhHOO........",
    "....OHhLLhhhLLhHO.......",
    "....OHhHHHHHHHhhHO......",
    "...OHhHHHHHHHHHhhO......",
    "...OHhHhhHHHHHHhHHO.....",
    "...OHhHSShHHHHHHhHO.....",
    "....OSSSShHHHHHHhHO.....",
    "....OSEsShHHHHHHhHO.....",
    "....OSeSShHHHHHHhHO.....",
    "....OSBSShHHHHHHhHO.....",
    ".....OssShHHHHHhHO......",
    "......OOsSHHHHHhOO......",
    ".......OOCCHHHHHOO......",
    "......OORCTtTTtOO.......",
    "......OOCtTTuTTtO.......",
    ".....OOTtTTTuTTtTO......",
    "....OOTtTTTuTTtTTO......",
    "....OSOTtTTTuTTtTO......",
    "....OsOOTtttttttO.......",
    "......OOKKkKKkKKO.......",
    ".....OOKKkKKKKkKKO......",
    "....OOKKkKKkKKkKKKO.....",
    ".....OkkKKKKKKKKkkO.....",
    "......OOWwO..OWwOO......",
    ".....OOWwO....OWwO......",
    ".....OFFO......OWwO.....",
    "....OFfFO......OFFO.....",
    "....OOOOO......OOOO.....",
    "........................",
    "........................",
]

MUTSUKI_LEFT_STEP2 = [
    "........................",
    ".......OOOOOOO..........",
    ".....OOHhLLLhHOO........",
    "....OHhLLhhhLLhHO.......",
    "....OHhHHHHHHHhhHO......",
    "...OHhHHHHHHHHHhhO......",
    "...OHhHhhHHHHHHhHHO.....",
    "...OHhHSShHHHHHHhHO.....",
    "....OSSSShHHHHHHhHO.....",
    "....OSEsShHHHHHHhHO.....",
    "....OSeSShHHHHHHhHO.....",
    "....OSBSShHHHHHHhHO.....",
    ".....OssShHHHHHhHO......",
    "......OOsSHHHHHhOO......",
    ".......OOCCHHHHHOO......",
    "......OORCTtTTtOO.......",
    "......OOCtTTuTTtO.......",
    ".....OOTtTTTuTTtTO......",
    ".....OOTtTTTuTTtTSO.....",
    "......OOTtTTTuTTOsO.....",
    "......OOTttttttTOO......",
    "......OOKKkKKkKKO.......",
    ".....OOKKkKKKKkKKO......",
    ".....OKKkKKkKKkKKO......",
    ".....OkkKKKKKKKKkO......",
    ".......OOWwOWwOO........",
    "........OWwOWwO.........",
    ".......OFFOOWwO.........",
    "......OFfFOOFFO.........",
    "......OOOOOOOOO.........",
    "........................",
    "........................",
]

# Row 4 Col 0: Sitting quietly with knees tucked & hands folded in lap
MUTSUKI_SIT = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhhHHHHHHhhhHO....",
    "....OHhhHHHHHHHHhhHO....",
    "...OHhhHhhHhhHhhHhhHO...",
    "...OHhHSShHSSHhSShHhO...",
    "...OHhHSSSSSSSSSSHhHO...",
    "...OHhHSSEsSSsESSHhHO...",
    "...OHhHSSeSSSSesSHhHO...",
    "...OHhHSBSSSSSSBSBHHO...",
    "....OHhHssSSSSssHhHO....",
    "....OOHhHssssssHhHOO....",
    ".....OOHhOCCCCOhHOO.....",
    ".....OOTcCRRRRCcTOO.....",
    "....OOTtuTCCCCtTuTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "...OOTtTTTuTTuTTTtTOO...",
    "...OTtTTtOSSSSOtTTtTO...",
    "...OOKKkKOssssOKkKKOO...",
    "..OOKKkKKKKKKKKKKkKKOO..",
    "..OKKkKKkKKKKKKkKKkKKO..",
    "..OkkKKKKkKKKKkKKKKkkO..",
    "...OOOkkKKKKKKKKkkOOO...",
    "......OOWwO..OwWOO......",
    "......OFFFO..OFFFO......",
    "......OOOOO..OOOOO......",
    "........................",
]

# Row 4 Col 1: Quiet head-bowed pause pose
MUTSUKI_BOW = [
    "........................",
    "........OOOOOOOO........",
    "......OOHhLLLLhHOO......",
    ".....OHhLLhhhhLLhHO.....",
    "....OHhhhHHHHHHhhhHO....",
    "....OHhhHHHHHHHHhhHO....",
    "...OHhhHhhHhhHhhHhhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "...OHhHSSSSSSSSSSHhHO...",
    "...OHhHSSssssssSSHhHO...",
    "...OHhHssSSSSSSssHhHO...",
    "....OHhHssSSSSssHhHO....",
    "....OOHhHssssssHhHOO....",
    ".....OOHhOCCCCOhHOO.....",
    ".....OOTcCRRRRCcTOO.....",
    "....OOTtuTCCCCtTuTOO....",
    "....OOTtTTuTTuTTtTOO....",
    "....OTtTTTuTTuTTTtTO....",
    "....OTtTTTuTTuTTTtTO....",
    "....OSOTTTuTTuTTTOSO....",
    "....OsOTttttttttTOsO....",
    ".....OOKKkKKKKkKKOO.....",
    ".....OKKkKKKKKKkKKO.....",
    "....OKKkKKkKKkKKkKKO....",
    "....OkkKKKKKKKKKKkkO....",
    ".....OOOWwO..OwWOOO.....",
    ".......OWwO..OwWO.......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OFFO.......",
    "......OFfFO..OFfFO......",
    "......OOOOO..OOOOO......",
    "........................",
]

# Row 4 Col 2: Curled quietly with face buried in a plump cream pillow
MUTSUKI_PILLOW = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "......qqqqqqqqqqqq......",
    "....qqPPPPPPPPPPPPqq....",
    "...qPPPppPPPPPPppPPPq...",
    "...qPPpOOOOOOOOOOpPPq...",
    "...qPpOOHhLLLLhHOOpPq...",
    "...qPpOHhLLhhLLhHOpPq...",
    "...qPpOHhHHHHHHhHOpPq...",
    "....qpOHhHHHHHHhHOpq....",
    "....qqOHhHHHHHHhHOqq....",
    ".....OOHhHhHHhHhHOO.....",
    "....OOTtOOOOOOOOtTOO....",
    "...OOTtTTuTTTTuTTtTOO...",
    "...OTtTTTuTTTTuTTTtTO...",
    "...OTtTTTuTTTTuTTTtTO...",
    "....OOTttTTTTTTttTOO....",
    ".....OOKKKKKKKKKKOO.....",
    ".....OKKkKKKKKKkKKO.....",
    "......OOkkKKKKkkOO......",
    "........OOOOOOOO........",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
]


def shift_child_shorter(rows):
    """Give 7-year-old Mutsuki slightly more petite stature (2px shorter, plus hairclip)."""
    # Drop 2 middle torso/leg rows and pad 2 transparent rows at top so feet stay anchored at y=30
    trimmed = rows[:17] + rows[18:26] + rows[27:]
    out = ["." * 24, "." * 24] + trimmed[:30]
    # Add tiny warm amber hairclip on her left side bangs when facing down/sit
    res = []
    for idx, line in enumerate(out):
        if idx == 8 and "OHhHSSh" in line:
            line = line[:5] + "AA" + line[7:]
        res.append(line)
    return res


def build_mutsuki_sheet(variant):
    # Shared soft Ib / Witch's House porcelain & hair base
    base = {
        "O": hex_rgba("#1e1828"),
        "H": hex_rgba("#242034"),
        "h": hex_rgba("#35304c"),
        "L": hex_rgba("#504a6e"),
        "S": hex_rgba("#f5e0d2"),
        "s": hex_rgba("#dfbeac"),
        "B": hex_rgba("#ebb8ae"),
        "E": hex_rgba("#211829"),
        "e": hex_rgba("#4c3d62"),
        "P": hex_rgba("#ede6d8"),
        "p": hex_rgba("#cfc4b2"),
        "q": hex_rgba("#776d63"),
    }

    if variant == "adult":
        # 26yo Mutsuki: slate-charcoal knit cardigan over ivory blouse, muted dark skirt, tights
        pal = {
            **base,
            "C": hex_rgba("#ece4d6"),
            "c": hex_rgba("#cbc1b2"),
            "R": hex_rgba("#524858"),
            "T": hex_rgba("#444a5e"),
            "t": hex_rgba("#303546"),
            "u": hex_rgba("#5c637a"),
            "K": hex_rgba("#2f3242"),
            "k": hex_rgba("#212432"),
            "W": hex_rgba("#3a3848"),
            "w": hex_rgba("#292736"),
            "F": hex_rgba("#201c26"),
            "f": hex_rgba("#3e3848"),
            "A": hex_rgba("#504a6e"),
        }
    elif variant == "teen":
        # 17yo Mutsuki: deep navy blazer/sailor uniform, crisp white collar, muted crimson ribbon, white socks
        pal = {
            **base,
            "C": hex_rgba("#f0ece4"),
            "c": hex_rgba("#c9c5c0"),
            "R": hex_rgba("#9c444d"),
            "T": hex_rgba("#333f5a"),
            "t": hex_rgba("#232c42"),
            "u": hex_rgba("#49587a"),
            "K": hex_rgba("#293248"),
            "k": hex_rgba("#1d2436"),
            "W": hex_rgba("#e5dfd6"),
            "w": hex_rgba("#c2bab0"),
            "F": hex_rgba("#3d2a24"),
            "f": hex_rgba("#5b4137"),
            "A": hex_rgba("#504a6e"),
        }
    else:
        # 7yo Mutsuki: warm oatmeal-cream sweater, soft burgundy collar trim, warm umber skirt, amber clip
        pal = {
            **base,
            "H": hex_rgba("#292336"),
            "h": hex_rgba("#3c3550"),
            "L": hex_rgba("#5a5174"),
            "C": hex_rgba("#f5ece0"),
            "c": hex_rgba("#d8c8b6"),
            "R": hex_rgba("#a84d52"),
            "T": hex_rgba("#d9c2a3"),
            "t": hex_rgba("#b89d7d"),
            "u": hex_rgba("#ecdac0"),
            "K": hex_rgba("#6e4647"),
            "k": hex_rgba("#503133"),
            "W": hex_rgba("#f0e9de"),
            "w": hex_rgba("#cfc6b8"),
            "F": hex_rgba("#3b2824"),
            "f": hex_rgba("#5c4038"),
            "A": hex_rgba("#e2b45a"),
        }

    def adapt(pat):
        if variant == "child":
            return shift_child_shorter(pat)
        return pat

    rows_grid = [
        [adapt(MUTSUKI_DOWN_IDLE), adapt(MUTSUKI_DOWN_STEP1), adapt(MUTSUKI_DOWN_STEP2)],
        [adapt(MUTSUKI_UP_IDLE), adapt(MUTSUKI_UP_STEP1), adapt(MUTSUKI_UP_STEP2)],
        [adapt(MUTSUKI_LEFT_IDLE), adapt(MUTSUKI_LEFT_STEP1), adapt(MUTSUKI_LEFT_STEP2)],
        [
            mirror_pattern(adapt(MUTSUKI_LEFT_IDLE)),
            mirror_pattern(adapt(MUTSUKI_LEFT_STEP1)),
            mirror_pattern(adapt(MUTSUKI_LEFT_STEP2)),
        ],
        [adapt(MUTSUKI_SIT), adapt(MUTSUKI_BOW), MUTSUKI_PILLOW],
    ]

    sheet = Image.new("RGBA", (24 * 3, 32 * 5), (0, 0, 0, 0))
    for r, cols in enumerate(rows_grid):
        for c, pat in enumerate(cols):
            # Subtle soft ground shadow under feet (except pillow pose)
            if not (r == 4 and c == 2):
                blend_rect(sheet, c * 24 + 6, r * 32 + 29, 12, 2, (16, 12, 24, 92))
                blend_rect(sheet, c * 24 + 8, r * 32 + 30, 8, 1, (16, 12, 24, 64))
            draw_pattern(sheet, c * 24, r * 32, pat, pal)

    out_path = os.path.join(SPRITE_DIR, f"mutsuki_{variant}.png")
    sheet.save(out_path)
    return out_path


# ============================================================================
# 2. LIVED-IN IB / WITCH'S HOUSE ROOM PROTOTYPES
# ============================================================================
def draw_wood_planks(img, x0, y0, w, h, tones, seam_col, nail_col=None):
    """Rich RPG Maker style wood floor with staggered planks and subtle grain."""
    plank_h = 8
    for yy in range(y0, y0 + h):
        row_idx = (yy - y0) // plank_h
        in_row = (yy - y0) % plank_h
        for xx in range(x0, x0 + w):
            plank_w = 24
            stagger = (row_idx % 3) * 10
            px_in = (xx - x0 + stagger) % plank_w
            plank_id = (row_idx * 7 + (xx - x0 + stagger) // plank_w) % len(tones)
            col = tones[plank_id]
            if in_row == 0 or px_in == 0:
                col = seam_col
            elif in_row == 1:
                # Subtle top highlight bevel on each plank
                col = (min(255, col[0] + 6), min(255, col[1] + 5), min(255, col[2] + 4), 255)
            elif (xx * 3 + yy * 5) % 19 == 0 and in_row in (3, 5):
                col = (max(0, col[0] - 5), max(0, col[1] - 5), max(0, col[2] - 4), 255)
            put(img, xx, yy, col)
            if nail_col and in_row == 4 and px_in in (2, plank_w - 2):
                put(img, xx, yy, nail_col)


def draw_striped_wall(img, x0, y0, w, h, c1, c2, crown, trim, base_wood, base_dark):
    """Classic Ib / Witch's House 2-tile perspective wall with wallpaper stripes & wood wainscot."""
    for yy in range(y0, y0 + h):
        rel = yy - y0
        for xx in range(x0, x0 + w):
            if rel == 0:
                col = base_dark
            elif rel in (1, 2):
                col = crown
            elif rel == 3:
                col = trim
            elif rel >= h - 7:
                if rel == h - 7:
                    col = trim
                elif rel == h - 1:
                    col = base_dark
                else:
                    col = base_wood if (xx % 8 != 0) else base_dark
            else:
                # Soft vertical wallpaper stripe
                col = c1 if ((xx // 4) % 2 == 0) else c2
                if rel == 4:
                    col = (max(0, col[0] - 8), max(0, col[1] - 8), max(0, col[2] - 8), 255)
            put(img, xx, yy, col)


def draw_woven_rug(img, x, y, w, h, main_c, border_c, accent_c, fringe_c):
    # Subtle drop shadow
    blend_rect(img, x + 1, y + 1, w, h, (15, 12, 20, 65))
    fill_rect(img, x, y, w, h, border_c)
    fill_rect(img, x + 2, y + 2, w - 4, h - 4, accent_c)
    fill_rect(img, x + 3, y + 3, w - 6, h - 6, main_c)
    # Subtle woven texture
    for yy in range(y + 4, y + h - 4):
        for xx in range(x + 4, x + w - 4):
            if (xx + yy) % 4 == 0:
                blend_px(img, xx, yy, (255, 248, 232, 16))
            elif (xx - yy) % 6 == 0:
                blend_px(img, xx, yy, (20, 16, 26, 22))
    # Delicate left/right fringe tassels
    for yy in range(y + 2, y + h - 2, 2):
        put(img, x - 1, yy, fringe_c)
        put(img, x + w, yy, fringe_c)


def build_apartment_room(morning=False):
    """
    14x10 tiles (224x160 px) lived-in Tokyo 1K apartment:
      - Walls: y=0..31 (rows 1-2), side/bottom walls 1 tile thick (x=0, x=13, y=9)
      - Bed: x=16..47, y=28..66 (tiles x=2..3, y=3..4; reachable from right/bottom!)
      - Nightstand + glowing phone: x=48..63, y=30..47 (tile x=4, y=3)
      - Tall Window + curtains: x=64..95, y=4..31 (tiles x=5..6, y=2; interactable at x=5,y=2 from (5,3)!)
      - Potted trailing pothos on sill/stand: x=80..95, y=22..44 (tile x=6, y=3; interactable from (6,4) or (5,3)!)
      - Wall Calendar: x=112..127, y=8..28 (tile x=8, y=2; interactable from (8,3)!)
      - Writing Desk + lamp + dream diary + chair: x=144..175, y=28..48 (tiles x=10..11, y=3)
      - Bookshelf + moving box: x=176..207, y=16..47 (tiles x=12..13, y=3)
      - Mini-fridge & kettle: x=192..207, y=64..95 (tile x=13, y=5..6)
      - Genkan mat + shoes + umbrella stand: x=16..47, y=118..143 (tiles x=2..3, y=8..9)
    """
    W, H = 14 * 16, 10 * 16
    img = Image.new("RGBA", (W, H), hex_rgba("#121019"))
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    if morning:
        wall_c1, wall_c2 = hex_rgba("#a89d8e"), hex_rgba("#9f9485")
        crown, trim = hex_rgba("#766353"), hex_rgba("#524237")
        base_wood, base_dark = hex_rgba("#6a5646"), hex_rgba("#3f3128")
        floor_tones = [hex_rgba("#9b8064"), hex_rgba("#92775c"), hex_rgba("#8b7056"), hex_rgba("#a2876b")]
        seam_col = hex_rgba("#6c543f")
        nail_col = hex_rgba("#5a4534")
        border_outer = hex_rgba("#2b2320")
        border_inner = hex_rgba("#524136")
        sky_top, sky_bot = hex_rgba("#bfd2e4"), hex_rgba("#f4dfc0")
    else:
        wall_c1, wall_c2 = hex_rgba("#4c4755"), hex_rgba("#443f4c")
        crown, trim = hex_rgba("#38313d"), hex_rgba("#241e29")
        base_wood, base_dark = hex_rgba("#3c302c"), hex_rgba("#221a19")
        floor_tones = [hex_rgba("#59493f"), hex_rgba("#52433a"), hex_rgba("#4c3e36"), hex_rgba("#5e4e43")]
        seam_col = hex_rgba("#362b25")
        nail_col = hex_rgba("#2d231e")
        border_outer = hex_rgba("#16131c")
        border_inner = hex_rgba("#2d252b")
        sky_top, sky_bot = hex_rgba("#1a2238"), hex_rgba("#2b3654")

    # Outer architectural framing (16px border on left, right, bottom)
    fill_rect(img, 0, 0, W, H, border_outer)
    fill_rect(img, 14, 0, W - 28, H - 14, border_inner)

    # Back 2-tile perspective wall (x=16..207, y=0..31)
    draw_striped_wall(img, 16, 0, W - 32, 32, wall_c1, wall_c2, crown, trim, base_wood, base_dark)
    # Wood floorboards (x=16..207, y=32..143) - calm modern Japanese hardwood (no ship nails)
    draw_wood_planks(img, 16, 32, W - 32, H - 48, floor_tones, seam_col, None)

    # Ambient occlusion shadow along top wall base & side walls
    blend_rect(img, 16, 32, W - 32, 4, (12, 10, 18, 95))
    blend_rect(img, 16, 36, W - 32, 3, (12, 10, 18, 45))
    blend_rect(img, 16, 32, 3, H - 48, (12, 10, 18, 70))
    blend_rect(img, W - 19, 32, 3, H - 48, (12, 10, 18, 70))

    # Cozy woven center rug (x=76..148, y=76..118)
    if morning:
        draw_woven_rug(img, 74, 78, 76, 40, hex_rgba("#7f6c68"), hex_rgba("#5c4a48"), hex_rgba("#c8b6a2"), hex_rgba("#d8cbb8"))
    else:
        draw_woven_rug(img, 74, 78, 76, 40, hex_rgba("#4b4454"), hex_rgba("#342e3c"), hex_rgba("#7c6f78"), hex_rgba("#8a7f86"))

    # --- WALL DETAILS ---
    # 1. Small framed autumn/night print above bed (x=24..39, y=7..19)
    fill_rect(img, 24, 7, 16, 13, hex_rgba("#2b2121"))
    fill_rect(img, 25, 8, 14, 11, hex_rgba("#6e5849"))
    fill_rect(img, 26, 9, 12, 9, hex_rgba("#b9b0a0") if morning else hex_rgba("#5c6375"))
    fill_rect(img, 26, 14, 12, 4, hex_rgba("#6f7962") if morning else hex_rgba("#384048"))
    put(img, 34, 11, hex_rgba("#f0d894"))

    # 2. Tall Window with sheer curtains (x=64..95, y=4..29)
    fill_rect(img, 64, 4, 32, 26, hex_rgba("#261e20"))
    fill_rect(img, 65, 5, 30, 23, hex_rgba("#5d4b40") if morning else hex_rgba("#3d3332"))
    # Sky gradient inside panes
    for wy in range(7, 26):
        t = (wy - 7) / 18.0
        sc = (
            int(sky_top[0] * (1 - t) + sky_bot[0] * t),
            int(sky_top[1] * (1 - t) + sky_bot[1] * t),
            int(sky_top[2] * (1 - t) + sky_bot[2] * t),
            255,
        )
        fill_rect(img, 67, wy, 26, 1, sc)
    # Distant city skyline & warm apartment lights at night
    if not morning:
        fill_rect(img, 67, 19, 7, 7, hex_rgba("#181e30"))
        fill_rect(img, 75, 17, 9, 9, hex_rgba("#141928"))
        fill_rect(img, 85, 20, 8, 6, hex_rgba("#192032"))
        put(img, 69, 21, hex_rgba("#e5c882"))
        put(img, 78, 19, hex_rgba("#f0d89c"))
        put(img, 81, 22, hex_rgba("#b9cde8"))
        put(img, 88, 22, hex_rgba("#e8c982"))
        # Subtle winter crescent/star
        put(img, 87, 9, hex_rgba("#e9e6d8"))
    else:
        fill_rect(img, 67, 20, 8, 6, hex_rgba("#9aa6b5"))
        fill_rect(img, 76, 18, 9, 8, hex_rgba("#8c99a8"))
        fill_rect(img, 86, 21, 7, 5, hex_rgba("#98a4b2"))
    # Window muntins (crossbar)
    fill_rect(img, 79, 6, 2, 21, hex_rgba("#4c3e36"))
    fill_rect(img, 66, 16, 28, 2, hex_rgba("#4c3e36"))
    # Curtain rod & sheer tied curtains on left/right edges
    fill_rect(img, 62, 3, 36, 2, hex_rgba("#2b2324"))
    curt_l = hex_rgba("#e6dfd2") if morning else hex_rgba("#8e8a96")
    curt_s = hex_rgba("#c8bfb0") if morning else hex_rgba("#6c6876")
    for cy in range(5, 27):
        w_curt = 5 if cy < 17 else (4 if cy < 22 else 5)
        fill_rect(img, 65, cy, w_curt, 1, curt_l if cy % 2 == 0 else curt_s)
        fill_rect(img, 95 - w_curt, cy, w_curt, 1, curt_l if cy % 2 == 0 else curt_s)
    # Wooden windowsill
    fill_rect(img, 63, 27, 34, 3, hex_rgba("#765d4b") if morning else hex_rgba("#4e3e35"))
    fill_rect(img, 63, 29, 34, 1, hex_rgba("#2a201d"))

    # 3. Wall Calendar at x=112..127 (tile x=8, y=2)
    fill_rect(img, 114, 7, 13, 16, hex_rgba("#241e24"))
    fill_rect(img, 115, 8, 11, 14, hex_rgba("#ece4d4") if morning else hex_rgba("#cfc7b8"))
    fill_rect(img, 115, 8, 11, 4, hex_rgba("#9e4347") if morning else hex_rgba("#7d383e"))
    # Tiny date grid dots
    for gy in (14, 16, 18, 20):
        for gx in (117, 119, 121, 123):
            put(img, gx, gy, hex_rgba("#4c464a"))
    put(img, 123, 20, hex_rgba("#b04242"))  # Dec 31 red circle hint

    # 4. Compact Wall AC unit at top-right (x=152..182, y=5..13)
    fill_rect(img, 152, 5, 30, 9, hex_rgba("#2a2630"))
    fill_rect(img, 153, 6, 28, 7, hex_rgba("#ccc7be") if morning else hex_rgba("#8a8890"))
    fill_rect(img, 155, 10, 24, 2, hex_rgba("#525059"))
    put(img, 178, 8, hex_rgba("#6aa876"))  # tiny soft power LED

    # --- FURNITURE (every pixel shaded like Ib / Witch's House) ---
    # A. Single Bed (x=16..45, y=26..64 -> solid tiles (2,3), (3,3), (2,4), (3,4) -> bed at x=2..3, y=3..4)
    # Bedside mat & slippers on right of bed (x=48..58, y=52..62)
    draw_woven_rug(img, 48, 52, 16, 10, hex_rgba("#78655e") if morning else hex_rgba("#4a424c"),
                   hex_rgba("#554642") if morning else hex_rgba("#322c36"),
                   hex_rgba("#9c8a7e") if morning else hex_rgba("#645a64"),
                   hex_rgba("#b2a294") if morning else hex_rgba("#6e656f"))
    # Slippers
    fill_rect(img, 51, 55, 4, 5, hex_rgba("#2c2428"))
    fill_rect(img, 52, 56, 2, 3, hex_rgba("#9e8c84"))
    fill_rect(img, 57, 55, 4, 5, hex_rgba("#2c2428"))
    fill_rect(img, 58, 56, 2, 3, hex_rgba("#9e8c84"))

    # Bed drop shadow
    blend_rect(img, 17, 63, 30, 4, (12, 10, 18, 95))
    # Wooden headboard
    fill_rect(img, 17, 24, 28, 10, hex_rgba("#241a18"))
    fill_rect(img, 18, 25, 26, 8, hex_rgba("#6a4e3c") if morning else hex_rgba("#4c382c"))
    fill_rect(img, 19, 26, 24, 2, hex_rgba("#82624c") if morning else hex_rgba("#5e4638"))
    # Mattress frame
    fill_rect(img, 17, 33, 28, 31, hex_rgba("#241a18"))
    fill_rect(img, 18, 34, 26, 28, hex_rgba("#e5ddd0") if morning else hex_rgba("#bdb6ab"))
    # Soft pillow
    fill_rect(img, 20, 34, 22, 9, hex_rgba("#7a7066"))
    fill_rect(img, 21, 35, 20, 7, hex_rgba("#f2ece0") if morning else hex_rgba("#dad3c7"))
    fill_rect(img, 22, 39, 18, 2, hex_rgba("#d8cfc0") if morning else hex_rgba("#beb6aa"))
    # Folded dusty-indigo quilt with soft creases
    q_top = hex_rgba("#728098") if morning else hex_rgba("#49536b")
    q_mid = hex_rgba("#5e6c84") if morning else hex_rgba("#3b4358")
    q_shd = hex_rgba("#48546a") if morning else hex_rgba("#2b3244")
    fill_rect(img, 18, 43, 26, 18, q_mid)
    fill_rect(img, 18, 43, 26, 3, q_top)
    fill_rect(img, 18, 46, 26, 1, q_shd)
    fill_rect(img, 21, 51, 18, 1, q_shd)
    fill_rect(img, 25, 56, 16, 1, q_shd)
    fill_rect(img, 18, 59, 26, 2, q_shd)
    # Footboard wood strip
    fill_rect(img, 18, 61, 26, 2, hex_rgba("#5a4132") if morning else hex_rgba("#3e2d24"))

    # B. Nightstand with glowing muted phone (tile x=4, y=3 -> px 48..63, 30..47)
    blend_rect(img, 49, 46, 14, 3, (12, 10, 18, 90))
    fill_rect(img, 49, 31, 14, 16, hex_rgba("#221a18"))
    fill_rect(img, 50, 32, 12, 5, hex_rgba("#7c5d48") if morning else hex_rgba("#564134"))
    fill_rect(img, 50, 37, 12, 9, hex_rgba("#634938") if morning else hex_rgba("#423127"))
    fill_rect(img, 52, 40, 8, 4, hex_rgba("#4c372a") if morning else hex_rgba("#31241d"))
    put(img, 55, 42, hex_rgba("#c9b078"))  # brass drawer pull
    # Smartphone face-down/angled with faint cool notification glow
    fill_rect(img, 52, 33, 5, 3, hex_rgba("#232836"))
    fill_rect(img, 53, 34, 3, 1, hex_rgba("#9ed0ec") if not morning else hex_rgba("#b7d8e8"))
    # Small water glass
    fill_rect(img, 59, 33, 2, 3, hex_rgba("#a8c2d4"))

    # C. Trailing Potted Pothos on wooden plant stand below right window pane (tile x=6, y=3 -> px 80..95, 24..46)
    blend_rect(img, 82, 44, 12, 3, (12, 10, 18, 85))
    # Stand
    fill_rect(img, 83, 35, 10, 10, hex_rgba("#251b18"))
    fill_rect(img, 84, 36, 8, 3, hex_rgba("#765844") if morning else hex_rgba("#523e31"))
    fill_rect(img, 84, 39, 2, 6, hex_rgba("#543d2f") if morning else hex_rgba("#3b2b22"))
    fill_rect(img, 90, 39, 2, 6, hex_rgba("#543d2f") if morning else hex_rgba("#3b2b22"))
    # Ceramic pot
    fill_rect(img, 84, 29, 8, 7, hex_rgba("#32201c"))
    fill_rect(img, 85, 30, 6, 5, hex_rgba("#b56c4e") if morning else hex_rgba("#8a513b"))
    fill_rect(img, 84, 29, 8, 2, hex_rgba("#c97e5e") if morning else hex_rgba("#9c5e46"))
    # Lush pothos leaves (with 1 subtly yellowing leaf tip for Mutsuki!)
    g_hi = hex_rgba("#79a864") if morning else hex_rgba("#567c4c")
    g_md = hex_rgba("#578249") if morning else hex_rgba("#3d5c38")
    g_dk = hex_rgba("#385630") if morning else hex_rgba("#273c26")
    y_lf = hex_rgba("#c7b264") if morning else hex_rgba("#9b8b4e")
    for lx, ly, lc in [
        (86, 25, g_hi), (87, 25, g_hi), (88, 26, g_md), (89, 25, g_hi), (90, 26, g_md),
        (84, 26, g_md), (85, 27, g_hi), (86, 27, g_md), (87, 28, g_dk), (89, 27, g_hi),
        (91, 27, g_dk), (83, 28, g_md), (84, 28, g_dk), (91, 29, y_lf), (92, 30, y_lf),
        (82, 30, g_md), (83, 31, g_dk), (88, 28, g_md),
    ]:
        put(img, lx, ly, lc)

    # D. Writing Desk with warm lamp, open dream diary, mug & chair (tiles x=10..11, y=3 -> px 144..175, 24..54)
    blend_rect(img, 145, 47, 30, 4, (12, 10, 18, 95))
    fill_rect(img, 145, 30, 30, 18, hex_rgba("#231917"))
    # Desk surface
    fill_rect(img, 146, 31, 28, 7, hex_rgba("#8a684e") if morning else hex_rgba("#634a39"))
    fill_rect(img, 146, 31, 28, 2, hex_rgba("#9d795c") if morning else hex_rgba("#745844"))
    # Desk front & drawers
    fill_rect(img, 146, 38, 28, 9, hex_rgba("#644938") if morning else hex_rgba("#463428"))
    fill_rect(img, 148, 39, 10, 8, hex_rgba("#382820"))  # leg recess
    fill_rect(img, 162, 39, 10, 3, hex_rgba("#523b2c") if morning else hex_rgba("#3a2a20"))
    fill_rect(img, 162, 43, 10, 3, hex_rgba("#523b2c") if morning else hex_rgba("#3a2a20"))
    put(img, 166, 40, hex_rgba("#ccb57e"))
    put(img, 166, 44, hex_rgba("#ccb57e"))
    # Open Dream Diary ("梦日记") on desk
    fill_rect(img, 150, 32, 9, 5, hex_rgba("#4b4952"))
    fill_rect(img, 151, 33, 3, 3, hex_rgba("#f0eadc"))
    fill_rect(img, 155, 33, 3, 3, hex_rgba("#ece5d6"))
    put(img, 159, 35, hex_rgba("#3a3846"))  # pen
    # Ceramic mug
    fill_rect(img, 161, 33, 3, 3, hex_rgba("#c8bfb2"))
    put(img, 162, 33, hex_rgba("#5a3b2c"))
    # Warm Desk Lamp on right corner (px 166..173, 22..35)
    fill_rect(img, 169, 27, 2, 7, hex_rgba("#383134"))
    fill_rect(img, 167, 34, 6, 2, hex_rgba("#383134"))
    fill_rect(img, 166, 22, 8, 6, hex_rgba("#362822"))
    fill_rect(img, 167, 23, 6, 4, hex_rgba("#f0d48a") if not morning else hex_rgba("#dcd2be"))
    fill_rect(img, 168, 26, 4, 1, hex_rgba("#fff0be") if not morning else hex_rgba("#ede6d8"))
    # Small tucked wooden chair in front of desk (non-solid visual detail at y=48..56)
    fill_rect(img, 149, 46, 10, 9, hex_rgba("#241a18"))
    fill_rect(img, 150, 47, 8, 4, hex_rgba("#765640") if morning else hex_rgba("#543d2e"))
    fill_rect(img, 150, 52, 2, 3, hex_rgba("#4c3528"))
    fill_rect(img, 156, 52, 2, 3, hex_rgba("#4c3528"))
    # Small mesh wastebasket beside desk (px 136..142, y=38..46)
    fill_rect(img, 136, 38, 7, 8, hex_rgba("#26242c"))
    fill_rect(img, 137, 39, 5, 6, hex_rgba("#5a5762") if morning else hex_rgba("#403e48"))
    put(img, 139, 39, hex_rgba("#dcd6ca"))  # crumpled paper note inside

    # Wall coat hooks + hanging muted scarf between calendar and desk (px 132..144, y=10..24)
    fill_rect(img, 133, 11, 10, 2, hex_rgba("#382a24"))
    fill_rect(img, 135, 13, 3, 10, hex_rgba("#7d484c") if morning else hex_rgba("#5e363c"))
    fill_rect(img, 138, 14, 2, 8, hex_rgba("#64383c") if morning else hex_rgba("#4a292e"))

    # E. Bookshelf with colorful muted spines & storage box (tiles x=12..13, y=3 -> px 178..206, 14..47)
    blend_rect(img, 178, 46, 28, 4, (12, 10, 18, 95))
    fill_rect(img, 178, 15, 28, 32, hex_rgba("#221918"))
    fill_rect(img, 179, 16, 26, 30, hex_rgba("#614737") if morning else hex_rgba("#443228"))
    # Three book shelves
    book_cols = [
        hex_rgba("#8e4c4f"), hex_rgba("#53687e"), hex_rgba("#b89c68"),
        hex_rgba("#5e765c"), hex_rgba("#7d647a"), hex_rgba("#c8bfb0"),
    ]
    for sy in (18, 27, 36):
        fill_rect(img, 181, sy, 22, 7, hex_rgba("#2c201d"))
        bx = 182
        idx = sy
        while bx < 201:
            bw = 2 if (idx % 3 != 0) else 3
            bh = 5 if (idx % 2 == 0) else 6
            bc = book_cols[idx % len(book_cols)]
            fill_rect(img, bx, sy + (7 - bh), bw, bh, bc)
            bx += bw + 1
            idx += 1
    # Small cardboard moving box on top of bookshelf
    fill_rect(img, 183, 8, 15, 7, hex_rgba("#382b20"))
    fill_rect(img, 184, 9, 13, 5, hex_rgba("#9c7e5c") if morning else hex_rgba("#745d44"))
    fill_rect(img, 184, 11, 13, 1, hex_rgba("#634d36"))

    # F. Compact 1K Mini-Fridge & Electric Kettle along East wall (tile x=13, y=5..6 -> px 190..207, 64..95)
    blend_rect(img, 189, 93, 18, 4, (12, 10, 18, 95))
    fill_rect(img, 190, 66, 17, 29, hex_rgba("#23242e"))
    fill_rect(img, 191, 67, 15, 27, hex_rgba("#c8c6c2") if morning else hex_rgba("#8b8d98"))
    fill_rect(img, 191, 78, 15, 1, hex_rgba("#4d505c"))
    fill_rect(img, 192, 70, 2, 5, hex_rgba("#5c606e"))
    fill_rect(img, 192, 81, 2, 6, hex_rgba("#5c606e"))
    put(img, 198, 72, hex_rgba("#9a4a4e"))  # tiny fridge magnet
    put(img, 201, 74, hex_rgba("#5c7e98"))
    # Electric kettle on top of fridge
    fill_rect(img, 195, 60, 7, 6, hex_rgba("#2a2a32"))
    fill_rect(img, 196, 61, 5, 4, hex_rgba("#dedad2") if morning else hex_rgba("#9fa1aa"))

    # G. Genkan (玄关) entryway mat, apartment door hint & umbrella stand (bottom-left x=16..52, y=122..143)
    fill_rect(img, 16, 122, 34, 22, hex_rgba("#312c32") if morning else hex_rgba("#242028"))
    fill_rect(img, 17, 123, 32, 20, hex_rgba("#48424a") if morning else hex_rgba("#332f3a"))
    # Pair of neat dark leather loafers facing door
    fill_rect(img, 23, 130, 4, 6, hex_rgba("#1e181e"))
    fill_rect(img, 29, 130, 4, 6, hex_rgba("#1e181e"))
    # Umbrella stand
    fill_rect(img, 42, 125, 6, 10, hex_rgba("#2b2320"))
    fill_rect(img, 43, 126, 4, 8, hex_rgba("#5a4438"))
    fill_rect(img, 44, 122, 2, 5, hex_rgba("#5a6c82"))  # tucked umbrella handle

    # --- FOREGROUND ATMOSPHERIC LIGHTING OVERLAY (fg) ---
    # 1. Diagonal window light shaft onto floor
    for dy in range(0, 72):
        alpha = int((44 if morning else 24) * (1.0 - dy / 76.0))
        col = (255, 240, 200, alpha) if morning else (150, 185, 235, alpha)
        x_start = 66 + int(dy * 0.28)
        x_end = 94 + int(dy * 0.42)
        for xx in range(x_start, min(W - 16, x_end)):
            blend_px(fg, xx, 28 + dy, col)

    # 2. Warm amber desk lamp halo (night)
    if not morning:
        cx, cy = 170, 29
        for yy in range(cy - 26, cy + 34):
            for xx in range(cx - 28, cx + 28):
                dist = ((xx - cx) ** 2 + (yy - cy) ** 2) ** 0.5
                if dist < 28:
                    a = int(52 * ((1.0 - dist / 28.0) ** 1.6))
                    blend_px(fg, xx, yy, (255, 208, 128, a))

        # Subtle cool phone screen glow on nightstand
        for yy in range(29, 41):
            for xx in range(48, 61):
                dist = ((xx - 54) ** 2 + (yy - 34) ** 2) ** 0.5
                if dist < 7:
                    blend_px(fg, xx, yy, (140, 210, 250, int(34 * (1.0 - dist / 7.0))))

    # 3. Soft corner room vignette (classic Ib / Witch's House depth)
    for yy in range(H):
        for xx in range(W):
            nx = (xx / W - 0.5) * 2.0
            ny = (yy / H - 0.5) * 2.0
            r = (nx * nx + ny * ny) ** 0.5
            if r > 0.72:
                va = int(min(90 if not morning else 42, (r - 0.72) * (120 if not morning else 58)))
                blend_px(fg, xx, yy, (10, 8, 18, va))

    suffix = "_morning" if morning else ""
    bg_path = os.path.join(ROOM_DIR, f"apartment{suffix}.png")
    fg_path = os.path.join(ROOM_DIR, f"apartment{suffix}_fg.png")
    img.save(bg_path)
    fg.save(fg_path)
    return bg_path, fg_path


def build_childhood_bedroom_room():
    """
    12x10 tiles (192x160 px) nostalgic Japanese tatami washitsu (梦中的和室 · 童年):
      - Back 2-tile wall (y=0..31): warm clay plaster, dark cedar pillars,
        wooden fusuma door at x=80..95 (tile x=6, y=2), warm dusk shoji window at x=128..165.
      - Woven 6-tatami floor with dark cloth heri borders.
      - Left: folded childhood futon (tiles x=2..3, y=4..5) -> dream_bed.
      - Right: low wooden chabudai desk with open sketchbook & pencil (tiles x=9..10, y=4) -> child_desk.
      - Bottom-left: children's picture-book shelf & toy box.
    """
    W, H = 12 * 16, 10 * 16
    img = Image.new("RGBA", (W, H), hex_rgba("#181312"))
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    # Outer cedar framing
    fill_rect(img, 0, 0, W, H, hex_rgba("#191312"))
    fill_rect(img, 14, 0, W - 28, H - 14, hex_rgba("#463529"))

    # Back juraku clay plaster wall (x=16..175, y=0..31)
    for yy in range(0, 32):
        for xx in range(16, W - 16):
            if yy in (0, 31):
                col = hex_rgba("#2b2019")
            elif yy in (1, 2, 28, 29, 30):
                col = hex_rgba("#523d2e")
            elif yy == 3:
                col = hex_rgba("#382920")
            else:
                n = ((xx * 13 + yy * 7) % 11)
                col = hex_rgba("#7a6856") if n < 4 else (hex_rgba("#736150") if n < 8 else hex_rgba("#82705d"))
            put(img, xx, yy, col)

    # Vertical dark cedar hashira pillars
    for px in (16, 62, 112, W - 20):
        fill_rect(img, px, 0, 4, 32, hex_rgba("#463326"))
        fill_rect(img, px, 0, 1, 32, hex_rgba("#2c1f17"))
        fill_rect(img, px + 3, 0, 1, 32, hex_rgba("#5c4434"))

    # Sliding Fusuma door to childhood_nexus at tile x=6 (px 78..97, y=4..31)
    fill_rect(img, 78, 4, 20, 28, hex_rgba("#36261d"))
    fill_rect(img, 80, 6, 16, 25, hex_rgba("#cfc2aa"))
    # Subtle soft sunset-wash band along lower fusuma paper
    fill_rect(img, 80, 22, 16, 9, hex_rgba("#b7a68d"))
    fill_rect(img, 80, 20, 16, 2, hex_rgba("#c3b39a"))
    # Round wooden recessed hikite handle
    fill_rect(img, 92, 17, 2, 3, hex_rgba("#4e3a2c"))

    # Right Shoji lattice window glowing with golden summer dusk (px 124..166, y=5..27)
    fill_rect(img, 124, 5, 42, 23, hex_rgba("#3b2a1f"))
    fill_rect(img, 126, 7, 38, 19, hex_rgba("#f0d8a8"))
    fill_rect(img, 126, 18, 38, 8, hex_rgba("#e5c284"))
    for gx in range(132, 164, 6):
        fill_rect(img, gx, 7, 1, 19, hex_rgba("#6b4f39"))
    for gy in (12, 17, 22):
        fill_rect(img, 126, gy, 38, 1, hex_rgba("#6b4f39"))

    # Left Tokonoma small hanging scroll & flower bud (px 28..50, y=5..26)
    fill_rect(img, 31, 6, 15, 20, hex_rgba("#4a3a30"))
    fill_rect(img, 33, 8, 11, 15, hex_rgba("#d8ccb4"))
    # Minimal ink brush mountain/moon motif on scroll
    put(img, 40, 11, hex_rgba("#c29b5e"))
    fill_rect(img, 35, 18, 7, 2, hex_rgba("#7d746a"))
    fill_rect(img, 37, 17, 4, 1, hex_rgba("#8e857a"))

    # Woven Tatami floor (x=16..175, y=32..143)
    tatami_a = hex_rgba("#9b8f68")
    tatami_b = hex_rgba("#928661")
    tatami_c = hex_rgba("#897d59")
    heri_col = hex_rgba("#3f493d")
    heri_hi = hex_rgba("#525e4e")
    for yy in range(32, H - 16):
        for xx in range(16, W - 16):
            # Divide into clean tatami mats
            is_h_seam = yy in (32, 69, 106, H - 17)
            is_v_seam = (
                xx in (16, W - 17)
                or (yy < 69 and xx in (69, 122))
                or (69 <= yy < 106 and xx in (95,))
                or (yy >= 106 and xx in (69, 122))
            )
            if is_h_seam or is_v_seam:
                col = heri_col
            elif (yy in (33, 70, 107)) or (xx in (17, 70, 123) and yy < 69):
                col = heri_hi
            else:
                # Subtle tatami reed weave direction alternates by mat
                horiz = (69 <= yy < 106)
                if horiz:
                    col = tatami_a if (yy % 2 == 0) else (tatami_b if (xx % 4 != 0) else tatami_c)
                else:
                    col = tatami_a if (xx % 2 == 0) else (tatami_b if (yy % 4 != 0) else tatami_c)
            put(img, xx, yy, col)

    # Top wall shadow on tatami
    blend_rect(img, 16, 32, W - 32, 4, (22, 16, 12, 85))
    blend_rect(img, 16, 36, W - 32, 2, (22, 16, 12, 40))

    # --- FURNITURE ---
    # 1. Childhood Futon on tatami (tiles x=2..3, y=4..5 -> px 18..47, 46..79)
    blend_rect(img, 19, 77, 29, 4, (24, 18, 14, 75))
    fill_rect(img, 18, 46, 29, 32, hex_rgba("#382c26"))
    # Cream mattress pad
    fill_rect(img, 19, 47, 27, 30, hex_rgba("#e8dfce"))
    # Plump childhood pillow
    fill_rect(img, 22, 48, 21, 8, hex_rgba("#8e7e70"))
    fill_rect(img, 23, 49, 19, 6, hex_rgba("#f5efe2"))
    fill_rect(img, 24, 53, 17, 2, hex_rgba("#dfd4c2"))
    # Warm muted terracotta-rose patchwork quilt
    fill_rect(img, 19, 56, 27, 20, hex_rgba("#a4655c"))
    fill_rect(img, 19, 56, 27, 3, hex_rgba("#be7c72"))
    fill_rect(img, 19, 59, 27, 1, hex_rgba("#7f4942"))
    # Subtle quilt stitching diamonds/stripes
    for qy in range(61, 75, 4):
        for qx in range(21, 44, 5):
            put(img, qx, qy, hex_rgba("#c99084"))
            put(img, qx + 2, qy + 2, hex_rgba("#874f48"))

    # 2. Low wooden Chabudai / study desk (tiles x=9..10, y=4 -> px 128..159, 46..63)
    # Floor zabuton cushion in front of desk (px 136..151, 65..74)
    fill_rect(img, 136, 65, 16, 10, hex_rgba("#3b2824"))
    fill_rect(img, 137, 66, 14, 8, hex_rgba("#8d524c"))
    fill_rect(img, 139, 68, 10, 4, hex_rgba("#a4655d"))
    put(img, 143, 70, hex_rgba("#5d332f"))  # center tuft

    blend_rect(img, 129, 62, 30, 3, (22, 16, 12, 85))
    fill_rect(img, 128, 46, 32, 17, hex_rgba("#2b1e17"))
    fill_rect(img, 129, 47, 30, 11, hex_rgba("#8a6144"))
    fill_rect(img, 129, 47, 30, 2, hex_rgba("#a47756"))
    fill_rect(img, 129, 58, 30, 4, hex_rgba("#63442e"))
    fill_rect(img, 131, 60, 3, 3, hex_rgba("#462f20"))
    fill_rect(img, 154, 60, 3, 3, hex_rgba("#462f20"))
    # Open Sketchbook with tiny crayon sun/house doodle + short pencil
    fill_rect(img, 133, 49, 13, 8, hex_rgba("#52453b"))
    fill_rect(img, 134, 50, 5, 6, hex_rgba("#f5efe2"))
    fill_rect(img, 140, 50, 5, 6, hex_rgba("#f2eadb"))
    put(img, 136, 52, hex_rgba("#e2a846"))  # tiny drawn sun
    put(img, 142, 53, hex_rgba("#b8524e"))  # tiny drawn roof
    put(img, 142, 54, hex_rgba("#527a96"))
    fill_rect(img, 148, 53, 5, 1, hex_rgba("#d8a84a"))  # short yellow pencil
    put(img, 153, 53, hex_rgba("#383438"))
    # Little wooden pencil cup
    fill_rect(img, 152, 48, 4, 4, hex_rgba("#694a38"))
    put(img, 153, 47, hex_rgba("#c85a54"))
    put(img, 155, 47, hex_rgba("#5b80a2"))

    # 3. Low children's bookshelf & toy crate (bottom-left px 18..44, y=104..138)
    blend_rect(img, 19, 137, 25, 3, (22, 16, 12, 85))
    fill_rect(img, 18, 108, 25, 30, hex_rgba("#2c1f18"))
    fill_rect(img, 19, 109, 23, 28, hex_rgba("#76533b"))
    for sy in (112, 123):
        fill_rect(img, 21, sy, 19, 8, hex_rgba("#3d2a1f"))
        for i, bx in enumerate(range(22, 38, 3)):
            cols = [hex_rgba("#c96b59"), hex_rgba("#e2b45e"), hex_rgba("#6c8f6b"), hex_rgba("#6682a4")]
            fill_rect(img, bx, sy + 1, 2, 7, cols[(i + sy) % len(cols)])

    # 4. Small vintage wall clock beside pillar (px 102..109, y=8..16)
    fill_rect(img, 102, 8, 8, 9, hex_rgba("#38261c"))
    fill_rect(img, 103, 9, 6, 7, hex_rgba("#ece4d4"))
    put(img, 106, 12, hex_rgba("#2b2320"))
    put(img, 106, 10, hex_rgba("#2b2320"))
    put(img, 107, 12, hex_rgba("#2b2320"))

    # 5. Small ceramic vase with wildflower under tokonoma scroll (px 48..56, y=22..32)
    fill_rect(img, 49, 26, 5, 5, hex_rgba("#3c302b"))
    fill_rect(img, 50, 27, 3, 3, hex_rgba("#7c8a8c"))
    put(img, 51, 24, hex_rgba("#5e8050"))
    put(img, 51, 23, hex_rgba("#f0e4c4"))
    put(img, 52, 24, hex_rgba("#e2b85c"))

    # 6. Woven childhood toy basket & stray red rubber ball (bottom-right px 144..170, y=114..136)
    blend_rect(img, 145, 134, 24, 3, (22, 16, 12, 75))
    fill_rect(img, 145, 118, 24, 17, hex_rgba("#3b281c"))
    fill_rect(img, 146, 119, 22, 15, hex_rgba("#9c7852"))
    for by in range(120, 133, 3):
        fill_rect(img, 146, by, 22, 1, hex_rgba("#7d5c3b"))
    # Little stuffed bear/box peeking out
    fill_rect(img, 150, 115, 7, 5, hex_rgba("#c8a882"))
    fill_rect(img, 158, 116, 6, 4, hex_rgba("#6c8ca4"))
    # Stray muted red ball on tatami nearby
    fill_rect(img, 136, 127, 5, 5, hex_rgba("#4c2324"))
    fill_rect(img, 137, 128, 3, 3, hex_rgba("#b5504c"))
    put(img, 137, 128, hex_rgba("#dc8278"))

    # --- FOREGROUND GOLDEN DUSK SUNBEAM OVERLAY (fg) ---
    for dy in range(0, 88):
        alpha = int(42 * (1.0 - dy / 92.0))
        x_start = 124 - int(dy * 0.45)
        x_end = 166 - int(dy * 0.25)
        for xx in range(max(16, x_start), min(W - 16, x_end)):
            blend_px(fg, xx, 26 + dy, (255, 214, 138, alpha))

    # Soft nostalgic corner vignette
    for yy in range(H):
        for xx in range(W):
            nx = (xx / W - 0.5) * 2.0
            ny = (yy / H - 0.5) * 2.0
            r = (nx * nx + ny * ny) ** 0.5
            if r > 0.76:
                va = int(min(68, (r - 0.76) * 95))
                blend_px(fg, xx, yy, (18, 12, 10, va))

    bg_path = os.path.join(ROOM_DIR, "childhood_bedroom.png")
    fg_path = os.path.join(ROOM_DIR, "childhood_bedroom_fg.png")
    img.save(bg_path)
    fg.save(fg_path)
    return bg_path, fg_path


def main():
    for v in ("adult", "teen", "child"):
        p = build_mutsuki_sheet(v)
        print("Built sprite:", p)
    print("Built apartment:", build_apartment_room(morning=False))
    print("Built apartment_morning:", build_apartment_room(morning=True))
    print("Built childhood_bedroom:", build_childhood_bedroom_room())


if __name__ == "__main__":
    main()
