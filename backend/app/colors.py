"""Dominant / secondary colour extraction with OpenCV.

Why not Gemini for this? Colours are a deterministic measurement: OpenCV is
free, instant, reproducible, and gives exact hex values. Gemini only supplies
the human-friendly colour *name* (see GarmentAnalysis.color_name).

Pipeline: estimate the background from the image border -> mask it out ->
k-means (in Lab space) on the garment pixels -> primary + secondary colour.
"""

import cv2
import numpy as np

from .schemas import ColorInfo, ColorSwatch

# (english, arabic, hex)
NAMED_COLORS: list[tuple[str, str, str]] = [
    ("Black", "أسود", "#1A1A1A"),
    ("Charcoal", "فحمي", "#36454F"),
    ("Grey", "رمادي", "#808080"),
    ("Light Grey", "رمادي فاتح", "#C8C8C8"),
    ("White", "أبيض", "#FFFFFF"),
    ("Ivory", "عاجي", "#F3EBDD"),
    ("Beige", "بيج", "#D9C3A0"),
    ("Camel", "جملي", "#C19A6B"),
    ("Brown", "بني", "#8B5A2B"),
    ("Espresso", "بني غامق", "#3B2A20"),
    ("Navy", "كحلي", "#1F2A44"),
    ("Blue", "أزرق", "#2F5DA8"),
    ("Light Blue", "أزرق فاتح", "#9CC3E6"),
    ("Teal", "أخضر مزرق", "#1F7A7A"),
    ("Green", "أخضر", "#3E8E41"),
    ("Olive", "زيتوني", "#6B6B2F"),
    ("Sage", "أخضر هادئ", "#A3B18A"),
    ("Khaki", "كاكي", "#A89F6B"),
    ("Yellow", "أصفر", "#E8C938"),
    ("Mustard", "خردلي", "#C9A227"),
    ("Orange", "برتقالي", "#E67E22"),
    ("Red", "أحمر", "#C0392B"),
    ("Burgundy", "عنابي", "#6D1F2F"),
    ("Pink", "وردي", "#F4A6C0"),
    ("Fuchsia", "فوشيا", "#C2185B"),
    ("Purple", "بنفسجي", "#7B4B94"),
    ("Lavender", "لافندر", "#B9A7D8"),
]


def _hex_to_bgr(hex_color: str) -> tuple[int, int, int]:
    h = hex_color.lstrip("#")
    return int(h[4:6], 16), int(h[2:4], 16), int(h[0:2], 16)


def _bgr_to_hex(bgr: np.ndarray) -> str:
    b, g, r = (int(round(float(v))) for v in bgr)
    return f"#{r:02X}{g:02X}{b:02X}"


def _bgr_to_lab(bgr: tuple[float, float, float] | np.ndarray) -> np.ndarray:
    px = np.uint8([[np.clip(np.round(bgr), 0, 255)]])
    return cv2.cvtColor(px, cv2.COLOR_BGR2LAB)[0, 0].astype(np.float32)


_PALETTE_LAB = np.array([_bgr_to_lab(_hex_to_bgr(h)) for _, _, h in NAMED_COLORS])


def nearest_color_name(bgr: np.ndarray) -> tuple[str, str]:
    lab = _bgr_to_lab(bgr)
    idx = int(np.argmin(np.linalg.norm(_PALETTE_LAB - lab, axis=1)))
    return NAMED_COLORS[idx][0], NAMED_COLORS[idx][1]


def foreground_mask(bgr: np.ndarray) -> np.ndarray:
    """Boolean mask of garment pixels, assuming a fairly plain background.

    The app asks users to photograph garments on a neutral background, so the
    border of the picture is a good estimate of the background colour.
    Falls back to a central ellipse when the estimate is unusable.
    """
    h, w = bgr.shape[:2]
    lab = cv2.cvtColor(bgr, cv2.COLOR_BGR2LAB).astype(np.float32)

    t = max(2, int(min(h, w) * 0.05))
    border = np.concatenate(
        [
            lab[:t].reshape(-1, 3),
            lab[-t:].reshape(-1, 3),
            lab[:, :t].reshape(-1, 3),
            lab[:, -t:].reshape(-1, 3),
        ]
    )
    bg = np.median(border, axis=0)
    border_dist = np.linalg.norm(border - bg, axis=1)
    threshold = max(14.0, float(np.percentile(border_dist, 95)) * 1.2)

    dist = np.linalg.norm(lab - bg, axis=2)
    mask = (dist > threshold).astype(np.uint8)

    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)

    coverage = float(mask.mean())
    if coverage < 0.04 or coverage > 0.97:
        mask = np.zeros((h, w), np.uint8)
        cv2.ellipse(
            mask, (w // 2, h // 2), (int(w * 0.3), int(h * 0.3)), 0, 0, 360, 1, -1
        )
    return mask.astype(bool)


def extract_colors(
    bgr: np.ndarray, k: int = 3, max_pixels: int = 6000, seed: int = 7
) -> ColorInfo:
    # Work on a small copy: colour statistics don't need full resolution.
    h, w = bgr.shape[:2]
    scale = 256 / max(h, w)
    if scale < 1.0:
        bgr = cv2.resize(bgr, (round(w * scale), round(h * scale)), cv2.INTER_AREA)

    mask = foreground_mask(bgr)
    pixels_bgr = bgr[mask]
    if len(pixels_bgr) < 30:  # degenerate: use everything
        pixels_bgr = bgr.reshape(-1, 3)

    rng = np.random.default_rng(seed)
    if len(pixels_bgr) > max_pixels:
        pixels_bgr = pixels_bgr[rng.choice(len(pixels_bgr), max_pixels, replace=False)]

    lab = cv2.cvtColor(pixels_bgr.reshape(-1, 1, 3), cv2.COLOR_BGR2LAB).reshape(-1, 3)
    lab = lab.astype(np.float32)

    k = max(1, min(k, len(lab) // 20))
    cv2.setRNGSeed(seed)
    criteria = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 1.0)
    _, labels, _ = cv2.kmeans(lab, k, None, criteria, 3, cv2.KMEANS_PP_CENTERS)
    labels = labels.ravel()

    clusters = []
    for i in range(k):
        sel = labels == i
        n = int(sel.sum())
        if n == 0:
            continue
        mean_bgr = pixels_bgr[sel].mean(axis=0)
        clusters.append({"bgr": mean_bgr, "lab": _bgr_to_lab(mean_bgr), "n": n})
    clusters.sort(key=lambda c: c["n"], reverse=True)

    # Merge near-duplicate clusters (same colour split by shading).
    merged: list[dict] = []
    for c in clusters:
        for m in merged:
            if np.linalg.norm(m["lab"] - c["lab"]) < 18:
                total = m["n"] + c["n"]
                m["bgr"] = (m["bgr"] * m["n"] + c["bgr"] * c["n"]) / total
                m["lab"] = _bgr_to_lab(m["bgr"])
                m["n"] = total
                break
        else:
            merged.append(dict(c))
    merged.sort(key=lambda c: c["n"], reverse=True)

    total = sum(c["n"] for c in merged)
    swatches = []
    for c in merged:
        en, ar = nearest_color_name(c["bgr"])
        swatches.append(
            ColorSwatch(
                hex=_bgr_to_hex(c["bgr"]),
                name=en,
                name_ar=ar,
                share=round(c["n"] / total, 2),
            )
        )

    primary = swatches[0]
    secondary = None
    for c, s in zip(merged[1:], swatches[1:]):
        far_enough = np.linalg.norm(c["lab"] - merged[0]["lab"]) >= 25
        if s.share >= 0.12 and far_enough:
            secondary = s
            break
    return ColorInfo(primary=primary, secondary=secondary, palette=swatches)
