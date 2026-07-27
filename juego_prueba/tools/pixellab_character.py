#!/usr/bin/env python3
"""Create and export one 8-direction PixelLab character."""

from __future__ import annotations

import argparse
import json
import os
import time
import zipfile
from io import BytesIO
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

API = "https://api.pixellab.ai/v2"


def request(path: str, payload: dict | None = None) -> bytes:
	data = json.dumps(payload).encode() if payload else None
	headers = {"Authorization": f"Bearer {os.environ['PIXELLAB_API_KEY']}"}
	if data:
		headers["Content-Type"] = "application/json"
	try:
		with urlopen(Request(API + path, data, headers), timeout=120) as response:
			return response.read()
	except HTTPError as error:
		raise SystemExit(f"PixelLab HTTP {error.code}: {error.read().decode()}") from None


def wait(job_id: str) -> dict:
	while True:
		job = json.loads(request(f"/background-jobs/{job_id}"))
		print(f"{job_id}: {job['status']}", flush=True)
		if job["status"] == "completed":
			return job["last_response"]
		if job["status"] == "failed":
			raise SystemExit(json.dumps(job, indent=2))
		time.sleep(5)


def main() -> None:
	parser = argparse.ArgumentParser()
	parser.add_argument("name")
	parser.add_argument("description")
	parser.add_argument("output", type=Path)
	parser.add_argument("--size", type=int, default=64)
	parser.add_argument("--walk", action="store_true")
	parser.add_argument("--attack", action="store_true")
	args = parser.parse_args()

	created = json.loads(request("/create-character-v3", {
		"name": args.name,
		"description": args.description,
		"image_size": {"width": args.size, "height": args.size},
		"view": "low top-down",
		"no_background": True,
		"outline": "subtle dark selective outline",
		"detail": "high detail",
	}))
	character_id = created["character_id"]
	wait(created["background_job_id"])

	for animation_name, template in (
		("walk", "walking-4-frames") if args.walk else (None, None),
		("attack", "attack") if args.attack else (None, None),
	):
		if not animation_name:
			continue
		animation = json.loads(request("/characters/animations", {
			"character_id": character_id,
			"animation_name": animation_name,
			"mode": "template",
			"template_animation_id": template,
			"directions": ["south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west"],
		}))
		for job_id in animation["background_job_ids"]:
			wait(job_id)

	args.output.mkdir(parents=True, exist_ok=True)
	with zipfile.ZipFile(BytesIO(request(f"/characters/{character_id}/zip"))) as archive:
		archive.extractall(args.output)
	print(f"{character_id} -> {args.output}")


if __name__ == "__main__":
	main()
