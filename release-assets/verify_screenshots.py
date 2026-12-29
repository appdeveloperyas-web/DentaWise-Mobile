"""Check exact Apple portrait dimensions; export full-quality JPEG without alpha."""
import pathlib
import struct
import subprocess
import sys

family, source, destination = sys.argv[1:]
source, destination = pathlib.Path(source), pathlib.Path(destination)
allowed = {"iphone": {(1206, 2622), (1179, 2556)}, "ipad": {(2064, 2752), (2048, 2732)}}[family]
expected = ["00-onboarding", "01-dashboard", "02-estimator", "03-benefits", "04-expenses", "05-privacy"]
for name in expected:
    src = source / (name + ".png")
    with src.open("rb") as f:
        header = f.read(24)
    if header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR":
        raise SystemExit(f"{src} is not a valid PNG screenshot")
    size = struct.unpack(">II", header[16:24])
    if size not in allowed:
        raise SystemExit(f"{src} has {size}; expected one of {allowed}; do not upscale.")
    dst = destination / (name + ".jpg")
    subprocess.run(["sips", "-s", "format", "jpeg", "-s", "formatOptions", "best", str(src), "--out", str(dst)], check=True)
    print(f"{dst.name}: {size[0]}x{size[1]} (actual simulator capture)")
