extends Node2D

const CARD_COLLISION_MASK = 1;
var screenSize;
var currentSelectedCard;

func _ready() -> void:
	screenSize = get_viewport_rect().size;

func _process(delta: float) -> void:
	# Update the selected card's position if the mouse is being clicked.
	if currentSelectedCard:
		var mousePosition = get_global_mouse_position();
		currentSelectedCard.position = Vector2(clamp(mousePosition.x, 0, screenSize.x), clamp(mousePosition.y, 0, screenSize.y));

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			var card = raycastForCard();
			if card:
				currentSelectedCard = card;
		else:
			currentSelectedCard = null;
	pass;

func raycastForCard():
	# Get the 2d world.
	var spaceState = get_world_2d().get_direct_space_state();
	
	# Create a Physics ray cast that will interact with any collision boxes based on their collision mask.
	var query = PhysicsPointQueryParameters2D.new();
	query.position = get_global_mouse_position();
	query.collide_with_areas = true;
	query.collision_mask = CARD_COLLISION_MASK;
	
	# Call the raycast function and return the result if not null.
	var result = spaceState.intersect_point(query);
	if result.is_empty() == false:
		return result[0].collider;
	return null;
