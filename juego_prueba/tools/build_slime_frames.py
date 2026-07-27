#!/usr/bin/env python3
"""Build the meadow slime SpriteFrames resource."""

from pathlib import Path

OUTPUT = Path("assets/enemies/meadow_slime_frames.tres")


def main() -> None:
	resources: list[tuple[str, str]] = []

	def texture(path: str) -> str:
		resource_id = f"texture_{len(resources)}"
		resources.append((resource_id, path))
		return f'ExtResource("{resource_id}")'

	slime = texture("res://assets/enemies/meadow_slime.png")
	idle = [slime] * 4
	walk = [slime] * 4
	attack = [slime] * 6
	hurt = [slime] * 2

	def animation(name: str, frames: list[str], speed: float, loop: bool) -> str:
		data = ", ".join(f'{{"duration": 1.0, "texture": {frame}}}' for frame in frames)
		return f'{{\n"frames": [{data}],\n"loop": {str(loop).lower()},\n"name": &"{name}",\n"speed": {speed}\n}}'

	animations = [
		animation("idle", idle, 3.0, True),
		animation("walk", walk, 8.0, True),
		animation("attack", attack, 12.0, False),
		animation("hurt", hurt, 10.0, False),
	]
	lines = [f'[gd_resource type="SpriteFrames" load_steps={len(resources) + 1} format=3]', ""]
	lines += [f'[ext_resource type="Texture2D" path="{path}" id="{resource_id}"]' for resource_id, path in resources]
	lines += ["", "[resource]", "animations = [" + ", ".join(animations) + "]", ""]
	OUTPUT.write_text("\n".join(lines))
	assert all(Path(path.removeprefix("res://")).is_file() for _, path in resources)
	print(OUTPUT)


if __name__ == "__main__":
	main()
