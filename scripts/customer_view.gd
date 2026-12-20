class_name CustomerView
extends Node2D
## Draws one customer as simple placeholder shapes (head, body, legs) with a mood
## face above. It only READS the customer's data (CustomerSim); it never decides
## anything. Its position is set by CrowdView. (0, 0) is where the feet are.
##
## It's a Node2D, not a Control, so it can never catch taps: tapping customers
## comes in M5.

# Mood face colours (from the pixel-art style guide in docs/references).
const HAPPY_COLOR := Color("#4FBF55")
const OK_COLOR := Color("#F6C945")
const ANGRY_COLOR := Color("#E2483D")

# Placeholder colours from mockup C's palette.
const SHIRT_COLORS := [Color("#E77C68"), Color("#E5B34E"), Color("#4F9E9B"), Color("#6FAAD0"),
	Color("#A68BC4"), Color("#D989A6"), Color("#6C9B61")]
const SKIN_COLORS := [Color("#8D5524"), Color("#A0673C"), Color("#C68642"), Color("#7A4A2A"), Color("#B5794B")]
const LEGS_COLOR := Color("#394C64")
const HAIR_COLOR := Color("#2B1A12")
const LINE_COLOR := Color("#2E231C")

var customer: CustomerSim

var _shirt := SHIRT_COLORS[0]
var _skin := SKIN_COLORS[0]
# What was drawn last, so we only redraw when something visible changes.
var _drawn_face := -1
var _drawn_state := -1


func setup(c: CustomerSim) -> void:
	customer = c
	# Colours picked from the customer's id, so a person keeps their look.
	_shirt = SHIRT_COLORS[c.id % SHIRT_COLORS.size()]
	_skin = SKIN_COLORS[(c.id * 3) % SKIN_COLORS.size()]
	queue_redraw()


## The colour of the face for the customer's current mood.
func face_color() -> Color:
	match customer.face():
		CustomerSim.Face.HAPPY:
			return HAPPY_COLOR
		CustomerSim.Face.OK:
			return OK_COLOR
	return ANGRY_COLOR


func _process(_delta: float) -> void:
	if customer == null:
		return
	# Redraw only when the face or state changes, or every frame while being
	# served (the progress bar grows). 200 customers stay cheap this way.
	var face := customer.face()
	if face != _drawn_face or customer.state != _drawn_state or customer.state == CustomerSim.State.SERVED:
		queue_redraw()


func _draw() -> void:
	if customer == null:
		return
	_drawn_face = customer.face()
	_drawn_state = customer.state
	# Shadow, legs, body, arms, head, hair: about 48 px tall.
	draw_rect(Rect2(-7, -1, 14, 2), Color(0.35, 0.25, 0.15, 0.25))
	draw_rect(Rect2(-5, -14, 4, 14), LEGS_COLOR)
	draw_rect(Rect2(1, -14, 4, 14), LEGS_COLOR)
	draw_rect(Rect2(-7, -32, 14, 19), LINE_COLOR)
	draw_rect(Rect2(-6, -31, 12, 17), _shirt)
	draw_rect(Rect2(-9, -30, 2, 12), _skin)
	draw_rect(Rect2(7, -30, 2, 12), _skin)
	draw_circle(Vector2(0, -40), 8.0, LINE_COLOR)
	draw_circle(Vector2(0, -40), 7.0, _skin)
	draw_rect(Rect2(-7, -48, 14, 4), HAIR_COLOR)
	_draw_face(Vector2(0, -60))
	if customer.state == CustomerSim.State.SERVED:
		# Progress bar above the face while being served.
		draw_rect(Rect2(-12, -76, 24, 4), LINE_COLOR)
		draw_rect(Rect2(-12, -76, 24 * customer.serve_progress(), 4), HAPPY_COLOR)


## A round face: green and smiling, yellow and flat, or red and frowning.
func _draw_face(center: Vector2) -> void:
	draw_circle(center, 8.0, LINE_COLOR)
	draw_circle(center, 7.0, face_color())
	draw_rect(Rect2(center + Vector2(-4, -3), Vector2(2, 2)), LINE_COLOR)
	draw_rect(Rect2(center + Vector2(2, -3), Vector2(2, 2)), LINE_COLOR)
	match customer.face():
		CustomerSim.Face.HAPPY:
			draw_arc(center + Vector2(0, 0), 4.0, 0.2, PI - 0.2, 8, LINE_COLOR, 1.5)
		CustomerSim.Face.OK:
			draw_line(center + Vector2(-3, 3), center + Vector2(3, 3), LINE_COLOR, 1.5)
		_:
			draw_arc(center + Vector2(0, 6), 4.0, PI + 0.3, TAU - 0.3, 8, LINE_COLOR, 1.5)
