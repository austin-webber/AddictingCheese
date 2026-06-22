extends Node


# This export variable is what we use to bind the data.

@export var game_key: String = ""

# We can also add a secondary property for the path if needed, but let's keep it clean.

var scene_path: String = ""

# Called when the node enters the scene tree for the first time.


func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.


func _process(delta: float) -> void:
	pass
