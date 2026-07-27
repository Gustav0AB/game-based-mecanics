#!/usr/bin/env python3
"""Add a high-frame-count animation to an existing PixelLab character."""

from __future__ import annotations

import argparse
import json
import zipfile
from io import BytesIO
from pathlib import Path

from pixellab_character import request, wait


def main() -> None:
	parser = argparse.ArgumentParser()
	parser.add_argument("character_id")
	parser.add_argument("animation_name")
	parser.add_argument("action")
	parser.add_argument("output", type=Path)
	parser.add_argument("--frames", type=int, default=16)
	parser.add_argument("--directions", nargs="+", default=["south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west"])
	args = parser.parse_args()

	animation = json.loads(request("/characters/animations", {
		"character_id": args.character_id,
		"animation_name": args.animation_name,
		"action_description": args.action,
		"mode": "v3",
		"frame_count": args.frames,
		"keep_first_frame": False,
		"directions": args.directions,
		"enhance_prompt": True,
	}))
	for job_id in animation["background_job_ids"]:
		wait(job_id)

	args.output.mkdir(parents=True, exist_ok=True)
	with zipfile.ZipFile(BytesIO(request(f"/characters/{args.character_id}/zip"))) as archive:
		archive.extractall(args.output)
	print(args.output)


if __name__ == "__main__":
	main()
