class_name Tower
extends Area2D

@export var faceUpGap := 32.0

func addCard(card: Card) -> void:
	# Reparent the card to the pile.
	if card.get_parent():
		card.reparent($TowerCardList);
	else:
		$TowerCardList.add_child(card);
	
	card.collision_layer = 0;
	card.collision_mask = 0;
	card.set_collision_layer_value(2, true)
	card.set_collision_mask_value(2, true);
	arrange();
	pass

func arrange() -> void:
	var y := 0.0
	for card: Card in $TowerCardList.get_children():
		card.position = Vector2(0, y);
		card.rotation = 0.0;
		y -= faceUpGap;
