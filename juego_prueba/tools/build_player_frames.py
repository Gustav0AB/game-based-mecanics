#!/usr/bin/env python3
"""Build Godot SpriteFrames from the exported PixelLab character."""

from pathlib import Path

ROOT = "res://assets/characters/silver_rogue_48x64_candidate/Original_young_androgynous_agile_fantasy_rogue_abu"
ARMED_ROOT = "res://assets/characters/silver_rogue_sword_48x64_candidate/Exact_same_young_silver-haired_rogue_from_the_refe"
OUTPUT = Path("assets/characters/main_player_frames.tres")
DIRECTIONS = {
	"down": "south",
	"down_right": "south-east",
	"right": "east",
	"up_right": "north-east",
	"up": "north",
	"up_left": "north-west",
	"left": "west",
	"down_left": "south-west",
}


def main() -> None:
	resources: list[tuple[str, str]] = []

	def texture(path: str) -> str:
		resource_id = f"texture_{len(resources)}"
		resources.append((resource_id, path))
		return f'ExtResource("{resource_id}")'

	idles = {game: [texture(f"{ROOT}/animations/idle_unarmed/{pixel}/frame_{frame:03d}.png") for frame in range(8)] for game, pixel in DIRECTIONS.items()}
	walks = {game: [texture(f"{ROOT}/animations/walk_unarmed_fluid/{pixel}/frame_{frame:03d}.png") for frame in range(8)] for game, pixel in DIRECTIONS.items()}
	armed_idles = {game: [texture(f"{ARMED_ROOT}/animations/idle_armed/{pixel}/frame_{frame:03d}.png") for frame in range(8)] for game, pixel in DIRECTIONS.items()}
	armed_walks = {game: [texture(f"{ARMED_ROOT}/animations/walk_armed/{pixel}/frame_{frame:03d}.png") for frame in range(8)] for game, pixel in DIRECTIONS.items()}
	armed_idles["up"] = idles["up"]
	armed_walks["up"] = walks["up"]
	armed_attacks = {
		game: [texture(f"{ARMED_ROOT}/animations/attack_sword/{pixel}/frame_{frame:03d}.png") for frame in range(12)]
		for game, pixel in DIRECTIONS.items() if "_" not in game
	}

	animations: list[str] = []

	def add(name: str, frames: list[str], speed: float, loop: bool) -> None:
		frame_data = ", ".join(f'{{"duration": 1.0, "texture": {frame}}}' for frame in frames)
		animations.append(
			f'{{\n"frames": [{frame_data}],\n"loop": {str(loop).lower()},\n'
			f'"name": &"{name}",\n"speed": {speed}\n}}'
		)

	for direction in DIRECTIONS:
		add(f"idle_{direction}", idles[direction], 6.0, True)
		add(f"walk_{direction}", walks[direction], 8.0, True)
		add(f"run_{direction}", walks[direction], 13.0, True)
		add(f"armed_idle_{direction}", armed_idles[direction], 6.0, True)
		add(f"armed_walk_{direction}", armed_walks[direction], 8.0, True)
		add(f"armed_run_{direction}", armed_walks[direction], 13.0, True)
		if "_" not in direction:
			add(f"armed_attack_{direction}", armed_attacks[direction], 24.0, False)

	lines = [f'[gd_resource type="SpriteFrames" load_steps={len(resources) + 1} format=3]', ""]
	for resource_id, path in resources:
		lines.append(f'[ext_resource type="Texture2D" path="{path}" id="{resource_id}"]')
	lines += ["", "[resource]", "animations = [" + ", ".join(animations) + "]", ""]
	OUTPUT.write_text("\n".join(lines))
	assert len(armed_attacks["down"]) == 12 and all(Path(path.removeprefix("res://")).is_file() for _, path in resources)
	print(OUTPUT)


if __name__ == "__main__":
	main()
