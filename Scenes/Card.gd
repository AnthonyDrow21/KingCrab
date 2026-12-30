class_name Card
extends Area2D

enum Suit{CLUBS, DIAMONDS, HEARTS, SPADES};

# Hover effect variables
@export var hover_scale := 1.15
@export var lift := 30.0
@export var max_tilt := 8.0      # degrees
@export var duration := 0.2

@onready var visual: Node2D = $Visual
#@onready var shadow: Sprite2D = $Visual/Shadow
@onready var shape: RectangleShape2D = $CollisionShape2D.shape

# Card data
@export var suit: Suit = Suit.SPADES;
@export_range(1, 13) var value: int = 1;

var faceUp := true
var hovered := false
var tween: Tween
var base_z := 0

func _ready() -> void:
	base_z = z_index
	updateTexture();
	#shadow.texture = $Visual/CardImage.texture

func updateTexture():
	var fileString := "res://Assets/Playing Cards/card-back1.png";
	if faceUp:
		var suitName: String = Suit.keys()[suit].to_lower();
		fileString = "res://Assets/Playing Cards/card-%s-%d.png" % [suitName, value];
	var texture: Texture2D = load(fileString)
	$Visual/CardImage.texture = texture;
	pass;

func set_hover(value: bool) -> void:
	hovered = value
	z_index = base_z + 10 if value else base_z

	if tween:
		tween.kill()
	tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var target_scale := Vector2.ONE * (hover_scale if value else 1.0)
	tween.tween_property(visual, "scale", target_scale, duration)
	tween.tween_property(visual, "position:y", -lift if value else 0.0, duration)
	#tween.tween_property(shadow, "position", Vector2(10, 20) if value else Vector2.ZERO, duration)

func _process(delta: float) -> void:
	var target := 0.0
	if hovered:
		# -1 at the left edge, +1 at the right edge
		var offset_x := get_local_mouse_position().x / (shape.size.x / 2.0)
		target = deg_to_rad(clampf(offset_x, -1.0, 1.0) * max_tilt)
	visual.rotation = lerp_angle(visual.rotation, target, 1.0 - exp(-12.0 * delta))

func setFaceUp(isFaceUp: bool):
	faceUp = isFaceUp;
	updateTexture();
