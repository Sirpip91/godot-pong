extends Node2D

@onready var left_sound = $left_hit
@onready var right_sound = $right_hit

# Member variables
var screen_size
var pad_size
var direction = Vector2(1.0, 0.0)


# Constant for ball speed (in pixels/second)
const INITIAL_BALL_SPEED = 200
# Speed of the ball (also in pixels/second)
var ball_speed = INITIAL_BALL_SPEED
# Conswdssstant for pads speed
const PAD_SPEED = 200

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	pad_size = get_node("left").get_texture().get_size()
	set_process(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var ball_pos = get_node("ball").get_position()
	var left_rect = Rect2( get_node("left").get_position() - pad_size * 0.5, pad_size )
	var right_rect = Rect2( get_node("right").get_position() - pad_size * 0.5, pad_size )

	# Integrate new ball position
	ball_pos += direction * ball_speed * delta

	# Flip when touching roof or floor
	if ((ball_pos.y < 0 and direction.y < 0) or (ball_pos.y > screen_size.y and direction.y > 0)):
		direction.y = -direction.y
		right_sound.play()

	# Flip, change direction and increase speed when touching pads
	if ((left_rect.has_point(ball_pos) and direction.x < 0) or 
		(right_rect.has_point(ball_pos) and direction.x > 0)):

		# Play sound depending on which paddle was hit
		if left_rect.has_point(ball_pos):
			left_sound.play()
		else:
			left_sound.play()

		direction.x = -direction.x
		direction.y = randf() * 2.0 - 1
		direction = direction.normalized()
		ball_speed *= 1.1

		

	# Check gameover
	if (ball_pos.x < 0 or ball_pos.x > screen_size.x):
		ball_pos = screen_size * 0.5
		ball_speed = INITIAL_BALL_SPEED
		direction = Vector2(-1, 0)

	get_node("ball").set_position(ball_pos)



	# -------------------------
	# LEFT PADDLE (PLAYER)
	# -------------------------
	var left_pos = get_node("left").get_position()

	if (left_pos.y > 0 and Input.is_action_pressed("left_move_up")):
		left_pos.y -= PAD_SPEED * delta
	if (left_pos.y < screen_size.y and Input.is_action_pressed("left_move_down")):
		left_pos.y += PAD_SPEED * delta

	get_node("left").set_position(left_pos)



	# -------------------------
	# RIGHT PADDLE (AI)
	# -------------------------
	var right_pos = get_node("right").get_position()
	var ball_pos_ai = get_node("ball").get_position()

	# AI follows the ball
	if ball_pos_ai.y < right_pos.y:
		right_pos.y -= PAD_SPEED * delta
	elif ball_pos_ai.y > right_pos.y:
		right_pos.y += PAD_SPEED * delta

	# Clamp to screen
	right_pos.y = clamp(right_pos.y, 0, screen_size.y)

	get_node("right").set_position(right_pos)
