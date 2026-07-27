extends Node2D

const SIZE := Vector2(800, 600)
const HAND := Vector2(145, 390)
const DOG_HOME := Vector2(235, 474)
const DOG_SPEED := 240.0

var ball := HAND
var ball_velocity := Vector2.ZERO
var ball_state := "held"
var dog := DOG_HOME
var dog_has_ball := false
var charging := false
var charge := 0.0
var throws := 0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if charging:
		charge = minf(charge + delta / 1.5, 1.0)

	if ball_state == "flying":
		ball_velocity.y += 700.0 * delta
		ball += ball_velocity * delta
		if ball.y >= 472.0:
			ball.y = 472.0
			ball_state = "ground"

	if ball_state == "ground":
		dog.x = move_toward(dog.x, ball.x, DOG_SPEED * delta)
		if absf(dog.x - ball.x) < 8.0:
			dog_has_ball = true
			ball_state = "carried"
	elif ball_state == "carried":
		dog.x = move_toward(dog.x, DOG_HOME.x, DOG_SPEED * delta)
		ball = dog + Vector2(22, 3)
		if dog.x <= DOG_HOME.x + 2.0:
			dog_has_ball = false
			ball_state = "held"
			ball = HAND
	elif ball_state == "held":
		dog.x = move_toward(dog.x, DOG_HOME.x, DOG_SPEED * delta)

	queue_redraw()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.physical_keycode == KEY_SPACE and not key_event.echo:
		if key_event.pressed and ball_state == "held":
			charging = true
			charge = 0.0
		elif not key_event.pressed and charging:
			charging = false
			ball_state = "flying"
			ball_velocity = Vector2(200.0 + charge * 300.0, -230.0 - charge * 110.0)
			throws += 1


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("87ceeb"))
	draw_circle(Vector2(690, 90), 42, Color("ffe26f"))
	draw_rect(Rect2(0, 480, 800, 120), Color("71b94b"))
	for x in range(0, 800, 60):
		draw_line(Vector2(x, 480), Vector2(x + 12, 465), Color("4c9639"), 3)

	# Personaje
	draw_circle(Vector2(105, 330), 29, Color("d99b68"))
	draw_line(Vector2(105, 359), Vector2(105, 435), Color("355caa"), 25)
	draw_line(Vector2(95, 430), Vector2(82, 480), Color("26364f"), 12)
	draw_line(Vector2(115, 430), Vector2(130, 480), Color("26364f"), 12)
	draw_line(Vector2(112, 375), HAND, Color("d99b68"), 11)
	draw_arc(Vector2(104, 322), 29, PI, TAU, 20, Color("5b3825"), 12)

	# Perrito
	var facing := -1.0
	if ball.x >= dog.x or dog_has_ball:
		facing = 1.0
	draw_oval(dog, Vector2(34, 19), Color("c78345"))
	draw_circle(dog + Vector2(25 * facing, -10), 16, Color("d99855"))
	draw_colored_polygon(PackedVector2Array([
		dog + Vector2(18 * facing, -22),
		dog + Vector2(31 * facing, -30),
		dog + Vector2(29 * facing, -12),
	]), Color("8f542e"))
	draw_circle(dog + Vector2(31 * facing, -11), 3, Color("202020"))
	draw_line(dog + Vector2(-28 * facing, -5), dog + Vector2(-43 * facing, -18), Color("c78345"), 7)
	draw_line(dog + Vector2(-15, 12), dog + Vector2(-15, 25), Color("8f542e"), 7)
	draw_line(dog + Vector2(15, 12), dog + Vector2(15, 25), Color("8f542e"), 7)

	draw_circle(ball, 11, Color("ef4444"))
	draw_arc(ball, 7, -1.2, 1.2, 10, Color.WHITE, 2)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 44), "BUSCA LA PELOTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("17324d"))
	draw_string(font, Vector2(650, 42), "TIROS: %d" % throws, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("17324d"))
	var message := "¡VE POR ELLA!"
	if ball_state == "held":
		message = "MANTEN ESPACIO PARA CARGAR"
	draw_string(font, Vector2(270, 550), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_rect(Rect2(250, 565, 300, 16), Color("dbe5d5"))
	draw_rect(Rect2(253, 568, 294 * charge, 10), Color("ffb020"))


func draw_oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * i / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
