class_name Hand
extends Node2D

const CARD_SCENE := preload("res://Scenes/Card.tscn")   # adjust the path

var interactive := false;
var faceUp := false;

@export var radius := 500.0         # larger = flatter arc
@export var angle_step := 6.0       # degrees between neighboring cards
@export var max_spread := 40.0      # widest the whole fan can get, in degrees

const TOWER_COLLISION_MASK = 2;
var screenSize;
var currentSelectedCard: Card;
var currentHoveredCard: Card;

func _ready() -> void:
	screenSize = get_viewport_rect().size;
	arrange();

func arrange() -> void:
	var cards := get_children()
	var count := cards.size()
	if count == 0:
		return

	# The fan rotates around a point far below the screen
	var pivot := Vector2(0, radius);
	#var pivot := Vector2(screenSize.x / 2.0, screenSize.y - bottom_margin + radius)

	# Squeeze the cards together if the hand gets large
	var step := minf(angle_step, max_spread / maxi(count - 1, 1))

	for i in count:
		var angle := deg_to_rad((i - (count - 1) / 2.0) * step)
		cards[i].position = pivot + Vector2.UP.rotated(angle) * radius
		cards[i].rotation = angle

func addCard(suit: Card.Suit, value: int) -> void:
	var newCard: Card = CARD_SCENE.instantiate();
	newCard.suit = suit;
	newCard.value = value;
	#newCard.setFaceUp(faceUp);
	add_child(newCard);
	arrange();

func _process(delta: float) -> void:
	handleHover();
		
	# Update the selected card's position if the mouse is being clicked.
	if currentSelectedCard:
		var mousePosition = get_global_mouse_position();
		currentSelectedCard.global_position = Vector2(clamp(mousePosition.x, 0, screenSize.x), clamp(mousePosition.y, 0, screenSize.y));

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			var card = getTopCard();
			#var card = raycastForCard();
			if card:
				currentSelectedCard = card;
				currentSelectedCard.rotation = 0.0;
		elif event.is_released():
			# Check if the mouse is colliding with a tower or something that is a child of a tower, and if so then add a card to the tower.
			var result = raycastForCard(2);
			if result != null and currentSelectedCard != null:
				var towerParent := NodeUtils.find_ancestor(result, Tower) as Tower
				if result is Tower:
					result.addCard(currentSelectedCard);
				elif towerParent != null:
					towerParent.addCard(currentSelectedCard);
			
			# Unselect the card.
			currentSelectedCard = null;
			
			# Reset the hand to normal after the left mouse button is released.
			arrange();
	pass;

func raycastForCard(collisionMask: int):
	# Get the 2d world.
	var spaceState = get_world_2d().get_direct_space_state();
	
	# Create a Physics ray cast that will interact with any collision boxes based on their collision mask.
	var query = PhysicsPointQueryParameters2D.new();
	query.position = get_global_mouse_position();
	query.collide_with_areas = true;
	query.collision_mask = collisionMask;
	
	# Call the raycast function and return the result if not null.
	var result = spaceState.intersect_point(query);
	if result.is_empty() == false:
		return result[0].collider;
	return null;

func getTopCard() -> Card:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = get_global_mouse_position()
	query.collide_with_areas = true
	query.collide_with_bodies = false

	var top: Card = null
	for result in get_world_2d().direct_space_state.intersect_point(query, 32):
		var card := result.collider as Card
		if card == null or card.get_parent() != self:
			continue
		# Later siblings draw on top. This ignores the temporary hover z_index.
		if top == null or card.get_index() > top.get_index():
			top = card
	return top

func handleHover() -> void:
	if interactive == false:
		return
	
	var topCard := getTopCard();
	if topCard != currentHoveredCard:
		# If the current hovered card is not the one we intersected, then unhover the previous card.
		if is_instance_valid(currentHoveredCard):
			currentHoveredCard.set_hover(false);
		currentHoveredCard = topCard;
	
	if currentHoveredCard:
		currentHoveredCard.set_hover(true);
