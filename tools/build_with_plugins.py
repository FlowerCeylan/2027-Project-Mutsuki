#!/usr/bin/env python3
"""
Repeatable third-party plugin asset pipeline for Project Mutsuki (《睦月》).
Uses:
  - pixelwright (.dev-tools/pixelwright): true-grid pixelize, palette lock, drop shadow
  - nb3-pixel-craft (.dev-tools/nb3-pixel-craft): auto-mirror 4-direction sheet assembly principles
  - PixelOE (.dev-tools/PixelOE): contrast-aware outline expansion for crisp 96x96 dialogue portraits

Run via:
  .venv-art/bin/python tools/build_with_plugins.py --concept <concept_jpg> --child-portrait <jpg> --teen-portrait <jpg> --adult-portrait <jpg>
"""
import argparse
import os
import subprocess
import numpy as np
from PIL import Image, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PXW = os.path.join(ROOT, ".dev-tools", "pixelwright", "skills", "pixelwright", "scripts", "pxw.py")
PYTHON = os.path.join(ROOT, ".venv-art", "bin", "python")


def key_bg(crop, bg_rgb, thr=34):
    br, bg, bb = bg_rgb
    c = crop.convert("RGBA").copy()
    px = c.load()
    for y in range(c.height):
        for x in range(c.width):
            r, g, b, _a = px[x, y]
            if abs(r - br) + abs(g - bg) + abs(b - bb) < thr:
                px[x, y] = (0, 0, 0, 0)
    return c


def make_cell(pi):
    cell = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
    cell.alpha_composite(pi, ((24 - pi.width) // 2, 31 - pi.height))
    return cell


def make_walk_frame(idle_cell, step_dir):
    """Crisp RPG Maker 2003 1px bob + subtle lower-leg stride without slicing the skirt hem."""
    out = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
    upper = idle_cell.crop((0, 0, 24, 26))
    out.alpha_composite(upper, (0, 1))
    left_leg = idle_cell.crop((0, 26, 12, 32))
    right_leg = idle_cell.crop((12, 26, 24, 32))
    if step_dir == 1:
        out.alpha_composite(left_leg, (0, 25))
        out.alpha_composite(right_leg, (12, 26))
    else:
        out.alpha_composite(left_leg, (0, 26))
        out.alpha_composite(right_leg, (12, 25))
    return out


def make_sit_frame(idle_cell):
    """Compact seated frame: head & torso lowered 4px, knees tucked cleanly inside y=24..31."""
    out = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
    upper = idle_cell.crop((0, 0, 24, 23))
    out.alpha_composite(upper, (0, 4))
    skirt = idle_cell.crop((0, 22, 24, 27))
    out.alpha_composite(skirt, (0, 24))
    shoes = idle_cell.crop((0, 28, 24, 32))
    out.alpha_composite(shoes, (0, 27))
    return out


def build_sprites_from_concept(concept_path):
    im = Image.open(concept_path).convert("RGBA")
    w, h = im.size
    bg_rgb = im.getpixel((10, 10))[:3]

    stages = {
        "child": {
            "height": 27,
            "colors": 14,
            "mirror_from": "left",
            "boxes": {
                "front": (int(w * 0.04), int(h * 0.28), int(w * 0.16), int(h * 0.57)),
                "back":  (int(w * 0.18), int(h * 0.28), int(w * 0.30), int(h * 0.57)),
                "left":  (int(w * 0.04), int(h * 0.63), int(w * 0.16), int(h * 0.93)),
                "right": (int(w * 0.18), int(h * 0.63), int(w * 0.30), int(h * 0.93)),
            },
        },
        "teen": {
            "height": 29,
            "colors": 14,
            "mirror_from": "left",
            "boxes": {
                "front": (int(w * 0.37), int(h * 0.27), int(w * 0.49), int(h * 0.58)),
                "back":  (int(w * 0.51), int(h * 0.27), int(w * 0.63), int(h * 0.58)),
                "left":  (int(w * 0.37), int(h * 0.63), int(w * 0.49), int(h * 0.93)),
                "right": (int(w * 0.51), int(h * 0.63), int(w * 0.63), int(h * 0.93)),
            },
        },
        "adult": {
            "height": 30,
            "colors": 14,
            "mirror_from": "right",
            "boxes": {
                "front": (int(w * 0.70), int(h * 0.27), int(w * 0.81), int(h * 0.58)),
                "back":  (int(w * 0.84), int(h * 0.27), int(w * 0.96), int(h * 0.58)),
                "left":  (int(w * 0.70), int(h * 0.63), int(w * 0.81), int(h * 0.93)),
                "right": (int(w * 0.84), int(h * 0.63), int(w * 0.96), int(h * 0.93)),
            },
        },
    }

    py_bin = PYTHON if os.path.exists(PYTHON) else "python3"
    out_sheets = []
    for stage_name, cfg in stages.items():
        cur_path = os.path.join(ROOT, "assets", "sprites", f"mutsuki_{stage_name}.png")
        existing_pillow = Image.open(cur_path).convert("RGBA").crop((48, 128, 72, 160))
        tmp_dir = f"/tmp/mutsuki_pxw_{stage_name}"
        os.makedirs(tmp_dir, exist_ok=True)
        views = {}
        for vname, box in cfg["boxes"].items():
            crop = key_bg(im.crop(box), bg_rgb)
            raw_p = f"{tmp_dir}/{vname}_raw.png"
            out_p = f"{tmp_dir}/{vname}_px.png"
            crop.save(raw_p)
            subprocess.run([
                py_bin, PXW, "pixelize", raw_p, out_p,
                "--height", str(cfg["height"]),
                "--colours", str(cfg["colors"]),
            ], check=True)
            views[vname] = Image.open(out_p).convert("RGBA")

        front_cell = make_cell(views["front"])
        back_cell = make_cell(views["back"])
        if cfg["mirror_from"] == "right":
            right_cell = make_cell(views["right"])
            left_cell = make_cell(ImageOps.mirror(views["right"]))
        else:
            left_cell = make_cell(views["left"])
            right_cell = make_cell(ImageOps.mirror(views["left"]))

        sheet = Image.new("RGBA", (72, 160), (0, 0, 0, 0))
        for r_idx, cell in enumerate((front_cell, back_cell, left_cell, right_cell)):
            y = r_idx * 32
            sheet.alpha_composite(cell, (0, y))
            sheet.alpha_composite(make_walk_frame(cell, 1), (24, y))
            sheet.alpha_composite(make_walk_frame(cell, 2), (48, y))
        sheet.alpha_composite(make_sit_frame(front_cell), (0, 128))
        sheet.alpha_composite(front_cell, (24, 128))
        sheet.alpha_composite(existing_pillow, (48, 128))

        sheet.save(cur_path)
        print(f"Wrote {cur_path}")
        out_sheets.append(sheet)

    # Generate grounded drop shadow using pixelwright
    idle_p = "/tmp/mutsuki_pxw_shadow_src.png"
    shadow_out = "/tmp/mutsuki_pxw_shadow_out"
    os.makedirs(shadow_out, exist_ok=True)
    out_sheets[2].crop((0, 0, 24, 32)).save(idle_p)
    subprocess.run([py_bin, PXW, "shadow", idle_p, shadow_out], check=True)
    sh_src = os.path.join(shadow_out, "mutsuki_pxw_shadow_src_shadow.png")
    sh_dst = os.path.join(ROOT, "assets", "sprites", "shadow_mutsuki.png")
    Image.open(sh_src).save(sh_dst)
    print(f"Wrote {sh_dst}")
    return out_sheets


def build_portraits_with_pixeloe(portrait_map):
    import torch
    from pixeloe.torch.pixelize import pixelize

    out_dir = os.path.join(ROOT, "assets", "portraits")
    os.makedirs(out_dir, exist_ok=True)
    for name, src_path in portrait_map.items():
        if not src_path:
            continue
        im = Image.open(src_path).convert("RGB")
        w, h = im.size
        crop = im.crop((int(w * 0.08), int(h * 0.04), int(w * 0.92), int(h * 0.88))).resize((384, 384), Image.LANCZOS)
        arr = np.asarray(crop, dtype=np.float32) / 255.0
        t = torch.from_numpy(arr).permute(2, 0, 1).unsqueeze(0)
        out_t = pixelize(t, pixel_size=4, thickness=2, no_post_upscale=True)
        out_arr = (out_t.squeeze(0).permute(1, 2, 0).clamp(0, 1).cpu().numpy() * 255.0 + 0.5).astype(np.uint8)
        out_im = Image.fromarray(out_arr, "RGB")
        out_q = out_im.quantize(colors=28, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
        out_path = os.path.join(out_dir, f"{name}.png")
        out_q.save(out_path)
        print(f"Wrote {out_path} ({out_q.size[0]}x{out_q.size[1]})")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--concept", required=True)
    ap.add_argument("--child-portrait")
    ap.add_argument("--teen-portrait")
    ap.add_argument("--adult-portrait")
    args = ap.parse_args()
    build_sprites_from_concept(args.concept)
    if args.child_portrait or args.teen_portrait or args.adult_portrait:
        build_portraits_with_pixeloe({
            "mutsuki_child": args.child_portrait,
            "mutsuki_teen": args.teen_portrait,
            "mutsuki_adult": args.adult_portrait,
        })
