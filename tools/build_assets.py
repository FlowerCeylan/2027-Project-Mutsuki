#!/usr/bin/env python3
"""
Deterministic pixel-art asset builder for Project Mutsuki (《睦月》).
Produces cohesive, restricted-palette 16x24 character sprites, faceless NPCs,
16x16 keepsake icons (Act 1 & Act 2 transformed forms), and a 16x16 tileset
covering Reality 1K Apartment, Childhood Dream, First Door, Adolescence Dream,
and independent Ruin spaces.
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITE_DIR = os.path.join(ROOT, "assets", "sprites")
TILE_DIR = os.path.join(ROOT, "assets", "tiles")
os.makedirs(SPRITE_DIR, exist_ok=True)
os.makedirs(TILE_DIR, exist_ok=True)


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


# Cohesive muted nostalgic palette
C = {
    ".": (0, 0, 0, 0),
    "k": hex_rgba("#12141e"),  # deep warm ink outline
    "K": hex_rgba("#1d2030"),  # soft dark hair / shoe
    "h": hex_rgba("#2b2e42"),  # hair midtone
    "H": hex_rgba("#464b64"),  # hair highlight
    "s": hex_rgba("#ebd4c1"),  # skin light
    "S": hex_rgba("#cca992"),  # skin shadow
    "w": hex_rgba("#e5dfd2"),  # warm off-white
    "W": hex_rgba("#b9b2a4"),  # warm gray-white
    "r": hex_rgba("#b86b5e"),  # childhood muted terracotta cardigan
    "R": hex_rgba("#874a42"),  # terracotta shadow
    "n": hex_rgba("#2e3a54"),  # teen sailor navy
    "N": hex_rgba("#1f273a"),  # navy shadow
    "b": hex_rgba("#434b5c"),  # adult slate sweater
    "B": hex_rgba("#2e3442"),  # adult sweater shadow
    "c": hex_rgba("#d8a866"),  # warm amber / crown gold / desk light
    "C": hex_rgba("#9c723e"),  # amber shadow
    "g": hex_rgba("#769870"),  # sage green
    "G": hex_rgba("#4f6b4d"),  # deep green
    "u": hex_rgba("#6c8fae"),  # dusty sky blue
    "U": hex_rgba("#46617a"),  # deep slate blue
    "p": hex_rgba("#c95a61"),  # red pen / ribbon
    "P": hex_rgba("#85363d"),  # deep muted crimson
    "y": hex_rgba("#f4e898"),  # firefly pale gold
    "d": hex_rgba("#6c6258"),  # dusty wood / brown
    "D": hex_rgba("#463f39"),  # dark wood
    "m": hex_rgba("#8d8b96"),  # faceless mist silver
    "M": hex_rgba("#5d5e6b"),  # faceless mist shadow
}


def stamp_pattern(img, ox, oy, rows, palette=C):
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            col = palette.get(ch)
            if col and col[3] > 0:
                px[ox + x, oy + y] = col


def make_mutsuki_sheet(outfit_light, outfit_dark, skirt_col, collar_col, age_style):
    """
    Build a 16x24 sprite sheet:
      Row 0: Down  (idle, walk1, walk2)
      Row 1: Up    (idle, walk1, walk2)
      Row 2: Left  (idle, walk1, walk2)
      Row 3: Right (idle, walk1, walk2)
      Row 4: Special poses (col 0 = sitting peacefully, col 1 = kneeling/looking down, col 2 = face-in-pillow)
    """
    pal = dict(C)
    pal["o"] = hex_rgba(outfit_light)
    pal["O"] = hex_rgba(outfit_dark)
    pal["q"] = hex_rgba(skirt_col)
    pal["l"] = hex_rgba(collar_col)

    # Slightly shorter child sprite (shifted 2px lower) vs teen/adult
    y_off = 2 if age_style == "child" else 0
    sheet = Image.new("RGBA", (16 * 3, 24 * 5), (0, 0, 0, 0))

    # --- DOWN (facing camera) ---
    down_top = [
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhKhhKhhk...",
        "...khsssssshk...",
        "...khsksskshk...",
        "...khsssssshk...",
        "....kKSSSSKk....",
        "....koollook....",
        "...koollllOOk...",
        "...ksoooooOsk...",
        "...ksoooooOsk...",
        "....koOOOOOk....",
        "....kqqqqqqk....",
        "....kqqqqqqk....",
        "....kqqqqqqk....",
    ]
    down_legs = [
        [
            ".....kSkkSk.....",
            ".....kSkkSk.....",
            ".....kKkkKk.....",
            ".....kkkkkk.....",
        ],
        [
            "....kSk..kSk....",
            "....kKk..kSk....",
            "....kkk..kKk....",
            ".........kkk....",
        ],
        [
            "....kSk..kSk....",
            "....kSk..kKk....",
            "....kKk..kkk....",
            "....kkk.........",
        ],
    ]
    for col in range(3):
        stamp_pattern(sheet, col * 16, y_off, down_top + down_legs[col], pal)

    # --- UP (back view) ---
    up_top = [
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhhhhhhhk...",
        "...khhhhhhhhk...",
        "...khhKKKKhhk...",
        "...khhKKKKhhk...",
        "....kKKKKKKk....",
        "....koollook....",
        "...koollllOOk...",
        "...koooooooOk...",
        "...ksoooooOsk...",
        "....koOOOOOk....",
        "....kqqqqqqk....",
        "....kqqqqqqk....",
        "....kqqqqqqk....",
    ]
    for col in range(3):
        stamp_pattern(sheet, col * 16, 24 + y_off, up_top + down_legs[col], pal)

    # --- LEFT (side profile) ---
    left_top = [
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhhKhhHhk...",
        "...ksshhhhhhk...",
        "...ksKshhhhhk...",
        "...kssshhhhhk...",
        "....kSSKKKKk....",
        ".....kolOOk.....",
        "....koolOOOk....",
        "....ksoooOOk....",
        "....ksoooOOk....",
        ".....koOOOk.....",
        ".....kqqqqk.....",
        ".....kqqqqk.....",
        ".....kqqqqk.....",
    ]
    left_legs = [
        [
            "......kSSk......",
            "......kSSk......",
            ".....kKKKk......",
            ".....kkkkk......",
        ],
        [
            "....kSk..kSk....",
            "...kKk....kSk...",
            "...kkk....kKk...",
            "..........kkk...",
        ],
        [
            ".....kSkkSk.....",
            ".....kSkkKk.....",
            ".....kKkkkk.....",
            ".....kkk........",
        ],
    ]
    for col in range(3):
        frame = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
        stamp_pattern(frame, 0, y_off, left_top + left_legs[col], pal)
        sheet.paste(frame, (col * 16, 48))
        # RIGHT is clean horizontal mirror of LEFT
        sheet.paste(frame.transpose(Image.FLIP_LEFT_RIGHT), (col * 16, 72))

    # --- ROW 4: SPECIAL POSES ---
    # Col 0: Sitting quietly (knees tucked, head slightly calm)
    sit_pose = [
        "................",
        "................",
        "................",
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhKhhKhhk...",
        "...khsssssshk...",
        "...khsksskshk...",
        "...khsssssshk...",
        "....kKSSSSKk....",
        "....koollook....",
        "...koollllOOk...",
        "...ksoooooOsk...",
        "...kqqqqqqqqk...",
        "..kqqqqqqqqqqk..",
        "..kqqkSqqSkqqk..",
        "...kkkKkkKkkk...",
        "......kkkk......",
    ]
    stamp_pattern(sheet, 0, 96 + y_off, sit_pose, pal)

    # Col 1: Crouching to examine something on the ground (signature Mutsuki gesture)
    crouch_pose = [
        "................",
        "................",
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhhhhhhhk...",
        "...khsssssshk...",
        "...khsssssshk...",
        "....kKSSSSKk....",
        "...koollllOOk...",
        "...koooooooOk...",
        "..ksoooooooOsk..",
        "..kqqqqqqqqqqk..",
        "...kqqqqqqqqk...",
        "....kSk..kSk....",
        "....kKk..kKk....",
        "....kkk..kkk....",
    ]
    stamp_pattern(sheet, 16, 96 + y_off, crouch_pose, pal)

    # Col 2: Lying with face buried quietly in pillow (used on real-world bed)
    pillow_pose = [
        "................",
        "................",
        "................",
        "................",
        "................",
        "..kkkkkkkkkkkk..",
        ".kwwwwwwwwwwwwk.",
        ".kwWWkkkkkkWWwk.",
        ".kwWkHHHHHHkWwk.",
        ".kwkHhhhhhhHkwk.",
        ".kWkhhhhhhhhkWk.",
        "..kkkoooooookk..",
        "...koolllllook..",
        "...kooooooooOk..",
        "...kOOOOOOOOOk..",
        "...kqqqqqqqqqk..",
        "....kkkkkkkkk...",
    ]
    stamp_pattern(sheet, 32, 96 + y_off, pillow_pose, pal)

    return sheet


def make_npc_sheet():
    """
    Build faceless NPC spritesheet (16x24 cells, 4 columns x 2 rows):
      (0,0): Mother silhouette (back/side, holding muted warm scarf)
      (1,0): Mother silhouette frame 2 (gentle sway)
      (2,0): Faceless dream pedestrian idle
      (3,0): Faceless dream pedestrian pause/turn
      (0,1): Stray cat sitting (16x24 bottom-aligned)
      (1,1): Stray cat tail sway
      (2,1): Faceless desk-mate silhouette (half-earphone wire)
      (3,1): Empty bamboo/wood chair with draped scarf
    """
    sheet = Image.new("RGBA", (16 * 4, 24 * 2), (0, 0, 0, 0))

    mother_f1 = [
        ".....kkkkkk.....",
        "....kHHHHHHk....",
        "...kHhhhhhhHk...",
        "...khhhhhhhhk...",
        "...khhhhhhhhk...",
        "...khhKKKKhhk...",
        "...khhKKKKhhk...",
        "...khrRRRRrhk...",
        "..krrRRRRRRrrk..",
        "..kwwwwrrwwwwk..",
        "..kwwWWrrWWwwk..",
        "..kwwWWrrWWwwk..",
        "...kwwWWWWwwk...",
        "...kddddddddk...",
        "...kddddddddk...",
        "...kddddddddk...",
        "...kddddddddk...",
        "...kDDddddDDk...",
        "....kDDkkDDk....",
        "....kKkkkkKk....",
        "....kkkkkkkk....",
    ]
    mother_f2 = list(mother_f1)
    mother_f2[10] = "..kwwWWrrWWwwk.."
    mother_f2[11] = "..kwwWWrRWWwwk.."
    stamp_pattern(sheet, 0, 2, mother_f1)
    stamp_pattern(sheet, 16, 2, mother_f2)

    # Faceless dream pedestrian (pale mist face, muted slate coat)
    ped_1 = [
        ".....kkkkkk.....",
        "....kMMMMMMk....",
        "...kMmmmmmmMk...",
        "...kmmmmmmmmk...",
        "...kmmmmmmmmk...",
        "...kmmmmmmmmk...",
        "....kMMMMMMk....",
        "....kBBBBBBk....",
        "...kBbbbbbbBk...",
        "...kBbbbbbbBk...",
        "...kBbbbbbbBk...",
        "...kBbbbbbbBk...",
        "....kBBBBBBk....",
        "....kKKKKKKk....",
        "....kKKkkKKk....",
        "....kKKkkKKk....",
        "....kKKkkKKk....",
        "....kKkkkkKk....",
        "....kkkkkkkk....",
    ]
    ped_2 = list(ped_1)
    ped_2[16] = "...kKKk..kKKk..."
    stamp_pattern(sheet, 32, 3, ped_1)
    stamp_pattern(sheet, 48, 3, ped_2)

    # Stray cat (warm calico-gray silhouette)
    cat_1 = [
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "....kk....kk....",
        "...kddk..kddk...",
        "...kddddddddk...",
        "...kdwddddwdk...",
        "...kddddddddk...",
        "....kddddddk....",
        "...kddwwwwddk...",
        "...kddwwwwddk..k",
        "...kddddddddk.kd",
        "...kddddddddkkdk",
        "....kddkkddkddk.",
        "....kkkkkkkkkk..",
    ]
    cat_2 = list(cat_1)
    cat_2[14] = "...kddwwwwddk.k."
    cat_2[15] = "...kddwwwwddkkdk"
    cat_2[16] = "...kddddddddkdk."
    cat_2[17] = "...kddddddddkk.."
    stamp_pattern(sheet, 0, 27, cat_1)
    stamp_pattern(sheet, 16, 27, cat_2)

    # Faceless desk-mate (navy uniform + faint white earphone cord running from ear to collar)
    friend = [
        ".....kkkkkk.....",
        "....kMMMMMMk....",
        "...kMmmmmmmMk...",
        "...kmmmmmmmmk...",
        "...kmmmmmmwmk...",
        "...kmmmmmmwmk...",
        "....kMMMMwMk....",
        "....kNNNNwNk....",
        "...kNnnnnwNNk...",
        "...kNnnnwnNNk...",
        "...kNnnnwnNNk...",
        "...kNnnnnnNNk...",
        "....kNNNNNNk....",
        "....kKKKKKKk....",
        "....kKKkkKKk....",
        "....kKKkkKKk....",
        "....kKKkkKKk....",
        "....kKkkkkKk....",
        "....kkkkkkkk....",
    ]
    stamp_pattern(sheet, 32, 27, friend)

    # Draped scarf over chair (quiet keepsake prop)
    chair = [
        "................",
        "................",
        "................",
        "....kkkkkkkk....",
        "...kddddddddk...",
        "...kdrrrrrrdk...",
        "...kdrRRRRrdk...",
        "...kddrrrrddk...",
        "...kddddddddk...",
        "...kDDrrrrDDk...",
        "...kDDkRRkDDk...",
        "..kddddrrddddk..",
        "..kddddddddddk..",
        "..kDDkkkkkkDDk..",
        "..kDDk....kDDk..",
        "..kDDk....kDDk..",
        "..kDDk....kDDk..",
        "..kkkk....kkkk..",
    ]
    stamp_pattern(sheet, 48, 28, chair)

    return sheet


def make_items_sheet():
    """
    16x16 icons arranged in 6 columns x 2 rows:
      Row 0 (Act 1 / primary):
        0: umbrella (warm umbrella)
        1: crayon (short colored crayons)
        2: firefly_jar (glass jar with glowing fireflies)
        3: paper_crown (folded gold paper crown)
        4: mother_tape (cream cassette tape)
        5: report_card (folded white sheet with muted red mark)
      Row 1 (Act 2 transformed / extras):
        0: umbrella_act2 (bent-rib broken umbrella)
        1: crayon_act2 (blank-last-page sketchbook)
        2: firefly_jar_act2 (late-night desk lamp)
        3: paper_crown_act2 (stiff honor ribbon)
        4: mother_tape_act2 (tangled cassette)
        5: half_earphone (white half-earphone)
    """
    sheet = Image.new("RGBA", (16 * 6, 16 * 2), (0, 0, 0, 0))

    icons_row0 = [
        # 0: Mother's umbrella
        [
            ".......kk.......",
            ".....kkrrkk.....",
            "...kkrrrrrrkk...",
            "..krrRRRRRRrrk..",
            ".krrrrRRRRrrrrk.",
            ".kRRRRRRRRRRRRk.",
            "..kkkkkkkkkkkk..",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".....k.kd.......",
            ".....kddk.......",
            "......kk........",
            "................",
        ],
        # 1: Crayons
        [
            "................",
            "....kk..kk..kk..",
            "...krrkkcckkuuk.",
            "...krrkkcckkuuk.",
            "...kRRkkCCkkUUk.",
            "..kkkkkkkkkkkkk.",
            "..kwwwwwwwwwwwk.",
            "..kwrrwwccwwuwk.",
            "..kwrrwwccwwuwk.",
            "..kwwwwwwwwwwwk.",
            "..kWWWWWwWWWWWk.",
            "..kdddddddddddk.",
            "..kdddddddddddk.",
            "...kkkkkkkkkkk..",
            "................",
            "................",
        ],
        # 2: Firefly jar
        [
            ".....kkkkkk.....",
            "....kddddddk....",
            ".....kkkkkk.....",
            "....kuuuuuuk....",
            "...kuUkkkkUuk...",
            "...kuKkyykKuk...",
            "...kuKkyykKuk...",
            "...kuKKKKKKuk...",
            "...kuKKyyKKuk...",
            "...kuKKyyKKuk...",
            "...kuKKKKKKuk...",
            "...kuUkkkkUuk...",
            "....kuuuuuuk....",
            ".....kkkkkk.....",
            "................",
            "................",
        ],
        # 3: Paper crown
        [
            "................",
            "................",
            "................",
            "..k....kk....k..",
            "..kk..kcck..kk..",
            ".kcckkcccckkcck.",
            ".kccccCccCcccck.",
            ".kccCccccccCcck.",
            ".kcccccccccccck.",
            ".kCCCCCCCCCCCCk.",
            ".kcccccccccccck.",
            "..kkkkkkkkkkkk..",
            "................",
            "................",
            "................",
            "................",
        ],
        # 4: Mother's cassette tape
        [
            "................",
            "................",
            "..kkkkkkkkkkkk..",
            ".kwwwwwwwwwwwwk.",
            ".kwrrrrrrrrrrwk.",
            ".kwwwwwwwwwwwwk.",
            ".kwkKKkwwkKKkwk.",
            ".kwkKwkwwkKwkWk.",
            ".kwkKKkwwkKKkwk.",
            ".kwwwwwwwwwwwwk.",
            ".kWwwwwwwwwwwWk.",
            "..kWWkwwwwkWWk..",
            "..kkkkkkkkkkkk..",
            "................",
            "................",
            "................",
        ],
        # 5: Report card (forced burden)
        [
            "................",
            "...kkkkkkkkkk...",
            "..kwwwwwwwwwwk..",
            "..kwWWWWWwppwk..",
            "..kwwwwwwwppwk..",
            "..kwWWWWWWWWwk..",
            "..kwwwwwwwwwwk..",
            "..kwWWWWWwwpwk..",
            "..kwwwwwwwwwwk..",
            "..kwWWWWWWWWwk..",
            "..kwwwwwwwwwwk..",
            "..kwWWWWWwwwwk..",
            "..kWWWWWWWWWWk..",
            "...kkkkkkkkkk...",
            "................",
            "................",
        ],
    ]

    icons_row1 = [
        # 0: Broken-rib umbrella
        [
            ".......kk.......",
            ".....kkUUkk.....",
            "...kkUUUUUUkk...",
            "..kUUuuuuuuUUk..",
            ".kUUUUu..uUUUUk.",
            ".kUUUk....kUUUk.",
            "..kkk..kd..kkk..",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".......kd.......",
            ".....k.kd.......",
            ".....kddk.......",
            "......kk........",
            "................",
        ],
        # 1: Sketchbook (blank last page)
        [
            "................",
            "..kkkkkkkkkkkk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkwwwwwwwwk..",
            ".kddkWWWWWWWWk..",
            ".kDDkWWWWWWWWk..",
            "..kkkkkkkkkkkk..",
            "................",
            "................",
        ],
        # 2: Late-night desk lamp
        [
            "................",
            "......kkkk......",
            "....kkBBBBkk....",
            "...kBBBBBBBBk...",
            "..kBBBBBBBBBBk..",
            "..kkkkkkkkkkkk..",
            "...kyyyyyyyyk...",
            "....kyyyyyyk....",
            ".......kBk......",
            ".......kBk......",
            ".......kBk......",
            ".....kkBBkk.....",
            "....kBBBBBBk....",
            "....kkkkkkkk....",
            "................",
            "................",
        ],
        # 3: Honor ribbon (第一名的期待)
        [
            "................",
            ".....kkkkkk.....",
            "....kppppppk....",
            "...kppwwwwppk...",
            "...kpwppppwpk...",
            "...kppwwwwppk...",
            "....kppppppk....",
            ".....kPPPPk.....",
            "....kppkkppk....",
            "....kppkkppk....",
            "...kppk..kppk...",
            "...kppk..kppk...",
            "...kpk....kpk...",
            "...kk......kk...",
            "................",
            "................",
        ],
        # 4: Tangled cassette
        [
            "................",
            "..kkkkkkkkkkkk..",
            ".kWWWWWWWWWWWWk.",
            ".kWddddddddddWk.",
            ".kWkKKkWWkKKkWk.",
            ".kWkKWkWWkKWkWk.",
            ".kWkKKkWWkKKkWk.",
            ".kWWWWWWWWWWWWk.",
            "..kkWWkWWkWWkk..",
            "....kk.kk.kk....",
            "...kK..kK..Kk...",
            "..kK..kKKk..Kk..",
            "...kkK....Kkk...",
            "................",
            "................",
            "................",
        ],
        # 5: Half-earphone
        [
            "................",
            "................",
            "......kkkk......",
            ".....kwwwwk.....",
            "....kwwWWwwk....",
            "....kwwWWwwk....",
            ".....kwwwwk.....",
            "......kwwk......",
            "......kwwk......",
            ".....kwwk.......",
            "....kwwk...kk...",
            "....kwwk..kwwk..",
            ".....kwwkkwwk...",
            "......kkkkkk....",
            "................",
            "................",
        ],
    ]

    for i, pat in enumerate(icons_row0):
        stamp_pattern(sheet, i * 16, 0, pat)
    for i, pat in enumerate(icons_row1):
        stamp_pattern(sheet, i * 16, 16, pat)
    return sheet


def fill_rect(draw, x, y, w, h, col):
    draw.rectangle([x, y, x + w - 1, y + h - 1], fill=hex_rgba(col))


def make_tileset():
    """
    Build a 16x16 tileset atlas (16 cols x 4 rows = 256x64).
    Tile IDs are 1-indexed left-to-right, top-to-bottom (row * 16 + col + 1).
    """
    atlas = Image.new("RGBA", (16 * 16, 16 * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(atlas)

    def txy(tid):
        idx = tid - 1
        return (idx % 16) * 16, (idx // 16) * 16

    # --- ROW 0: Floors & Ground (IDs 1..16) ---
    # 1: Void indigo-black
    x, y = txy(1)
    fill_rect(d, x, y, 16, 16, "#0e1018")

    # 2: Apartment wood floor (warm muted winter wood)
    x, y = txy(2)
    fill_rect(d, x, y, 16, 16, "#3a3531")
    for yy in (0, 8):
        fill_rect(d, x, y + yy, 16, 1, "#2c2825")
    fill_rect(d, x + 7, y + 1, 1, 7, "#302c28")
    fill_rect(d, x + 14, y + 9, 1, 7, "#302c28")

    # 3: Tatami mat (childhood bedroom)
    x, y = txy(3)
    fill_rect(d, x, y, 16, 16, "#8c7f5d")
    for yy in range(1, 15, 2):
        fill_rect(d, x + 1, y + yy, 14, 1, "#827554")
    fill_rect(d, x, y, 16, 1, "#4a4f3c")
    fill_rect(d, x, y + 15, 16, 1, "#4a4f3c")

    # 4: Nexus tiled corridor floor (Yume Nikki quiet checkerboard)
    x, y = txy(4)
    fill_rect(d, x, y, 16, 16, "#1a1e2b")
    fill_rect(d, x, y, 8, 8, "#202535")
    fill_rect(d, x + 8, y + 8, 8, 8, "#202535")

    # 5: Summer dusk grass (firefly ridge)
    x, y = txy(5)
    fill_rect(d, x, y, 16, 16, "#23352a")
    for gx, gy in [(2, 3), (9, 5), (5, 11), (13, 12)]:
        fill_rect(d, x + gx, y + gy, 1, 2, "#324c3a")
        fill_rect(d, x + gx + 1, y + gy + 1, 1, 1, "#3f6048")

    # 6: Dirt ridge path
    x, y = txy(6)
    fill_rect(d, x, y, 16, 16, "#584a3d")
    for gx, gy in [(3, 4), (11, 2), (7, 10), (13, 13)]:
        fill_rect(d, x + gx, y + gy, 2, 1, "#6b5a4b")

    # 7: Wet rain veranda planks
    x, y = txy(7)
    fill_rect(d, x, y, 16, 16, "#2d3c49")
    for xx in (0, 8):
        fill_rect(d, x + xx, y, 1, 16, "#202c36")
    fill_rect(d, x + 2, y + 5, 5, 2, "#466075")
    fill_rect(d, x + 10, y + 11, 4, 2, "#466075")

    # 8: Crayon lane pavement (warm chalked street)
    x, y = txy(8)
    fill_rect(d, x, y, 16, 16, "#443f48")
    fill_rect(d, x, y + 15, 16, 1, "#353038")
    fill_rect(d, x + 3, y + 4, 4, 1, "#b86b5e")
    fill_rect(d, x + 9, y + 9, 4, 1, "#6c8fae")
    fill_rect(d, x + 5, y + 12, 3, 1, "#d8a866")

    # 9: Farewell veranda stone tiles (quiet pale slate)
    x, y = txy(9)
    fill_rect(d, x, y, 16, 16, "#4d525d")
    fill_rect(d, x, y, 16, 1, "#3c404a")
    fill_rect(d, x, y, 1, 16, "#3c404a")
    fill_rect(d, x + 8, y + 1, 1, 15, "#454954")

    # 10: Adolescent bedroom cool wood floor
    x, y = txy(10)
    fill_rect(d, x, y, 16, 16, "#353c4a")
    for yy in (0, 8):
        fill_rect(d, x, y + yy, 16, 1, "#272d38")
    fill_rect(d, x + 5, y + 1, 1, 7, "#2d3340")

    # 11: Exam corridor linoleum
    x, y = txy(11)
    fill_rect(d, x, y, 16, 16, "#49505e")
    fill_rect(d, x, y + 15, 16, 1, "#3a404c")
    fill_rect(d, x + 15, y, 1, 16, "#3a404c")
    fill_rect(d, x + 2, y + 2, 12, 12, "#4f5665")

    # 12: Rooftop concrete
    x, y = txy(12)
    fill_rect(d, x, y, 16, 16, "#585b66")
    for gx, gy in [(2, 3), (10, 7), (4, 12), (12, 14)]:
        fill_rect(d, x + gx, y + gy, 2, 1, "#4c4f5a")

    # 13: Ruin bleached grass / ash ground
    x, y = txy(13)
    fill_rect(d, x, y, 16, 16, "#282b33")
    for gx, gy in [(3, 4), (10, 8), (6, 13)]:
        fill_rect(d, x + gx, y + gy, 1, 2, "#3a3e48")

    # 14: Ruin faded crayon concrete
    x, y = txy(14)
    fill_rect(d, x, y, 16, 16, "#32343c")
    fill_rect(d, x + 4, y + 6, 4, 1, "#554a4d")
    fill_rect(d, x + 9, y + 11, 3, 1, "#454f58")

    # 15: Ruin damp empty veranda
    x, y = txy(15)
    fill_rect(d, x, y, 16, 16, "#242b33")
    for xx in (0, 8):
        fill_rect(d, x + xx, y, 1, 16, "#1b2128")

    # 16: First Door threshold pale stone
    x, y = txy(16)
    fill_rect(d, x, y, 16, 16, "#2c2f3e")
    fill_rect(d, x + 2, y + 2, 12, 12, "#35394a")

    # --- ROW 1: Walls & Doors (IDs 17..32) ---
    # 17: Apartment wall
    x, y = txy(17)
    fill_rect(d, x, y, 16, 16, "#252936")
    fill_rect(d, x, y, 16, 3, "#1a1d27")
    fill_rect(d, x, y + 13, 16, 3, "#3c3733")

    # 18: Shoji / childhood wall
    x, y = txy(18)
    fill_rect(d, x, y, 16, 16, "#c4baa4")
    fill_rect(d, x, y, 16, 2, "#594a3a")
    fill_rect(d, x, y + 14, 16, 2, "#594a3a")
    fill_rect(d, x + 7, y + 2, 2, 12, "#73614d")
    fill_rect(d, x, y + 7, 16, 2, "#73614d")

    # 19: Nexus dark wall
    x, y = txy(19)
    fill_rect(d, x, y, 16, 16, "#151824")
    fill_rect(d, x, y + 13, 16, 3, "#252a3c")

    # 20: Standard dream doorway (warm wood frame)
    x, y = txy(20)
    fill_rect(d, x, y, 16, 16, "#151824")
    fill_rect(d, x + 2, y + 1, 12, 15, "#5d4c3e")
    fill_rect(d, x + 4, y + 3, 8, 13, "#2b2421")
    fill_rect(d, x + 10, y + 9, 1, 2, "#d8a866")

    # 21: Locked farewell room door (heavy dark slate + pale seal)
    x, y = txy(21)
    fill_rect(d, x, y, 16, 16, "#2d303a")
    fill_rect(d, x + 2, y + 1, 12, 15, "#1d2028")
    fill_rect(d, x + 4, y + 3, 8, 13, "#272b35")
    fill_rect(d, x + 6, y + 7, 4, 4, "#c9c4b8")
    fill_rect(d, x + 7, y + 8, 2, 2, "#464a56")

    # 22: First Door (tall luminous threshold door)
    x, y = txy(22)
    fill_rect(d, x, y, 16, 16, "#141724")
    fill_rect(d, x + 2, y + 1, 12, 15, "#877c6e")
    fill_rect(d, x + 4, y + 3, 8, 13, "#dfd6c3")
    fill_rect(d, x + 5, y + 4, 6, 11, "#f2ebd9")

    # 23: Adolescent wall (cool plaster + bulletin edge)
    x, y = txy(23)
    fill_rect(d, x, y, 16, 16, "#2c3444")
    fill_rect(d, x, y, 16, 3, "#1d2330")
    fill_rect(d, x, y + 13, 16, 3, "#434c5e")

    # 24: Exam ranking bulletin board wall
    x, y = txy(24)
    fill_rect(d, x, y, 16, 16, "#2c3444")
    fill_rect(d, x + 1, y + 2, 14, 11, "#cfd4dc")
    for ry in (4, 6, 8, 10):
        fill_rect(d, x + 3, y + ry, 10, 1, "#5c6473")
    fill_rect(d, x + 3, y + 8, 6, 1, "#a94d54")

    # 25: Ruin doorway (cracked faded frame)
    x, y = txy(25)
    fill_rect(d, x, y, 16, 16, "#151824")
    fill_rect(d, x + 2, y + 1, 12, 15, "#4c4f5a")
    fill_rect(d, x + 4, y + 3, 8, 13, "#1e2029")
    fill_rect(d, x + 5, y + 6, 2, 1, "#6c707e")

    # 26: Dark hedge / summer tree border
    x, y = txy(26)
    fill_rect(d, x, y, 16, 16, "#17251d")
    fill_rect(d, x + 1, y + 1, 14, 12, "#22382b")
    fill_rect(d, x + 3, y + 2, 10, 6, "#2e4b39")

    # 27: Rooftop wire fence railing (shows dusk sky behind!)
    x, y = txy(27)
    fill_rect(d, x, y, 16, 16, "#464d68")
    fill_rect(d, x, y + 8, 16, 8, "#6b5f6c")
    fill_rect(d, x, y + 2, 16, 1, "#272b38")
    fill_rect(d, x, y + 13, 16, 3, "#3c404c")
    for xx in (0, 5, 10, 15):
        fill_rect(d, x + xx, y + 2, 1, 11, "#353948")

    # 28: Crayon wall (brick-like dusk wall)
    x, y = txy(28)
    fill_rect(d, x, y, 16, 16, "#3a3442")
    fill_rect(d, x, y + 14, 16, 2, "#292430")
    fill_rect(d, x + 2, y + 5, 5, 4, "#4b4354")
    fill_rect(d, x + 9, y + 6, 5, 4, "#4b4354")

    # 29: Apartment night window (winter sky + faint light)
    x, y = txy(29)
    fill_rect(d, x, y, 16, 16, "#252936")
    fill_rect(d, x + 2, y + 2, 12, 11, "#1a2438")
    fill_rect(d, x + 3, y + 3, 10, 9, "#2d3f59")
    fill_rect(d, x + 7, y + 2, 2, 11, "#4e5566")
    fill_rect(d, x + 2, y + 7, 12, 1, "#4e5566")

    # 30: Glowing hallway crack door (Adolescent bedroom)
    x, y = txy(30)
    fill_rect(d, x, y, 16, 16, "#2c3444")
    fill_rect(d, x + 2, y + 1, 12, 15, "#3f4656")
    fill_rect(d, x + 4, y + 3, 8, 12, "#272c38")
    fill_rect(d, x + 3, y + 14, 10, 2, "#e5d5a8")

    # 31: Rain veranda roof edge
    x, y = txy(31)
    fill_rect(d, x, y, 16, 16, "#1f2a35")
    fill_rect(d, x, y + 12, 16, 4, "#3b4c5e")

    # 32: Ruin cracked wall
    x, y = txy(32)
    fill_rect(d, x, y, 16, 16, "#23262f")
    fill_rect(d, x + 5, y + 3, 1, 5, "#15171e")
    fill_rect(d, x + 6, y + 7, 2, 4, "#15171e")

    # --- ROW 2: Furniture & Story Props (IDs 33..48) ---
    # 33: Bed / Futon head (1K & Childhood)
    x, y = txy(33)
    fill_rect(d, x + 1, y + 1, 14, 15, "#463f39")
    fill_rect(d, x + 2, y + 2, 12, 14, "#cfd2d8")
    fill_rect(d, x + 4, y + 3, 8, 5, "#ebe6da")

    # 34: Bed / Futon blanket bottom
    x, y = txy(34)
    fill_rect(d, x + 1, y, 14, 15, "#463f39")
    fill_rect(d, x + 2, y, 12, 13, "#4e5d73")
    fill_rect(d, x + 2, y, 12, 3, "#6c7d96")

    # 35: Desk with diary / papers
    x, y = txy(35)
    fill_rect(d, x + 1, y + 2, 14, 11, "#665647")
    fill_rect(d, x + 2, y + 3, 12, 7, "#7d6a58")
    fill_rect(d, x + 4, y + 4, 5, 5, "#e5dfd2")
    fill_rect(d, x + 10, y + 5, 3, 3, "#d8a866")
    fill_rect(d, x + 2, y + 13, 2, 3, "#463c33")
    fill_rect(d, x + 12, y + 13, 2, 3, "#463c33")

    # 36: Nightstand with muted face-down phone
    x, y = txy(36)
    fill_rect(d, x + 2, y + 4, 12, 11, "#4e443c")
    fill_rect(d, x + 3, y + 5, 10, 6, "#63574d")
    fill_rect(d, x + 6, y + 6, 4, 3, "#1b212e")
    fill_rect(d, x + 7, y + 7, 2, 1, "#7996b8")

    # 37: Yellowing pothos plant on stand
    x, y = txy(37)
    fill_rect(d, x + 5, y + 10, 6, 5, "#8a5a44")
    fill_rect(d, x + 4, y + 9, 8, 2, "#a36d53")
    fill_rect(d, x + 5, y + 4, 3, 5, "#5c7a4e")
    fill_rect(d, x + 8, y + 5, 3, 4, "#9c8d4a")
    fill_rect(d, x + 3, y + 6, 3, 3, "#6d8c5a")

    # 38: Neatly paired black shoes (outside farewell room, with crisp dark-leather highlight)
    x, y = txy(38)
    fill_rect(d, x + 2, y + 5, 3, 7, "#161822")
    fill_rect(d, x + 3, y + 6, 1, 2, "#464d63")
    fill_rect(d, x + 6, y + 5, 3, 7, "#161822")
    fill_rect(d, x + 7, y + 6, 1, 2, "#464d63")
    fill_rect(d, x + 11, y + 6, 3, 6, "#1f2230")
    fill_rect(d, x + 12, y + 7, 1, 2, "#4e556b")

    # 39: White chrysanthemum vase (funeral veranda)
    x, y = txy(39)
    fill_rect(d, x + 6, y + 9, 4, 6, "#858a96")
    fill_rect(d, x + 5, y + 5, 6, 4, "#e8e5dc")
    fill_rect(d, x + 7, y + 3, 2, 2, "#f5f3ec")
    fill_rect(d, x + 6, y + 6, 1, 1, "#c9c4b0")
    fill_rect(d, x + 9, y + 6, 1, 1, "#c9c4b0")

    # 40: Bench (childhood veranda / courtyard)
    x, y = txy(40)
    fill_rect(d, x + 1, y + 5, 14, 5, "#78634e")
    fill_rect(d, x + 1, y + 5, 14, 1, "#947b62")
    fill_rect(d, x + 2, y + 10, 2, 4, "#4d3f32")
    fill_rect(d, x + 12, y + 10, 2, 4, "#4d3f32")

    # 41: Cluttered study desk (Adolescent bedroom — stacked exam papers & Father's note)
    x, y = txy(41)
    fill_rect(d, x + 1, y + 2, 14, 11, "#4e5666")
    fill_rect(d, x + 2, y + 3, 12, 7, "#626b7d")
    fill_rect(d, x + 2, y + 2, 5, 6, "#dde1e8")
    fill_rect(d, x + 9, y + 4, 4, 4, "#f0df9c")  # Father's warm paper note
    fill_rect(d, x + 2, y + 13, 2, 3, "#363c47")
    fill_rect(d, x + 12, y + 13, 2, 3, "#363c47")

    # 42: Birthday small table (for Paper Crown)
    x, y = txy(42)
    fill_rect(d, x + 2, y + 4, 12, 9, "#a89882")
    fill_rect(d, x + 3, y + 5, 10, 6, "#dfd5c3")
    fill_rect(d, x + 3, y + 13, 2, 2, "#665848")
    fill_rect(d, x + 11, y + 13, 2, 2, "#665848")

    # 43: Ruin relic pedestal / fallen spot (unattainable faded relic)
    x, y = txy(43)
    fill_rect(d, x + 3, y + 6, 10, 7, "#3a3e48")
    fill_rect(d, x + 4, y + 7, 8, 5, "#4c505c")

    # 44: Empty glass jars (Firefly Jar ruin)
    x, y = txy(44)
    fill_rect(d, x + 4, y + 6, 4, 6, "#556470")
    fill_rect(d, x + 5, y + 7, 2, 4, "#273038")
    fill_rect(d, x + 10, y + 8, 4, 5, "#4a5661")

    # 45: Unspooled tape ribbon on floor (Mother's Tape ruin)
    x, y = txy(45)
    fill_rect(d, x + 2, y + 7, 5, 4, "#595550")
    fill_rect(d, x + 7, y + 9, 6, 1, "#2a2726")
    fill_rect(d, x + 9, y + 11, 5, 1, "#2a2726")

    # 46: Faded chalk drawing on ruin ground (Crayon ruin)
    x, y = txy(46)
    fill_rect(d, x + 3, y + 4, 8, 1, "#695557")
    fill_rect(d, x + 3, y + 4, 1, 7, "#695557")
    fill_rect(d, x + 10, y + 4, 1, 7, "#695557")
    fill_rect(d, x + 3, y + 10, 8, 1, "#546370")

    # 47: Folded tattered paper crown on floor (Paper Crown ruin)
    x, y = txy(47)
    fill_rect(d, x + 4, y + 8, 8, 4, "#7d725b")
    fill_rect(d, x + 5, y + 7, 2, 2, "#8f836a")
    fill_rect(d, x + 9, y + 7, 2, 2, "#8f836a")

    # 48: Half-earphone resting on rooftop bench/railing
    x, y = txy(48)
    fill_rect(d, x + 2, y + 5, 12, 6, "#666b78")
    fill_rect(d, x + 6, y + 6, 3, 2, "#eceae4")
    fill_rect(d, x + 8, y + 8, 3, 1, "#d0cec8")

    # --- ROW 3: Extra Storytelling & Lens-Revealed Props (IDs 49..52) ---
    # 49: Wall calendar (12月26日) on apartment wall
    x, y = txy(49)
    fill_rect(d, x, y, 16, 16, "#252936")
    fill_rect(d, x, y, 16, 3, "#1a1d27")
    fill_rect(d, x, y + 13, 16, 3, "#3c3733")
    fill_rect(d, x + 4, y + 4, 8, 8, "#e5dfd2")
    fill_rect(d, x + 4, y + 4, 8, 2, "#b85a5a")
    fill_rect(d, x + 6, y + 8, 4, 2, "#3a3d4a")

    # 50: Hidden crayon doodle (little house & sun — revealed by Crayon lens!)
    x, y = txy(50)
    fill_rect(d, x + 4, y + 7, 8, 6, "#c86b5e")
    fill_rect(d, x + 5, y + 8, 6, 4, "#e5dfd2")
    fill_rect(d, x + 7, y + 10, 2, 2, "#6c8fae")
    fill_rect(d, x + 11, y + 3, 3, 3, "#f4e898")

    # 51: Wooden veranda railing
    x, y = txy(51)
    fill_rect(d, x, y + 3, 16, 2, "#78634e")
    fill_rect(d, x, y + 10, 16, 2, "#594a3a")
    fill_rect(d, x + 3, y + 4, 2, 11, "#665442")
    fill_rect(d, x + 11, y + 4, 2, 11, "#665442")

    # 52: Torn umbrella frame left on wet ruin veranda (Umbrella ruin)
    x, y = txy(52)
    fill_rect(d, x + 3, y + 7, 10, 2, "#4d5966")
    fill_rect(d, x + 4, y + 9, 8, 2, "#35404d")
    fill_rect(d, x + 7, y + 5, 2, 8, "#5c5045")

    return atlas


def build_all():
    child = make_mutsuki_sheet("#b86b5e", "#874a42", "#433d4b", "#e5dfd2", "child")
    teen = make_mutsuki_sheet("#2e3a54", "#1f273a", "#242c40", "#e5dfd2", "teen")
    adult = make_mutsuki_sheet("#434b5c", "#2e3442", "#262b36", "#b9b2a4", "adult")
    npcs = make_npc_sheet()
    items = make_items_sheet()
    tiles = make_tileset()

    child.save(os.path.join(SPRITE_DIR, "mutsuki_child.png"))
    teen.save(os.path.join(SPRITE_DIR, "mutsuki_teen.png"))
    adult.save(os.path.join(SPRITE_DIR, "mutsuki_adult.png"))
    npcs.save(os.path.join(SPRITE_DIR, "npcs.png"))
    items.save(os.path.join(SPRITE_DIR, "items.png"))
    tiles.save(os.path.join(TILE_DIR, "tileset.png"))

    # Also build a 3x zoomed contact sheet in scratch/ for visual inspection.
    scratch_dir = (
        "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/"
        "6038badf-b293-4edc-8134-bac71b913f94/scratch"
    )
    os.makedirs(scratch_dir, exist_ok=True)
    preview = Image.new("RGBA", (820, 460), hex_rgba("#141722"))
    draw = ImageDraw.Draw(preview)

    def paste_scaled(src, x, y, scale=3):
        scaled = src.resize((src.width * scale, src.height * scale), Image.NEAREST)
        preview.paste(scaled, (x, y), scaled)

    paste_scaled(child, 16, 16, 2)
    paste_scaled(teen, 130, 16, 2)
    paste_scaled(adult, 244, 16, 2)
    paste_scaled(npcs, 370, 16, 3)
    paste_scaled(items, 370, 180, 3)
    paste_scaled(tiles, 16, 270, 3)
    draw.rectangle([15, 269, 16 + 256 * 3, 270 + 64 * 3], outline=hex_rgba("#464b64"))

    out_preview = os.path.join(scratch_dir, "asset_contact_sheet.png")
    preview.save(out_preview)
    print("Built all pixel assets cleanly. Contact sheet:", out_preview)


if __name__ == "__main__":
    build_all()
