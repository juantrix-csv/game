extends StaticBody2D
class_name WorldProp

@export var prop_name: String = "Prop"

signal interacted(prop, actor)

func interact(actor: Node2D) -> void:
	interacted.emit(self, actor)
