class_name Deck
extends RefCounted

var cards: Array[Dictionary] = [];

func _init() -> void:
	reset();
	
func reset() -> void:
	cards.clear()
	for suit : Card.Suit in Card.Suit.values():
		for value in range(1, 14):
			cards.append({"suit": suit, "value": value})
	cards.shuffle()

func draw() -> Dictionary:
	if cards.is_empty() == true:
		return {};
	return cards.pop_back();
