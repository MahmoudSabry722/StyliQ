"""Decode, validate and downscale uploaded photos before they go anywhere."""

from dataclasses import dataclass

import cv2
import numpy as np


class ImageError(ValueError):
    """The upload is not a usable image."""


@dataclass
class PreparedImage:
    bgr: np.ndarray  # downscaled image, OpenCV BGR order
    jpeg: bytes  # the same image re-encoded as JPEG (what Gemini receives)


MIN_SIDE = 64


def prepare_image(raw: bytes, max_side: int = 1024) -> PreparedImage:
    if not raw:
        raise ImageError("empty file")

    buf = np.frombuffer(raw, dtype=np.uint8)
    # imdecode honours EXIF orientation, and returns None for non-images.
    bgr = cv2.imdecode(buf, cv2.IMREAD_COLOR)
    if bgr is None:
        raise ImageError("not a valid image")

    h, w = bgr.shape[:2]
    if min(h, w) < MIN_SIDE:
        raise ImageError("image is too small")

    scale = max_side / max(h, w)
    if scale < 1.0:  # only ever downscale
        bgr = cv2.resize(
            bgr,
            (max(1, round(w * scale)), max(1, round(h * scale))),
            interpolation=cv2.INTER_AREA,
        )

    ok, enc = cv2.imencode(".jpg", bgr, [cv2.IMWRITE_JPEG_QUALITY, 85])
    if not ok:
        raise ImageError("could not re-encode image")
    return PreparedImage(bgr=bgr, jpeg=enc.tobytes())
