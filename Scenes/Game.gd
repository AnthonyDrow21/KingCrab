extends Node2D

@export var num_players = 2;
var card = preload("res://Scenes/Card.tscn")
var hand: CardManager;

var deck := Deck.new();

func _ready() -> void:
	hand = $CardManager;
	deal(5);

func deal(count: int) -> void:
	for i in count:
		var cardData = deck.draw();
		if cardData.is_empty():
			return
		var newCard: Card = card.instantiate();
		newCard.suit = cardData.suit;
		newCard.value = cardData.value;
		hand.add_child(newCard);
	
	#After dealing, arrange the cards in the players hand.
	hand.arrange();
