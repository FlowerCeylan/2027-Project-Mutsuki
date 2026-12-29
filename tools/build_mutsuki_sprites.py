#!/usr/bin/env python3
"""
Handcrafted Yume Nikki / RPG Maker 2003 pixel art character spritesheet builder
for Mutsuki (《睦月》) across her three life stages:
  - assets/sprites/mutsuki_child.png (72x160, 3x5 frames of 24x32)
  - assets/sprites/mutsuki_teen.png  (72x160, 3x5 frames of 24x32)
  - assets/sprites/mutsuki_adult.png (72x160, 3x5 frames of 24x32)

Design principles distilled from Yume Nikki (Madotsuki), Ib, The Witch's House (Viola),
and Mad Father (Aya), anchored in Yume Nikki's quiet, clean RPG Maker 2003 craftsmanship:
  - Crisp 1px warm-dark outline (#231819), zero outer glow/halo artifacts
  - Warm chestnut-espresso hair (#3e2927 / #5e413b / #855f55) with soft parted bangs
    and cheek-framing side locks (balanced RPG Maker 2003 head-to-body ratio)
  - Mouthless, serene RPG Maker chibi face (delicate 2x2 calm eyes with subtle warm iris
    depth, no distracting mouth line or uncanny blush circles)
  - High figure-ground readability against dark interiors:
      * Child: symmetric twin braids + gold hairclip + cozy cream cardigan + rose collar
               + chestnut pleated skirt + white socks + red-brown shoes
      * Teen:  sleek shoulder bob + navy winter sailor uniform + crisp white collar & cuffs
               + crimson neckerchief ribbon + pleated navy skirt + white socks + brown loafers
      * Adult: medium-long soft hair + muted cranberry-rose knit sweater + crisp cream collar
               & clean center window-diamond knit motif (homage to Madotsuki) + charcoal skirt
"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITE_DIR = os.path.join(ROOT, "assets", "sprites")
os.makedirs(SPRITE_DIR, exist_ok=True)


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def draw_frame(sheet, col, row, rows, pal):
    assert len(rows) == 32, f"Expected 32 rows, got {len(rows)}"
    ox = col * 24
    oy = row * 32
    for ry, line in enumerate(rows):
        assert len(line) == 24, f"Row {ry} length {len(line)} != 24: {line!r}"
        for rx, ch in enumerate(line):
            if ch != "." and ch != " ":
                c = pal.get(ch)
                if c is None:
                    raise KeyError(f"Unknown palette key {ch!r} at ({rx},{ry})")
                sheet.putpixel((ox + rx, oy + ry), c)


def mirror_rows(rows):
    return [line[::-1] for line in rows]


BASE_PAL = {
    "O": hex_rgba("#231819"),
    "H": hex_rgba("#5e413b"),
    "h": hex_rgba("#3e2927"),
    "L": hex_rgba("#876056"),
    "S": hex_rgba("#fadcc2"),
    "s": hex_rgba("#e2b596"),
    "E": hex_rgba("#29171a"),
    "e": hex_rgba("#643e3a"),
    "P": hex_rgba("#efe5d6"),
    "p": hex_rgba("#cbbca8"),
    "q": hex_rgba("#524542"),
}

PAL_ADULT = dict(
    BASE_PAL,
    A=hex_rgba("#5e413b"),
    C=hex_rgba("#f5ece0"),  # crisp cream shirt collar & cuff trim
    c=hex_rgba("#d4c5b4"),
    R=hex_rgba("#f2dfc7"),  # clean cream window/diamond knit motif
    T=hex_rgba("#b55566"),  # warm muted cranberry-rose knit sweater
    t=hex_rgba("#8a3a4a"),
    u=hex_rgba("#d17484"),
    K=hex_rgba("#4b424c"),  # charcoal-plum pleated skirt
    k=hex_rgba("#322b35"),
    W=hex_rgba("#efe5d5"),  # warm cream socks
    w=hex_rgba("#cfc1ae"),
    F=hex_rgba("#462f2b"),  # dark brown indoor shoes
    f=hex_rgba("#6e4c44"),
)

PAL_TEEN = dict(
    BASE_PAL,
    A=hex_rgba("#5e413b"),
    C=hex_rgba("#f6f2eb"),  # crisp white sailor collar & cuffs
    c=hex_rgba("#cfd4e2"),
    R=hex_rgba("#c63e4e"),  # muted crimson neckerchief ribbon
    T=hex_rgba("#354970"),  # winter navy sailor jacket
    t=hex_rgba("#243354"),
    u=hex_rgba("#4e6796"),
    K=hex_rgba("#2f4066"),  # pleated navy skirt
    k=hex_rgba("#1f2c4a"),
    W=hex_rgba("#f4f0e8"),  # white socks
    w=hex_rgba("#d2cdc6"),
    F=hex_rgba("#4d302a"),  # brown loafers
    f=hex_rgba("#764e43"),
)

PAL_CHILD = dict(
    BASE_PAL,
    A=hex_rgba("#f2cc68"),  # tiny warm gold hairclip
    C=hex_rgba("#e098a0"),  # soft rose collar & braid ties
    c=hex_rgba("#bc727c"),
    R=hex_rgba("#d6c2a2"),  # cozy cardigan knit placket
    T=hex_rgba("#ecddb9"),  # warm cream/oatmeal cardigan
    t=hex_rgba("#ccb893"),
    u=hex_rgba("#f8eed6"),
    K=hex_rgba("#8e5849"),  # warm chestnut pleated skirt
    k=hex_rgba("#693d33"),
    W=hex_rgba("#f5f0e8"),  # white socks
    w=hex_rgba("#d4cdc4"),
    F=hex_rgba("#7a373a"),  # little red-brown shoes
    f=hex_rgba("#a35154"),
)


# ============================================================================
# ADULT MUTSUKI (Medium-long soft hair + cranberry-rose knit sweater)
# ============================================================================

ADULT_DOWN_IDLE = [
    "........................",  # 0
    "........OOOOOOOO........",  # 1
    "......OOHHHHHHHHOO......",  # 2
    ".....OHHLLHHHHLLHHO.....",  # 3
    "....OHHLHHHHHHHHHLHO....",  # 4
    "....OHHHHHHHHHHHHHHO....",  # 5
    "....OHhHhhHHhHHhhHhO....",  # 6  layered soft bangs
    "...OHhHhSShHSHhSShHhO...",  # 7  delicate hairline
    "...OHhHSSsSSSSSsSSHhO...",  # 8  soft under-bang shade
    "...OHhHSEESSSSEESSHhO...",  # 9  calm serene eyes (symmetric 2x2)
    "...OHhHSeESSSSeESSHhO...",  # 10 warm iris sheen
    "...OHhHSSSSSSSSSSSHhO...",  # 11 clean mouthless RPG Maker cheeks
    "...OHhHhssSSSSssHhHhO...",  # 12 delicate tapered chin + long hair
    "...OHhHhOOCOOCCOOhHhO...",  # 13 crisp cream shirt collar
    "...OHhOOTuCttCuTOOhHO...",  # 14 soft sloping shoulders
    "...OHhOTTTttttTTTOhHO...",  # 15 long hair framing sweater
    "....OOTtTTtRRtTTtTOO....",  # 16 clean center window-diamond knit motif
    "....OTtTTTRttRTTTtTO....",  # 17 (homage to Yume Nikki's knit sweater)
    "....OTtTTTtRRtTTTtTO....",  # 18
    "....OCOTTTttttTTTOCO....",  # 19 cream cuff trim
    "....OSOTttttttttTOSO....",  # 20 neat hands tucked at sides
    ".....OOKkKkKKkKkKOO.....",  # 21 charcoal pleated skirt
    ".....OKkKKkKKkKKkKO.....",  # 22
    ".....OKkKKkKKkKKkKO.....",  # 23
    ".....OkkKKkKKkKKkkO.....",  # 24
    "......OOOWwOOWwOOO......",  # 25 socks
    "........OWwOOWwO........",  # 26
    "........OWwOOWwO........",  # 27
    "........OFFOOFFO........",  # 28 shoes
    ".......OFfFOOFfFO.......",  # 29
    ".......OOOOOOOOOO.......",  # 30
    "........................",  # 31
]

ADULT_DOWN_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "...OHhHhOOCOOCCOOhHhO...",
    "...OHhOOTuCttCuTOOhHO...",
    "...OHhOTTTttttTTTOhHO...",
    "....OOTtTTtRRtTTtTOO....",
    "...OOCOTTTRttRTTTtTO....",
    "...OSOTTTTtRRtTTTOCO....",
    "....OOOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

ADULT_DOWN_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "...OHhHhOOCOOCCOOhHhO...",
    "...OHhOOTuCttCuTOOhHO...",
    "...OHhOTTTttttTTTOhHO...",
    "....OOTtTTtRRtTTtTOO....",
    "....OTtTTTRttRTTTOCOO...",
    "....OCOTTTtRRtTTTTOSO...",
    "....OSOTttttttttTOOO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

ADULT_UP_IDLE = [
    "........................",  # 0
    "........OOOOOOOO........",  # 1
    "......OOHHHHHHHHOO......",  # 2
    ".....OHHLLLLLLLLHHO.....",  # 3  soft crown sheen arc
    "....OHHLLHHHHHHLLHHO....",  # 4
    "....OHHHHHHHHHHHHHHO....",  # 5
    "....OHHHHhHHHHhHHHHO....",  # 6
    "...OHHHHhHHHHHHhHHHHO...",  # 7
    "...OHHHHHHHHHHHHHHHHO...",  # 8
    "...OHHHHhHHHHHHhHHHHO...",  # 9
    "...OHHHHHHHHHHHHHHHHO...",  # 10
    "...OHHHhHHHHHHHHhHHHO...",  # 11
    "...OHhHhHHHHHHHHhHhHO...",  # 12
    "...OHhHhhHHHHHHhhHhHO...",  # 13
    "...OHhHhhHhHHhHhhHhHO...",  # 14 soft feathered long hair back
    "...OOhHhhOOHHOOhhHhOO...",  # 15
    "....OOTtTTOOOOTTtTOO....",  # 16
    "....OTtTTTTTTTTTTtTO....",  # 17
    "....OTtTTTttttTTTtTO....",  # 18
    "....OCOTTTttttTTTOCO....",  # 19
    "....OSOTttttttttTOSO....",  # 20
    ".....OOKkKkKKkKkKOO.....",  # 21
    ".....OKkKKkKKkKKkKO.....",  # 22
    ".....OKkKKkKKkKKkKO.....",  # 23
    ".....OkkKKkKKkKKkkO.....",  # 24
    "......OOOWwOOWwOOO......",  # 25
    "........OWwOOWwO........",  # 26
    "........OWwOOWwO........",  # 27
    "........OFFOOFFO........",  # 28
    ".......OFfFOOFfFO.......",  # 29
    ".......OOOOOOOOOO.......",  # 30
    "........................",  # 31
]

ADULT_UP_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHhHHHHHHHHhHHHO...",
    "...OHhHhHHHHHHHHhHhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "...OHhHhhHhHHhHhhHhHO...",
    "...OOhHhhOOHHOOhhHhOO...",
    "....OOTtTTOOOOTTtTOO....",
    "...OOCOTTTTTTTTTTtTO....",
    "...OSOTTTTttttTTTOCO....",
    "....OOOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

ADULT_UP_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHhHHHHHHHHhHHHO...",
    "...OHhHhHHHHHHHHhHhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "...OHhHhhHhHHhHhhHhHO...",
    "...OOhHhhOOHHOOhhHhOO...",
    "....OOTtTTOOOOTTtTOO....",
    "....OTtTTTTTTTTTTOCOO...",
    "....OCOTTTttttTTTTOSO...",
    "....OSOTttttttttTOOO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

# Refined side profile facing LEFT: inset eye (not touching edge!), fuller natural torso & skirt
ADULT_LEFT_IDLE = [
    "........................",  # 0
    "........OOOOOOO.........",  # 1
    "......OOHHHHHHHOO.......",  # 2
    ".....OHHLLHHHHHHHO......",  # 3
    ".....OHLHHHHHHHHHHO.....",  # 4
    "....OHHHHHHHHHHHHHHO....",  # 5
    "....OHhHhhHHHHHHHHHO....",  # 6
    "....OHhSShHHHHHHHHHO....",  # 7
    "....OHsSSsHhhhhHHHHO....",  # 8
    "....OSSEESSSHhHHHHHO....",  # 9  eye cleanly inset 2px from front edge
    "....OSSeESSSHhHHHHHO....",  # 10
    ".....OSSSSsSHhHHHHHO....",  # 11 gentle rounded cheek
    "......OsssSHhHHHHHO.....",  # 12
    ".......OOCCOHhHHHHHO....",  # 13 cream collar
    "......OOTuTTOHhHHHHHO...",  # 14 fuller cozy sweater body (6px inside)
    ".....OTTTTtTOHhHHHHHO...",  # 15
    ".....OTRttTtOHhHHHHO....",  # 16 subtle knit motif + arm line
    ".....OTTTtTtOOhHHhO.....",  # 17
    ".....OTTTtTtTOOOOO......",  # 18
    ".....OTtTCtTtO..........",  # 19 cream cuff on side arm
    ".....OTtTSOtTO..........",  # 20 neat hand
    ".....OOKkKKkKOO.........",  # 21 fuller pleated skirt
    ".....OKkKKkKKkO.........",  # 22
    ".....OKkKKkKKkO.........",  # 23
    ".....OkkKKkKKkO.........",  # 24
    "......OOOWwOOO..........",  # 25 socks
    "........OWwO............",  # 26
    "........OWwO............",  # 27
    ".......OFFFO............",  # 28 shoe
    "......OFfFFO............",  # 29
    "......OOOOOO............",  # 30
    "........................",  # 31
]

ADULT_LEFT_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLHHHHHHHHHHO.....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHHHHHHHHO....",
    "....OHhSShHHHHHHHHHO....",
    "....OHsSSsHhhhhHHHHO....",
    "....OSSEESSSHhHHHHHO....",
    "....OSSeESSSHhHHHHHO....",
    ".....OSSSSsSHhHHHHHO....",
    "......OsssSHhHHHHHO.....",
    ".......OOCCOHhHHHHHO....",
    "......OOTuTTOHhHHHHHO...",
    ".....OTTTTtTOHhHHHHHO...",
    ".....OTRttTtOHhHHHHO....",
    "....OCtTTtTtOOhHHhO.....",  # forward arm swing
    "....OSTTTtTtTOOOOO......",
    ".....OOTtTtTO...........",
    ".....OKkKKkKKO..........",
    "....OKkKKkKKkKO.........",
    "....OkkKKkKKkkO.........",
    ".....OOOWwOOWOO.........",
    "......OWwO.OwWO.........",
    ".....OFFO...OwWO........",
    "....OFfFO...OFFO........",
    "....OOOOO...OOOO........",
    "........................",
    "........................",
    "........................",
]

ADULT_LEFT_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLHHHHHHHHHHO.....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHHHHHHHHO....",
    "....OHhSShHHHHHHHHHO....",
    "....OHsSSsHhhhhHHHHO....",
    "....OSSEESSSHhHHHHHO....",
    "....OSSeESSSHhHHHHHO....",
    ".....OSSSSsSHhHHHHHO....",
    "......OsssSHhHHHHHO.....",
    ".......OOCCOHhHHHHHO....",
    "......OOTuTTOHhHHHHHO...",
    ".....OTTTTtTOHhHHHHHO...",
    ".....OTRttTtOHhHHHHO....",
    ".....OTTTtTCOOhHHhO.....",  # back arm swing
    ".....OTTTtTSOOTOOO......",
    ".....OTtTtTOOO..........",
    ".....OKkKKkKKO..........",
    ".....OKkKKkKKkO.........",
    ".....OkkKKkKKkO.........",
    "......OOWwOOWOO.........",
    ".......OWwO.OwWO........",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

ADULT_SIT = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "...OHhHhOOCOOCCOOhHhO...",
    "...OHhOOTuCttCuTOOhHO...",
    "...OHhOTTTtRRtTTTOhHO...",
    "....OOTtTRtTTtRTtTOO....",
    "....OCOTTTttttTTTOCO....",
    "....OTtTOSSOOSSOTtTO....",
    "....OOKkKkkKKkkKkKOO....",
    "...OKkKKkKKKKKKkKKkKO...",
    "...OkkKKkKKKKKKkKKkkO...",
    "....OOOWwOOOOOOWwOOO....",
    "......OFFO....OFFO......",
    ".....OFfFO....OFfFO.....",
    ".....OOOOO....OOOOO.....",
    "........................",
    "........................",
    "........................",
]

ADULT_CLOSED_EYES = [
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHSEESSSSEESSHhO...",  # Yume Nikki calm closed-eye line
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "...OHhHhOOCOOCCOOhHhO...",
    "...OHhOOTuCttCuTOOhHO...",
    "...OHhOTTTttttTTTOhHO...",
    "....OOTtTTtRRtTTtTOO....",
    "....OTtTTTRttRTTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "....OCOTTTttttTTTOCO....",
    "....OSOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    "........OWwOOWwO........",
    "........OWwOOWwO........",
    "........OFFOOFFO........",
    ".......OFfFOOFfFO.......",
    ".......OOOOOOOOOO.......",
    "........................",
]

ADULT_PILLOW = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "....qqqqqqqqqqqqqqqq....",
    "...qPPPPPPPPPPPPPPPPq...",
    "..qPPPPPPOOOOOOPPPPPPq..",
    "..qPPPPPOHHHHHHOPPPPPq..",
    "..qPPPPOHLLHHLLHOPPPPq..",
    "..qPPPPOHHHHHHHHOPPPPq..",
    "..qppPPOHHHHHHHHOPPppq..",
    "...qppPOHHHHHHHHOPppq...",
    "....qqqOHhHHHHhHOqqq....",
    ".....OOTtHHHHHHtTOO.....",
    "....OTtTTtHHHHtTTtTO....",
    "....OTtTTtTTTTtTTtTO....",
    "....OTtTTTttttTTTtTO....",
    ".....OOTttttttttTOO.....",
    "......OOKkKKKKkKOO......",
    "......OKkKKKKKKkKO......",
    ".......OkkKKKKkkO.......",
    "........OOOOOOOO........",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
]


# ============================================================================
# TEEN MUTSUKI (Shoulder-length bob + winter navy sailor uniform & crimson ribbon)
# ============================================================================

TEEN_DOWN_IDLE = [
    "........................",  # 0
    "........OOOOOOOO........",  # 1
    "......OOHHHHHHHHOO......",  # 2
    ".....OHHLLHHHHLLHHO.....",  # 3
    "....OHHLHHHHHHHHHLHO....",  # 4
    "....OHHHHHHHHHHHHHHO....",  # 5
    "....OHhHhhHHhHHhhHhO....",  # 6
    "...OHhHhSShHSHhSShHhO...",  # 7
    "...OHhHSSsSSSSSsSSHhO...",  # 8
    "...OHhHSEESSSSEESSHhO...",  # 9
    "...OHhHSeESSSSeESSHhO...",  # 10
    "...OHhHSSSSSSSSSSSHhO...",  # 11 clean mouthless cheeks
    "...OHhHhssSSSSssHhHhO...",  # 12
    "....OHhOOCcTTcCOOhHO....",  # 13 crisp white sailor collar V
    "....OOOTCCcRRcCCTOOO....",  # 14 crimson neckerchief knot
    "....OTtTTcRRRRcTTtTO....",  # 15 crimson ribbon bow
    "....OTtTTTtRRtTTTtTO....",  # 16 ribbon tails
    "....OTtTTTtRRtTTTtTO....",  # 17
    "....OTtTTTTttTTTTtTO....",  # 18
    "....OCOTTTTTTTTTTOCO....",  # 19 white sailor cuffs
    "....OSOTttttttttTOSO....",  # 20
    ".....OOKkKkKKkKkKOO.....",  # 21 pleated navy skirt
    ".....OKkKKkKKkKKkKO.....",  # 22
    ".....OKkKKkKKkKKkKO.....",  # 23
    ".....OkkKKkKKkKKkkO.....",  # 24
    "......OOOWwOOWwOOO......",  # 25 white socks
    "........OWwOOWwO........",  # 26
    "........OWwOOWwO........",  # 27
    "........OFFOOFFO........",  # 28 brown loafers
    ".......OFfFOOFfFO.......",  # 29
    ".......OOOOOOOOOO.......",  # 30
    "........................",  # 31
]

TEEN_DOWN_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "....OHhOOCcTTcCOOhHO....",
    "....OOOTCCcRRcCCTOOO....",
    "....OTtTTcRRRRcTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "...OOCOTTTtRRtTTTtTO....",
    "...OSOTTTTTttTTTTOCO....",
    "....OOOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

TEEN_DOWN_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "....OHhOOCcTTcCOOhHO....",
    "....OOOTCCcRRcCCTOOO....",
    "....OTtTTcRRRRcTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "....OTtTTTtRRtTTTOCOO...",
    "....OCOTTTTttTTTTTOSO...",
    "....OSOTttttttttTOOO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

TEEN_UP_IDLE = [
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHhHhHHHHHHHHhHhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "....OOhHhhHHHHhhHhOO....",  # sleek bob reveals sailor flap
    "....OOTCCCCCCCCCCtOO....",
    "....OTtCTTTTTTTTCtTO....",
    "....OTtCCCCCCCCCCtTO....",
    "....OTtTTTTTTTTTTtTO....",
    "....OTtTTTTttTTTTtTO....",
    "....OCOTTTTTTTTTTOCO....",
    "....OSOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    "........OWwOOWwO........",
    "........OWwOOWwO........",
    "........OFFOOFFO........",
    ".......OFfFOOFfFO.......",
    ".......OOOOOOOOOO.......",
    "........................",
]

TEEN_UP_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHhHhHHHHHHHHhHhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "....OOhHhhHHHHhhHhOO....",
    "....OOTCCCCCCCCCCtOO....",
    "....OTtCTTTTTTTTCtTO....",
    "....OTtCCCCCCCCCCtTO....",
    "...OOCOTTTTTTTTTTtTO....",
    "...OSOTTTTTttTTTTOCO....",
    "....OOOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

TEEN_UP_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHHHHhHHHHHHhHHHHO...",
    "...OHHHHHHHHHHHHHHHHO...",
    "...OHhHhHHHHHHHHhHhHO...",
    "...OHhHhhHHHHHHhhHhHO...",
    "....OOhHhhHHHHhhHhOO....",
    "....OOTCCCCCCCCCCtOO....",
    "....OTtCTTTTTTTTCtTO....",
    "....OTtCCCCCCCCCCtTO....",
    "....OTtTTTTTTTTTTOCOO...",
    "....OCOTTTTttTTTTTOSO...",
    "....OSOTttttttttTOOO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

# Sleek bob profile + inset eye + fuller navy sailor torso
TEEN_LEFT_IDLE = [
    "........................",  # 0
    "........OOOOOOO.........",  # 1
    "......OOHHHHHHHOO.......",  # 2
    ".....OHHLLHHHHHHHO......",  # 3
    ".....OHLHHHHHHHHHHO.....",  # 4
    "....OHHHHHHHHHHHHHO.....",  # 5  sleeker bob silhouette (not round afro)
    "....OHhHhhHHHHHHHHO.....",  # 6
    "....OHhSShHHHHHHHHO.....",  # 7
    "....OHsSSsHhhhHHHHO.....",  # 8
    "....OSSEESSSHhHHHHO.....",  # 9  clean inset eye
    "....OSSeESSSHhHHHHO.....",  # 10
    ".....OSSSSsSHhHHHHO.....",  # 11
    "......OsssSHhHHHHHO.....",  # 12 neat bob ends cleanly at shoulder
    ".......OOCcOHhHHhO......",  # 13
    "......ORCCCTtOOOOO......",  # 14 crimson ribbon + white sailor collar
    ".....ORTTTTtTO..........",  # 15 fuller sailor jacket
    ".....OTTTTtTtO..........",  # 16
    ".....OTTTtTTtO..........",  # 17
    ".....OTTTtTTtO..........",  # 18
    ".....OTtTCtTtO..........",  # 19 white cuff
    ".....OTtTSOtTO..........",  # 20
    ".....OOKkKKkKOO.........",  # 21 fuller pleated skirt
    ".....OKkKKkKKkO.........",  # 22
    ".....OKkKKkKKkO.........",  # 23
    ".....OkkKKkKKkO.........",  # 24
    "......OOOWwOOO..........",  # 25
    "........OWwO............",  # 26
    "........OWwO............",  # 27
    ".......OFFFO............",  # 28
    "......OFfFFO............",  # 29
    "......OOOOOO............",  # 30
    "........................",  # 31
]

TEEN_LEFT_STEP1 = [
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLHHHHHHHHHHO.....",
    "....OHHHHHHHHHHHHHO.....",
    "....OHhHhhHHHHHHHHO.....",
    "....OHhSShHHHHHHHHO.....",
    "....OHsSSsHhhhHHHHO.....",
    "....OSSEESSSHhHHHHO.....",
    "....OSSeESSSHhHHHHO.....",
    ".....OSSSSsSHhHHHHO.....",
    "......OsssSHhHHHHHO.....",
    ".......OOCcOHhHHhO......",
    "......ORCCCTtOOOOO......",
    ".....ORTTTTtTO..........",
    ".....OTTTTtTtO..........",
    "....OCtTTtTTtO..........",
    "....OSTTTtTTtO..........",
    ".....OOTtTtTO...........",
    ".....OKkKKkKKO..........",
    "....OKkKKkKKkKO.........",
    "....OkkKKkKKkkO.........",
    ".....OOOWwOOWOO.........",
    "......OWwO.OwWO.........",
    ".....OFFO...OwWO........",
    "....OFfFO...OFFO........",
    "....OOOOO...OOOO........",
    "........................",
    "........................",
    "........................",
]

TEEN_LEFT_STEP2 = [
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLHHHHHHHHHHO.....",
    "....OHHHHHHHHHHHHHO.....",
    "....OHhHhhHHHHHHHHO.....",
    "....OHhSShHHHHHHHHO.....",
    "....OHsSSsHhhhHHHHO.....",
    "....OSSEESSSHhHHHHO.....",
    "....OSSeESSSHhHHHHO.....",
    ".....OSSSSsSHhHHHHO.....",
    "......OsssSHhHHHHHO.....",
    ".......OOCcOHhHHhO......",
    "......ORCCCTtOOOOO......",
    ".....ORTTTTtTO..........",
    ".....OTTTTtTtO..........",
    ".....OTTTtTCTO..........",
    ".....OTTTtTSTO..........",
    ".....OTtTtTOOO..........",
    ".....OKkKKkKKO..........",
    ".....OKkKKkKKkO.........",
    ".....OkkKKkKKkO.........",
    "......OOWwOOWOO.........",
    ".......OWwO.OwWO........",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

TEEN_SIT = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSeESSSSeESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "....OHhOOCcTTcCOOhHO....",
    "....OOOTCCcRRcCCTOOO....",
    "....OTtTTcRRRRcTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "....OCOTTTTttTTTTOCO....",
    "....OTtTOSSOOSSOTtTO....",
    "....OOKkKkkKKkkKkKOO....",
    "...OKkKKkKKKKKKkKKkKO...",
    "...OkkKKkKKKKKKkKKkkO...",
    "....OOOWwOOOOOOWwOOO....",
    "......OFFO....OFFO......",
    ".....OFfFO....OFfFO.....",
    ".....OOOOO....OOOOO.....",
    "........................",
    "........................",
    "........................",
]

TEEN_CLOSED_EYES = [
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHHHHLHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHhHhhHHhHHhhHhO....",
    "...OHhHhSShHSHhSShHhO...",
    "...OHhHSSsSSSSSsSSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHSEESSSSEESSHhO...",
    "...OHhHSSSSSSSSSSSHhO...",
    "...OHhHhssSSSSssHhHhO...",
    "....OHhOOCcTTcCOOhHO....",
    "....OOOTCCcRRcCCTOOO....",
    "....OTtTTcRRRRcTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "....OTtTTTtRRtTTTtTO....",
    "....OTtTTTTttTTTTtTO....",
    "....OCOTTTTTTTTTTOCO....",
    "....OSOTttttttttTOSO....",
    ".....OOKkKkKKkKkKOO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OKkKKkKKkKKkKO.....",
    ".....OkkKKkKKkKKkkO.....",
    "......OOOWwOOWwOOO......",
    "........OWwOOWwO........",
    "........OWwOOWwO........",
    "........OFFOOFFO........",
    ".......OFfFOOFfFO.......",
    ".......OOOOOOOOOO.......",
    "........................",
]


# ============================================================================
# CHILD MUTSUKI (100% symmetric petite build + twin braids + gold hairclip
#                + cozy cream cardigan + soft rose collar + chestnut skirt)
# ============================================================================

CHILD_DOWN_IDLE = [
    "........................",  # 0
    "........................",  # 1
    "........................",  # 2  2px shorter than teen/adult
    "........OOOOOOOO........",  # 3
    "......OOHHHHHHHHOO......",  # 4
    ".....OHHLLHHHHLLHHO.....",  # 5
    "....OHHLHHHHHHAAHLHO....",  # 6  tiny warm gold hairclip
    "....OHhHhhHHhHHhhHhO....",  # 7
    "....OHhSShHSSHhSShHO....",  # 8
    "....OHsSSSSSSSSSSsHO....",  # 9
    "....OHhSEESSSSEEShHO....",  # 10 100% centered symmetric 2x2 eyes!
    "....OHhSeESSSSeEShHO....",  # 11
    "....OHhSSSSSSSSSShHO....",  # 12 clean mouthless cheeks
    "...OHhOhssSSSSssOhHhO...",  # 13 symmetric twin braids
    "...OhHOOOCCccCCOOOHhO...",  # 14 soft rose collar
    "..OHhOOOTuCccCuTOOOOhO..",  # 15 braids with soft rose tie
    "..OCOOOTTTuTTuTTTOOOcO..",  # 16 cozy cream knit cardigan
    "..OO..OTtTTtRtTTtTO.OO..",  # 17
    "......OTtTTtRtTTtTO.....",  # 18
    "......OTtTTtRtTTtTO.....",  # 19
    "......OSOTttttttOSO.....",  # 20
    "......OOKkKkKkKkKOO.....",  # 21 chestnut pleated skirt
    "......OKkKKkKkKKkKO.....",  # 22
    "......OKkKKkKkKKkKO.....",  # 23
    "......OkkKKkKkKKkkO.....",  # 24
    ".......OOWwOOWwOOO......",  # 25 white socks
    "........OWwOOWwO........",  # 26
    "........OWwOOWwO........",  # 27
    "........OFFOOFFO........",  # 28 little red-brown shoes
    ".......OFfFOOFfFO.......",  # 29
    ".......OOOOOOOOOO.......",  # 30
    "........................",  # 31
]

CHILD_DOWN_STEP1 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHAAHLHO....",
    "....OHhHhhHHhHHhhHhO....",
    "....OHhSShHSSHhSShHO....",
    "....OHsSSSSSSSSSSsHO....",
    "....OHhSEESSSSEEShHO....",
    "....OHhSeESSSSeEShHO....",
    "....OHhSSSSSSSSSShHO....",
    "...OHhOhssSSSSssOhHhO...",
    "...OhHOOOCCccCCOOOHhO...",
    "..OHhOOOTuCccCuTOOOOhO..",
    "..OCOOOTTTuTTuTTTOOOcO..",
    "..OO.OOTtTTtRtTTtTO.OO..",
    ".....OSOTTtTRtTTtTO.....",
    "......OOOTttttttOSO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

CHILD_DOWN_STEP2 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHAAHLHO....",
    "....OHhHhhHHhHHhhHhO....",
    "....OHhSShHSSHhSShHO....",
    "....OHsSSSSSSSSSSsHO....",
    "....OHhSEESSSSEEShHO....",
    "....OHhSeESSSSeEShHO....",
    "....OHhSSSSSSSSSShHO....",
    "...OHhOhssSSSSssOhHhO...",
    "...OhHOOOCCccCCOOOHhO...",
    "..OHhOOOTuCccCuTOOOOhO..",
    "..OCOOOTTTuTTuTTTOOOcO..",
    "..OO..OTtTTtRtTTtTOO.OO.",
    "......OTtTTtRtTTTOSO....",
    "......OSOTttttttOOO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

CHILD_UP_IDLE = [
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHhHHHHHHHHHHhHO....",
    "....OOhHhHHHHHHhHhOO....",
    "...OHhOOhHHHHHHhOOhHO...",
    "...OhHOOOTTTTTTOOOHhO...",
    "..OHhOOOTTTTTTTTOOOOhO..",
    "..OCOOOTtTTTTTTtTOOOcO..",
    "..OO..OTtTTTTTTtTO..OO..",
    "......OTtTTttTTtTO......",
    "......OTtTTttTTtTO......",
    "......OSOTttttttOSO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    "........OWwOOWwO........",
    "........OWwOOWwO........",
    "........OFFOOFFO........",
    ".......OFfFOOFfFO.......",
    ".......OOOOOOOOOO.......",
    "........................",
]

CHILD_UP_STEP1 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHhHHHHHHHHHHhHO....",
    "....OOhHhHHHHHHhHhOO....",
    "...OHhOOhHHHHHHhOOhHO...",
    "...OhHOOOTTTTTTOOOHhO...",
    "..OHhOOOTTTTTTTTOOOOhO..",
    "..OCOOOTtTTTTTTtTOOOcO..",
    "..OO.OOTtTTTTTTtTO..OO..",
    ".....OSOTTTttTTtTO......",
    "......OOOTttttttOSO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OFFO..OwWO.......",
    "......OFfFO..OFFO.......",
    "......OOOOO..OOOO.......",
    "........................",
    "........................",
    "........................",
]

CHILD_UP_STEP2 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLLLLLLLHHO.....",
    "....OHHLLHHHHHHLLHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHHHHHHHHHHHHHHO....",
    "....OHHHHhHHHHhHHHHO....",
    "....OHhHHHHHHHHHHhHO....",
    "....OOhHhHHHHHHhHhOO....",
    "...OHhOOhHHHHHHhOOhHO...",
    "...OhHOOOTTTTTTOOOHhO...",
    "..OHhOOOTTTTTTTTOOOOhO..",
    "..OCOOOTtTTTTTTtTOOOcO..",
    "..OO..OTtTTTTTTtTOO.OO..",
    "......OTtTTttTTTOSO.....",
    "......OSOTttttttOOO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    ".......OWwO..OwWO.......",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

CHILD_LEFT_IDLE = [
    "........................",  # 0
    "........................",  # 1
    "........................",  # 2
    "........OOOOOOO.........",  # 3
    "......OOHHHHHHHOO.......",  # 4
    ".....OHHLLHHHHHHHO......",  # 5
    ".....OHLAAHHHHHHHHO.....",  # 6  gold hairclip
    ".....OHhHhhHHHHHHHO.....",  # 7
    ".....OHhSShHHHHHHHO.....",  # 8
    ".....OHsSSsHhhhHHHO.....",  # 9
    ".....OSSEESSSHhHHHO.....",  # 10 clean inset profile eye
    ".....OSSeESSSHhHHHO.....",  # 11
    "......OSSSSsSHhHHO......",  # 12
    ".......OsssSOhHHO.......",  # 13
    "......OOCCCOOhHHO.......",  # 14 rose collar + trailing braid
    ".....OOTuTTO.OHhO.......",  # 15 fuller cozy cardigan
    ".....OTTTTtO..OhHO......",  # 16
    ".....OTTTtTO...OCcO.....",  # 17 cute rose braid tie!
    ".....OTTTtTO....OO......",  # 18
    ".....OTtTtTO............",  # 19
    ".....OTtSOtO............",  # 20
    ".....OOKkKKkO...........",  # 21 fuller skirt
    ".....OKkKKkKkO..........",  # 22
    ".....OKkKKkKkO..........",  # 23
    ".....OkkKKkKkO..........",  # 24
    "......OOOWwOO...........",  # 25
    "........OWwO............",  # 26
    "........OWwO............",  # 27
    ".......OFFFO............",  # 28
    "......OFfFFO............",  # 29
    "......OOOOOO............",  # 30
    "........................",  # 31
]

CHILD_LEFT_STEP1 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLAAHHHHHHHHO.....",
    ".....OHhHhhHHHHHHHO.....",
    ".....OHhSShHHHHHHHO.....",
    ".....OHsSSsHhhhHHHO.....",
    ".....OSSEESSSHhHHHO.....",
    ".....OSSeESSSHhHHHO.....",
    "......OSSSSsSHhHHO......",
    ".......OsssSOhHHO.......",
    "......OOCCCOOhHHO.......",
    ".....OOTuTTO.OHhO.......",
    ".....OTTTTtO..OhHO......",
    "....OTtTTtTO...OCcO.....",
    "....OSTTTtTO....OO......",
    ".....OOTtTtO............",
    ".....OKkKKkKkO..........",
    "....OKkKKkKKkO..........",
    "....OkkKKkKKkO..........",
    ".....OOOWwOOWO..........",
    "......OWwO.OwWO.........",
    ".....OFFO...OwWO........",
    "....OFfFO...OFFO........",
    "....OOOOO...OOOO........",
    "........................",
    "........................",
    "........................",
]

CHILD_LEFT_STEP2 = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHLLHHHHHHHO......",
    ".....OHLAAHHHHHHHHO.....",
    ".....OHhHhhHHHHHHHO.....",
    ".....OHhSShHHHHHHHO.....",
    ".....OHsSSsHhhhHHHO.....",
    ".....OSSEESSSHhHHHO.....",
    ".....OSSeESSSHhHHHO.....",
    "......OSSSSsSHhHHO......",
    ".......OsssSOhHHO.......",
    "......OOCCCOOhHHO.......",
    ".....OOTuTTO.OHhO.......",
    ".....OTTTTtO..OhHO......",
    ".....OTTTtTTO..OCcO.....",
    ".....OTtTTTSO...OO......",
    ".....OTtTtOOO...........",
    ".....OKkKKkKkO..........",
    ".....OKkKKkKKkO.........",
    ".....OkkKKkKKkO.........",
    "......OOWwOOWO..........",
    ".......OWwO.OwWO........",
    ".......OWwO..OFFO.......",
    ".......OFFO..OFfFO......",
    ".......OOOO..OOOOO......",
    "........................",
    "........................",
    "........................",
]

CHILD_SIT = [
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHAAHLHO....",
    "....OHhHhhHHhHHhhHhO....",
    "....OHhSShHSSHhSShHO....",
    "....OHsSSSSSSSSSSsHO....",
    "....OHhSEESSSSEEShHO....",
    "....OHhSeESSSSeEShHO....",
    "....OHhSSSSSSSSSShHO....",
    "...OHhOhssSSSSssOhHhO...",
    "...OhHOOOCCccCCOOOHhO...",
    "..OHhOOOTuCccCuTOOOOhO..",
    "..OCOOOTtTTtRtTTtTOOcO..",
    "..OO..OTtTOSSOOSSOTtTO..",
    "....OOKkKkkKKkkKkKOO....",  # centered cleanly!
    "...OKkKKkKKKKKKkKKkKO...",
    "...OkkKKkKKKKKKkKKkkO...",
    "....OOOWwOOOOOOWwOOO....",
    "......OFFO....OFFO......",
    ".....OFfFO....OFfFO.....",
    ".....OOOOO....OOOOO.....",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
]

CHILD_CLOSED_EYES = [
    "........................",
    "........................",
    "........................",
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHLLHHHHLLHHO.....",
    "....OHHLHHHHHHAAHLHO....",
    "....OHhHhhHHhHHhhHhO....",
    "....OHhSShHSSHhSShHO....",
    "....OHsSSSSSSSSSSsHO....",
    "....OHhSSSSSSSSSShHO....",
    "....OHhSEESSSSEEShHO....",
    "....OHhSSSSSSSSSShHO....",
    "...OHhOhssSSSSssOhHhO...",
    "...OhHOOOCCccCCOOOHhO...",
    "..OHhOOOTuCccCuTOOOOhO..",
    "..OCOOOTTTuTTuTTTOOOcO..",
    "..OO..OTtTTtRtTTtTO.OO..",
    "......OTtTTtRtTTtTO.....",
    "......OTtTTtRtTTtTO.....",
    "......OSOTttttttOSO.....",
    "......OOKkKkKkKkKOO.....",
    "......OKkKKkKkKKkKO.....",
    "......OKkKKkKkKKkKO.....",
    "......OkkKKkKkKKkkO.....",
    ".......OOWwOOWwOOO......",
    "........OWwOOWwO........",
    "........OWwOOWwO........",
    "........OFFOOFFO........",
    ".......OFfFOOFfFO.......",
    ".......OOOOOOOOOO.......",
    "........................",
]


def build_sheet(filename, pal, frames):
    img = Image.new("RGBA", (72, 160), (0, 0, 0, 0))
    for (col, row), pattern in frames.items():
        draw_frame(img, col, row, pattern, pal)
    out = os.path.join(SPRITE_DIR, filename)
    img.save(out)
    print(f"Wrote {out} ({img.size[0]}x{img.size[1]})")
    return img


def build_all_mutsuki_sprites():
    build_sheet(
        "mutsuki_adult.png",
        PAL_ADULT,
        {
            (0, 0): ADULT_DOWN_IDLE,
            (1, 0): ADULT_DOWN_STEP1,
            (2, 0): ADULT_DOWN_STEP2,
            (0, 1): ADULT_UP_IDLE,
            (1, 1): ADULT_UP_STEP1,
            (2, 1): ADULT_UP_STEP2,
            (0, 2): ADULT_LEFT_IDLE,
            (1, 2): ADULT_LEFT_STEP1,
            (2, 2): ADULT_LEFT_STEP2,
            (0, 3): mirror_rows(ADULT_LEFT_IDLE),
            (1, 3): mirror_rows(ADULT_LEFT_STEP1),
            (2, 3): mirror_rows(ADULT_LEFT_STEP2),
            (0, 4): ADULT_SIT,
            (1, 4): ADULT_CLOSED_EYES,
            (2, 4): ADULT_PILLOW,
        },
    )
    build_sheet(
        "mutsuki_teen.png",
        PAL_TEEN,
        {
            (0, 0): TEEN_DOWN_IDLE,
            (1, 0): TEEN_DOWN_STEP1,
            (2, 0): TEEN_DOWN_STEP2,
            (0, 1): TEEN_UP_IDLE,
            (1, 1): TEEN_UP_STEP1,
            (2, 1): TEEN_UP_STEP2,
            (0, 2): TEEN_LEFT_IDLE,
            (1, 2): TEEN_LEFT_STEP1,
            (2, 2): TEEN_LEFT_STEP2,
            (0, 3): mirror_rows(TEEN_LEFT_IDLE),
            (1, 3): mirror_rows(TEEN_LEFT_STEP1),
            (2, 3): mirror_rows(TEEN_LEFT_STEP2),
            (0, 4): TEEN_SIT,
            (1, 4): TEEN_CLOSED_EYES,
            (2, 4): ADULT_PILLOW,
        },
    )
    build_sheet(
        "mutsuki_child.png",
        PAL_CHILD,
        {
            (0, 0): CHILD_DOWN_IDLE,
            (1, 0): CHILD_DOWN_STEP1,
            (2, 0): CHILD_DOWN_STEP2,
            (0, 1): CHILD_UP_IDLE,
            (1, 1): CHILD_UP_STEP1,
            (2, 1): CHILD_UP_STEP2,
            (0, 2): CHILD_LEFT_IDLE,
            (1, 2): CHILD_LEFT_STEP1,
            (2, 2): CHILD_LEFT_STEP2,
            (0, 3): mirror_rows(CHILD_LEFT_IDLE),
            (1, 3): mirror_rows(CHILD_LEFT_STEP1),
            (2, 3): mirror_rows(CHILD_LEFT_STEP2),
            (0, 4): CHILD_SIT,
            (1, 4): CHILD_CLOSED_EYES,
            (2, 4): ADULT_PILLOW,
        },
    )


if __name__ == "__main__":
    build_all_mutsuki_sprites()
