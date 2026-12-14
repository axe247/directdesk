#!/usr/bin/env python3
"""Generate DirectDesk branding assets reproducibly with Python's standard library.

The hbb_common gitlink is deliberately kept at the upstream version. The exact
one-line source change is performed here and included in corresponding source.
"""
import functools
from pathlib import Path
import struct
import subprocess
import zlib

ROOT = Path(__file__).resolve().parents[2]
SUBMODULE = ROOT / "libs/hbb_common"
UPSTREAM_SHA = "4aa4ed26519b15ede45ca3fa5b955c687b4cd3ae"
OLD = 'pub static ref APP_NAME: RwLock<String> = RwLock::new("RustDesk".to_owned());'
NEW = 'pub static ref APP_NAME: RwLock<String> = RwLock::new("DirectDesk".to_owned());'
DARK = (16, 28, 40, 255)
BLUE = (96, 165, 250, 255)
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)

def patch_identity():
    sha = subprocess.check_output(
        ["git", "-C", str(SUBMODULE), "rev-parse", "HEAD"], text=True
    ).strip()
    if sha != UPSTREAM_SHA:
        raise RuntimeError(f"Unexpected hbb_common commit: {sha}")
    path = SUBMODULE / "src/config.rs"
    content = path.read_text(encoding="utf-8")
    if content.count(OLD) == 1 and NEW not in content:
        path.write_text(content.replace(OLD, NEW), encoding="utf-8")
    elif content.count(NEW) != 1 or OLD in content:
        raise RuntimeError("Unexpected APP_NAME declaration")

def inside(x, y, l, t, r, b, radius):
    if not (l <= x <= r and t <= y <= b):
        return False
    dx = max(l + radius - x, 0, x - (r - radius))
    dy = max(t + radius - y, 0, y - (b - radius))
    return dx * dx + dy * dy <= radius * radius

def sample(x, y):
    if not inside(x, y, 1, 1, 63, 63, 12):
        return CLEAR
    color = DARK
    if inside(x, y, 5, 11, 40, 41, 5):
        color = DARK if inside(x, y, 9.5, 15.5, 35.5, 36.5, 1.5) else BLUE
    if inside(x, y, 24, 24, 59, 54, 5):
        color = DARK if inside(x, y, 28.5, 28.5, 54.5, 49.5, 1.5) else WHITE
    return color

@functools.lru_cache(maxsize=None)
def rgba(size):
    result = bytearray()
    grid = 4
    for y in range(size):
        for x in range(size):
            rs = gs = bs = alphas = 0
            for sy in range(grid):
                for sx in range(grid):
                    r, g, b, a = sample(
                        (x + (sx + .5) / grid) * 64 / size,
                        (y + (sy + .5) / grid) * 64 / size,
                    )
                    rs += r * a
                    gs += g * a
                    bs += b * a
                    alphas += a
            if alphas:
                result.extend((round(rs / alphas), round(gs / alphas),
                               round(bs / alphas), round(alphas / (grid * grid))))
            else:
                result.extend(CLEAR)
    return bytes(result)

def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(
        ">I", zlib.crc32(kind + data) & 0xFFFFFFFF
    )

def png(size):
    pixels = rgba(size)
    rows = b"".join(b"\0" + pixels[i:i + size * 4]
                    for i in range(0, len(pixels), size * 4))
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))

def dib(size):
    pixels = rgba(size)
    xor, mask = bytearray(), bytearray()
    stride = ((size + 31) // 32) * 4
    for y in reversed(range(size)):
        row = bytearray(stride)
        for x in range(size):
            i = (y * size + x) * 4
            r, g, b, a = pixels[i:i+4]
            xor.extend((b, g, r, a))
            if a == 0:
                row[x // 8] |= 1 << (7 - x % 8)
        mask.extend(row)
    return struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0,
                       len(xor), 0, 0, 0, 0) + xor + mask

def ico():
    sizes = [16, 24, 32, 48, 64, 128, 256]
    images = [dib(s) if s < 256 else png(s) for s in sizes]
    offset = 6 + 16 * len(sizes)
    entries = []
    for size, data in zip(sizes, images):
        entries.append(struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0,
                                   1, 32, len(data), offset))
        offset += len(data)
    return struct.pack("<HHH", 0, 1, len(sizes)) + b"".join(entries + images)

def generate():
    data = ico()
    for path in ["res/icon.ico", "res/tray-icon.ico",
                 "flutter/windows/runner/resources/app_icon.ico", "flutter/assets/icon.ico"]:
        (ROOT / path).write_bytes(data)
    for path, size in [
        ("res/icon.png", 256), ("res/32x32.png", 32), ("res/64x64.png", 64),
        ("res/128x128.png", 128), ("res/128x128@2x.png", 256),
        ("flutter/assets/icon.png", 256),
    ]:
        (ROOT / path).write_bytes(png(size))
    (ROOT / "flutter/assets/icon.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">'
        '<rect x="1" y="1" width="62" height="62" rx="12" fill="#101c28"/>'
        '<rect x="7.25" y="13.25" width="30.5" height="25.5" rx="4" fill="none" stroke="#60a5fa" stroke-width="4.5"/>'
        '<rect x="26.25" y="26.25" width="30.5" height="25.5" rx="4" fill="#101c28" stroke="white" stroke-width="4.5"/>'
        '</svg>', encoding="utf-8")
    print("DirectDesk icons generated:", len(data), "bytes per ICO")

if __name__ == "__main__":
    patch_identity()
    generate()
