#!/usr/bin/env python3
"""Generate one transparent pixel-art PNG through PixelLab API v2."""

import argparse
import base64
import json
import os
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

API_URL = "https://api.pixellab.ai/v2/create-image-pixen"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("description")
    parser.add_argument("output", type=Path)
    parser.add_argument("--size", type=int, default=64)
    parser.add_argument("--width", type=int)
    parser.add_argument("--height", type=int)
    parser.add_argument("--background", action="store_true")
    args = parser.parse_args()

    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise SystemExit("Falta PIXELLAB_API_KEY en el entorno.")
    width, height = args.width or args.size, args.height or args.size
    if any(value < 32 or value > 512 or value % 4 for value in (width, height)):
        raise SystemExit("Las dimensiones deben estar entre 32 y 512 y ser divisibles entre 4.")

    payload = json.dumps({
        "description": args.description,
        "image_size": {"width": width, "height": height},
        "no_background": not args.background,
    }).encode()
    request = Request(API_URL, payload, {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    })
    try:
        with urlopen(request, timeout=120) as response:
            result = json.load(response)
    except HTTPError as error:
        detail = error.read().decode(errors="replace")
        raise SystemExit(f"PixelLab respondió HTTP {error.code}: {detail}") from None

    encoded = result["image"]["base64"].split(",", 1)[-1]
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(base64.b64decode(encoded))
    print(args.output)


if __name__ == "__main__":
    main()
