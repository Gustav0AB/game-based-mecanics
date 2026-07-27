#!/usr/bin/env python3
"""Generate the first reusable meadow map kit through PixelLab."""

from __future__ import annotations

import base64
import json
from pathlib import Path
from urllib.request import urlopen

from pixellab_character import request, wait

STYLE = (
	"original fantasy meadow asset, modern detailed 32-bit pixel art, low top-down "
	"three-quarter view, warm upper-left light, cool shadows, crisp selective outline"
)
OBJECTS = {
	"tree": ("broad old meadow oak with layered green crown and mossy trunk", 128, 128),
	"rock": ("cluster of pale weathered field stones with small moss patches", 64, 64),
	"bush": ("dense rounded meadow shrub with tiny white flowers", 64, 64),
	"bridge": ("short rustic wooden footbridge with stone abutments, oriented west to east", 192, 96),
	"house": ("small timber and pale-stone meadow cottage with green shingle roof", 192, 192),
}


def image_bytes(value: str) -> bytes:
	return base64.b64decode(value.split(",", 1)[-1])


def main() -> None:
	output = Path("assets/map_kits/meadow")
	objects_dir = output / "objects"
	tiles_dir = output / "tiles"
	objects_dir.mkdir(parents=True, exist_ok=True)
	tiles_dir.mkdir(parents=True, exist_ok=True)

	for name, (description, width, height) in OBJECTS.items():
		created = json.loads(request("/map-objects", {
			"description": f"{description}, {STYLE}",
			"image_size": {"width": width, "height": height},
			"view": "low top-down",
			"outline": "selective outline",
			"shading": "detailed shading",
			"detail": "high detail",
		}))
		wait(created["background_job_id"])
		details = json.loads(request(f"/map-objects/{created['object_id']}"))
		(objects_dir / f"{name}.png").write_bytes(urlopen(details["download_url"], timeout=120).read())
		print(objects_dir / f"{name}.png", flush=True)

	created = json.loads(request("/create-tileset", {
		"lower_description": "lush varied green meadow grass with tiny clover",
		"upper_description": "warm compacted earth walking path with small pebbles",
		"transition_description": "irregular grass tufts growing over the dirt edge",
		"tile_size": {"width": 32, "height": 32},
		"transition_size": 0.5,
		"view": "high top-down",
		"outline": "selective outline",
		"shading": "detailed shading",
		"detail": "highly detailed",
		"text_guidance_scale": 10.0,
	}))
	wait(created["background_job_id"])
	result = json.loads(request(f"/tilesets/{created['tileset_id']}"))
	for index, tile in enumerate(result["tileset"]["tiles"]):
		encoded = tile.get("image_data") or tile.get("image", {}).get("base64")
		(tiles_dir / f"tile_{index:02d}.png").write_bytes(image_bytes(encoded))
	(output / "tileset.json").write_text(json.dumps(result, indent=2))
	print(output)


if __name__ == "__main__":
	main()
