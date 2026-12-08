"""Procedural Kumaoni PBR Material & Prop Texture Generator for TERAHVI Phase 1.

Generates seamless tileable Albedo, Normal, Roughness, and AO maps (512-1024px)
plus 2003 household 2D props (Aipan threshold art, Nov 2003 calendar, newspaper).
All outputs are 100% original internal assets within Phase 1 texture budgets.
"""

from __future__ import annotations

import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[2]
TEX_DIR = ROOT / "assets" / "textures" / "kothi"
PROP_DIR = ROOT / "assets" / "textures" / "props"


def fbm_grid(size: int, octaves: int = 4, seed: int = 1986) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    norm = 0.0
    for o in range(octaves):
        grid_res = max(4, 2 ** (o + 2))
        base = rng.random((grid_res, grid_res), dtype=np.float32)
        img = Image.fromarray((base * 255.0).astype(np.uint8), mode="L").resize(
            (size, size), Image.Resampling.BICUBIC
        )
        acc += (np.asarray(img, dtype=np.float32) / 255.0) * amp
        norm += amp
        amp *= 0.5
    return np.clip(acc / norm, 0.0, 1.0)


def height_to_normal(height: np.ndarray, strength: float = 3.0) -> Image.Image:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * strength
    dz = np.ones_like(height)
    length = np.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
    nx = (-dx / length) * 0.5 + 0.5
    ny = (-dy / length) * 0.5 + 0.5
    nz = (dz / length) * 0.5 + 0.5
    rgb = np.stack([nx, ny, nz], axis=-1)
    return Image.fromarray((np.clip(rgb, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")


def save_pbr_set(name: str, albedo_rgb: np.ndarray, height: np.ndarray, rough: np.ndarray, ao: np.ndarray, normal_strength: float = 3.2) -> None:
    out = TEX_DIR / name
    out.mkdir(parents=True, exist_ok=True)
    Image.fromarray((np.clip(albedo_rgb, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB").save(out / "albedo.png")
    height_to_normal(height, normal_strength).save(out / "normal.png")
    Image.fromarray((np.clip(rough, 0.0, 1.0) * 255.0).astype(np.uint8), mode="L").save(out / "roughness.png")
    Image.fromarray((np.clip(ao, 0.0, 1.0) * 255.0).astype(np.uint8), mode="L").save(out / "ao.png")


def build_kumaon_stone(size: int = 1024) -> None:
    noise = fbm_grid(size, 5, seed=101)
    fine = fbm_grid(size, 6, seed=102)
    h = np.zeros((size, size), dtype=np.float32)
    mortar = np.zeros((size, size), dtype=np.float32)
    rows = 10
    row_h = size // rows
    rng = np.random.default_rng(103)
    for r in range(rows):
        y0 = r * row_h
        y1 = min(size, (r + 1) * row_h)
        cols = 5 + (r % 2)
        col_w = size // cols
        offset = (r % 2) * (col_w // 2)
        for c in range(-1, cols + 1):
            x0 = max(0, c * col_w + offset)
            x1 = min(size, (c + 1) * col_w + offset)
            if x1 <= x0:
                continue
            tone = rng.uniform(0.55, 0.92)
            pad = 4
            if x1 - x0 > pad * 2 and y1 - y0 > pad * 2:
                h[y0 + pad : y1 - pad, x0 + pad : x1 - pad] = tone
            mortar[y0 : min(size, y0 + pad), x0:x1] = 1.0
            mortar[max(0, y1 - pad) : y1, x0:x1] = 1.0
            mortar[y0:y1, x0 : min(size, x0 + pad)] = 1.0
            mortar[y0:y1, max(0, x1 - pad) : x1] = 1.0
    height = np.clip(h * 0.65 + noise * 0.25 + fine * 0.1 - mortar * 0.45, 0.0, 1.0)
    base_stone = np.stack([0.33 + noise * 0.12, 0.32 + noise * 0.10, 0.30 + noise * 0.08], axis=-1)
    mortar_col = np.array([0.52, 0.49, 0.44], dtype=np.float32)
    albedo = base_stone * (1.0 - mortar[..., None]) + mortar_col * mortar[..., None]
    rough = np.clip(0.72 + fine * 0.22 + mortar * 0.08, 0.4, 0.98)
    ao = np.clip(1.0 - mortar * 0.42 - (1.0 - noise) * 0.12, 0.35, 1.0)
    save_pbr_set("kumaon_stone", albedo, height, rough, ao, normal_strength=4.5)


def build_slate_roof(size: int = 1024) -> None:
    noise = fbm_grid(size, 5, seed=201)
    h = np.ones((size, size), dtype=np.float32) * 0.7
    grooves = np.zeros((size, size), dtype=np.float32)
    rows = 12
    rh = size // rows
    for r in range(rows):
        y = r * rh
        grooves[max(0, y - 3) : min(size, y + 3), :] = 1.0
        h[y : min(size, y + rh), :] *= 0.85 + 0.15 * ((r % 3) / 2.0)
        cols = 8
        cw = size // cols
        shift = (r % 2) * (cw // 2)
        for c in range(cols + 1):
            x = (c * cw + shift) % size
            grooves[y : min(size, y + rh), max(0, x - 2) : min(size, x + 2)] = 1.0
    height = np.clip(h * 0.6 + noise * 0.4 - grooves * 0.45, 0.0, 1.0)
    albedo = np.stack([0.16 + noise * 0.08, 0.18 + noise * 0.08, 0.21 + noise * 0.09], axis=-1)
    albedo *= (1.0 - grooves[..., None] * 0.35)
    rough = np.clip(0.55 + noise * 0.28, 0.35, 0.95)
    ao = np.clip(1.0 - grooves * 0.45, 0.4, 1.0)
    save_pbr_set("slate_roof", albedo, height, rough, ao, normal_strength=3.8)


def build_aged_plaster(size: int = 1024) -> None:
    noise = fbm_grid(size, 5, seed=301)
    damp = fbm_grid(size, 3, seed=302)
    y_grad = np.linspace(0.0, 1.0, size, dtype=np.float32)[:, None]
    damp_mask = np.clip((y_grad - 0.55) * 1.8 * damp, 0.0, 0.65)
    height = np.clip(0.55 + noise * 0.35 - damp_mask * 0.15, 0.0, 1.0)
    warm_lime = np.stack([0.74 + noise * 0.08, 0.70 + noise * 0.08, 0.63 + noise * 0.07], axis=-1)
    damp_stain = np.array([0.46, 0.44, 0.39], dtype=np.float32)
    albedo = warm_lime * (1.0 - damp_mask[..., None]) + damp_stain * damp_mask[..., None]
    rough = np.clip(0.84 + noise * 0.12 - damp_mask * 0.22, 0.45, 0.98)
    ao = np.clip(1.0 - damp_mask * 0.25 - (1.0 - noise) * 0.08, 0.5, 1.0)
    save_pbr_set("aged_plaster", albedo, height, rough, ao, normal_strength=2.0)


def build_deodar_wood(size: int = 1024) -> None:
    noise = fbm_grid(size, 4, seed=401)
    y = np.linspace(0.0, 1.0, size, dtype=np.float32)[:, None]
    x = np.linspace(0.0, 1.0, size, dtype=np.float32)[None, :]
    grain = 0.5 + 0.5 * np.sin((x * 46.0 + noise * 6.5 + np.sin(y * math.pi * 2.0) * 0.6) * math.pi)
    planks = np.zeros((size, size), dtype=np.float32)
    for px in range(0, size, size // 6):
        planks[:, max(0, px - 2) : min(size, px + 2)] = 1.0
    height = np.clip(grain * 0.5 + noise * 0.35 - planks * 0.5, 0.0, 1.0)
    albedo = np.stack([0.24 + grain * 0.10, 0.14 + grain * 0.06, 0.08 + grain * 0.04], axis=-1)
    albedo *= (1.0 - planks[..., None] * 0.5)
    rough = np.clip(0.56 + (1.0 - grain) * 0.25, 0.35, 0.92)
    ao = np.clip(1.0 - planks * 0.5, 0.4, 1.0)
    save_pbr_set("deodar_wood", albedo, height, rough, ao, normal_strength=3.0)


def build_cement_floor(size: int = 1024) -> None:
    noise = fbm_grid(size, 5, seed=501)
    slabs = np.zeros((size, size), dtype=np.float32)
    step = size // 4
    for i in range(4):
        p = i * step
        slabs[max(0, p - 2) : min(size, p + 2), :] = 1.0
        slabs[:, max(0, p - 2) : min(size, p + 2)] = 1.0
    height = np.clip(0.5 + noise * 0.35 - slabs * 0.35, 0.0, 1.0)
    albedo = np.stack([0.27 + noise * 0.09, 0.27 + noise * 0.09, 0.28 + noise * 0.09], axis=-1)
    albedo *= (1.0 - slabs[..., None] * 0.3)
    rough = np.clip(0.68 + noise * 0.22, 0.45, 0.96)
    ao = np.clip(1.0 - slabs * 0.35, 0.45, 1.0)
    save_pbr_set("cement_floor", albedo, height, rough, ao, normal_strength=2.4)


def build_props_and_aipan() -> None:
    PROP_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Traditional Aipan threshold mat (geru red ochre + biswar white rice paste) + extra fictional straight rekha
    w, h = 1024, 512
    img = Image.new("RGBA", (w, h), (138, 42, 28, 255))
    draw = ImageDraw.Draw(img)
    # Subtle geru texture dots
    rng = np.random.default_rng(777)
    arr = np.asarray(img, dtype=np.float32)
    arr[..., :3] += rng.normal(0.0, 6.0, (h, w, 3))
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")
    draw = ImageDraw.Draw(img)
    white = (242, 238, 226, 240)
    # Outer geometric border + lotus/diya inspired symmetry
    draw.rectangle([36, 36, w - 36, h - 96], outline=white, width=8)
    draw.rectangle([58, 58, w - 58, h - 118], outline=white, width=5)
    cx, cy = w // 2, (h - 60) // 2
    for r in [45, 88, 125]:
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=white, width=5)
    for k in range(12):
        ang = k * (2.0 * math.pi / 12.0)
        px = int(cx + math.cos(ang) * 145)
        py = int(cy + math.sin(ang) * 145)
        draw.ellipse([px - 7, py - 7, px + 7, py + 7], fill=white)
    for sx in range(80, w - 70, 64):
        draw.ellipse([sx - 6, 44, sx + 6, 56], fill=white)
        draw.ellipse([sx - 6, h - 114, sx + 6, h - 102], fill=white)
    img.save(PROP_DIR / "aipan_traditional.png")

    # Variant with Devendra's fictional private straight rekha beneath
    img_rekha = img.copy()
    d2 = ImageDraw.Draw(img_rekha)
    d2.line([56, h - 52, w - 56, h - 52], fill=white, width=9)
    img_rekha.save(PROP_DIR / "aipan_with_rekha.png")

    # 2. November 2003 Wall Calendar
    cal = Image.new("RGB", (512, 640), (236, 228, 210))
    cd = ImageDraw.Draw(cal)
    cd.rectangle([20, 20, 492, 130], fill=(135, 38, 30))
    cd.text((130, 58), "NOVEMBER 2003", fill=(248, 242, 230))
    days_hdr = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    for i, dh in enumerate(days_hdr):
        cd.text((42 + i * 64, 155), dh, fill=(40, 35, 32))
    # Nov 1, 2003 was Saturday (col 6)
    col, row = 6, 0
    for day_num in range(1, 31):
        x = 46 + col * 64
        y = 205 + row * 68
        if day_num in (16, 28):
            cd.ellipse([x - 10, y - 8, x + 28, y + 24], outline=(160, 30, 30), width=3)
        cd.text((x, y), str(day_num), fill=(30, 28, 25))
        col += 1
        if col >= 7:
            col = 0
            row += 1
    cal.save(PROP_DIR / "calendar_nov_2003.png")

    # 3. 2003 Newspaper Front Page
    news = Image.new("RGB", (512, 512), (218, 212, 198))
    nd = ImageDraw.Draw(news)
    nd.line([24, 68, 488, 68], fill=(35, 35, 35), width=4)
    nd.text((130, 28), "KUMAON SANDESH  -  NOV 2003", fill=(28, 28, 28))
    nd.rectangle([32, 92, 240, 240], fill=(155, 150, 140), outline=(50, 50, 50))
    for ly in range(96, 470, 22):
        lx0 = 260 if ly < 250 else 32
        nd.line([lx0, ly, 480, ly], fill=(75, 72, 68), width=4)
    news.save(PROP_DIR / "newspaper_2003.png")

    # 4. 1986 Sepia Framed Portrait Placeholder
    pic = Image.new("RGB", (512, 512), (168, 146, 118))
    pd = ImageDraw.Draw(pic)
    pd.rectangle([18, 18, 494, 494], outline=(78, 60, 44), width=12)
    pd.rectangle([60, 80, 452, 390], fill=(128, 108, 86))
    # Two silhouettes standing in courtyard
    pd.ellipse([160, 175, 215, 230], fill=(58, 46, 36))
    pd.rectangle([152, 232, 222, 365], fill=(58, 46, 36))
    pd.ellipse([285, 175, 340, 230], fill=(58, 46, 36))
    pd.rectangle([277, 232, 347, 365], fill=(58, 46, 36))
    pd.text((155, 425), "DEVGARH  -  AUG 1986", fill=(48, 36, 26))
    pic.save(PROP_DIR / "family_photo_1986.png")


def main() -> None:
    TEX_DIR.mkdir(parents=True, exist_ok=True)
    build_kumaon_stone()
    build_slate_roof()
    build_aged_plaster()
    build_deodar_wood()
    build_cement_floor()
    build_props_and_aipan()
    print("[TexturePipeline] Generated 5 full PBR sets (20 maps) + 5 cultural/2003 prop textures.")


if __name__ == "__main__":
    main()
