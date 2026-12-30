extends Node2D

@export_range(2, 4) var num_players := 4;
var card = preload("res://Scenes/Card.tscn")
var hands: Array[Hand] = [];

var deck := Deck.new();

func _ready() -> void:
	# Add UI elements.
	add_child(preload("res://Scenes/PauseMenu.tscn").instantiate());
	
	var screen := get_viewport().get_visible_rect().size;
	var edgeDistance := 130.0;
	var seats := [   # [position, rotation in degrees]
		[Vector2(screen.x / 2, screen.y - edgeDistance), 0],   # bottom
		[Vector2(screen.x / 2, edgeDistance), 180],            # top
		[Vector2(edgeDistance, screen.y / 2), 90],             # left
		[Vector2(screen.x - edgeDistance, screen.y / 2), -90], # right
	]
	for i in num_players:
		var hand := Hand.new();
		hand.position = seats[i][0];
		hand.rotation_degrees = seats[i][1];
		# Only the bottom (main) player with have a face up and interactable hand.
		hand.interactive = i == 0;
		hand.faceUp = i == 0;
		add_child(hand);
		hands.append(hand);
	deal(5);

func deal(count: int) -> void:
	for i in count:
		for hand in hands:
			var cardData = deck.draw();
			if cardData.is_empty():
				return
			hand.addCard(cardData.suit, cardData.value)
