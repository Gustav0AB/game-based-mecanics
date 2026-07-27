#!/usr/bin/env python3
"""Create an eight-direction PixelLab character from an approved concept sheet."""

import argparse
import base64
import json
import zipfile
from io import BytesIO
from pathlib import Path

from pixellab_character import request, wait


def image(path: Path) -> dict:
	return {
		"type": "base64",
		"base64": base64.b64encode(path.read_bytes()).decode(),
		"format": "png",
	}


def main() -> None:
	parser = argparse.ArgumentParser()
	parser.add_argument("name")
	parser.add_argument("description")
	parser.add_argument("concept", type=Path)
	parser.add_argument("style", type=Path)
	parser.add_argument("output", type=Path)
	args = parser.parse_args()

	created = json.loads(request("/create-character-pro", {
		"description": args.description,
		"method": "create_from_concept",
		"concept_image": image(args.concept),
		"reference_image": image(args.style),
		"image_size": {"width": 48, "height": 64},
		"style_description": (
			"crisp modern 32-bit RPG pixel art, compact four-and-a-half-head character, "
			"large deliberate pixel clusters, hard one-to-two-pixel selective outline, "
			"flat controlled shading, identical scale and anatomy in every direction"
		),
		"no_background": True,
	}))
	wait(created["background_job_id"])
	args.output.mkdir(parents=True, exist_ok=True)
	with zipfile.ZipFile(BytesIO(request(f"/characters/{created['character_id']}/zip"))) as archive:
		archive.extractall(args.output)
	print(f"{created['character_id']} -> {args.output}")


if __name__ == "__main__":
	main()
