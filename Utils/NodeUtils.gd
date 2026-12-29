class_name NodeUtils
extends Node

static func find_ancestor(node: Node, type: Variant) -> Node:
	var current := node.get_parent()
	while current:
		if is_instance_of(current, type):
			return current
		current = current.get_parent()
	return null
