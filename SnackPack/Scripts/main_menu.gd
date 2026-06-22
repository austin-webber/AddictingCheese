extends Node


# Define all available games in a single, easy-to-read dictionary/array outside of functions.

const AVAILABLE_GAMES = {
	"AC-130": "game_1",
	"SpinCycle": "game_2",
	"Game 3": "game_3",
}
const ALL_GAME_SCENES = {
	"game_1": "res://scenes/Game1.tscn",
	"game_2": "res://scenes/Game2.tscn",
	"game_3": "res://scenes/Game3.tscn",
}
const COLUMNS_PER_ROW: int = 3

var _focused_index: int = 0
var _all_buttons: Array[Button] = []

@onready var game_button_container: GridContainer = $GameButtonContainer


func _ready() -> void:
	print("Main Menu Initializing...")
	setup_game_buttons()

	if _all_buttons.size() > 0:
		set_focus(0)


func _process(delta: float) -> void:
	if Input.is_action_pressed("ui_up") or \
		Input.is_action_pressed("ui_down") or \
		Input.is_action_pressed("ui_left") or \
		Input.is_action_pressed("ui_right"):

		var new_index = _calculate_next_focused_index()
		if new_index != -1:
			set_focus(new_index)

	# ... (Rest of _process is unchanged)
	if Input.is_action_just_pressed("ui_select"):
		var current_button = get_node("GridContainer").get_focus_owner()
		if current_button is Button:
			current_button.emit_signal("pressed")


func _on_game_button_pressed(button_node: Button):
	# ... (No changes needed here)
	var internal_key = button_node.get("game_key")
	var game_scene_path = button_node.get("scene_path")

	if not internal_key or not game_scene_path:
		push_error("ERROR: Button data missing on " + button_node.name)
		return

	print("Loading scene for:", internal_key)
	# Using 'await' is often safer in menus to ensure the previous state clears cleanly,
	# but we stick with your original implementation here:
	get_tree().change_scene_to_file(game_scene_path)


# The setup function must now populate the _all_buttons array for clean access!


func setup_game_buttons():
	# Clear any existing buttons from the GridContainer before building the menu
	for child in game_button_container.get_children():
		child.queue_free()

	var button_list : Array[Button] = []

	# Loop through our dynamic AVAILABLE_GAMES dictionary
	for display_name in AVAILABLE_GAMES:
		var internal_key = AVAILABLE_GAMES[display_name]

		# 1. Instantiate the button
		var button = Button.new()
		button.text = display_name # Use the friendly name for display

		# 2. Set necessary metadata and signals
		button.set("game_key", internal_key)
		var scene_path = ALL_GAME_SCENES.get(internal_key)
		if scene_path:
			button.set("scene_path", scene_path)

		# Connect signals immediately
		button.pressed.connect(_on_game_button_pressed.bind(button))

		# 3. Add the button to the visible container
		game_button_container.add_child(button)
		button_list.append(button)

	print("Successfully set up " + str(button_list.size()) + " game buttons.")
	# CRITICAL FIX: Populate _all_buttons array here!
	_all_buttons = button_list


func set_focus(index: int):
	# Use the reliable _all_buttons array now
	if index < 0 or index >= _all_buttons.size():
		return

	var target_button = _all_buttons[index] # Access using the populated array
	target_button.grab_focus()
	_focused_index = index


# ==============================================================
# ⭐ PHASE 2 SOLUTION: ROBUST GRID FOCUS NAVIGATION ⭐
# ==============================================================


func _calculate_next_focused_index() -> int:
	var current_index = _focused_index
	var total_buttons = _all_buttons.size()

	if total_buttons == 0:
		return -1

	# --- Step 1: Convert linear index to (Row, Col) coordinates ---
	# Integer division tells us the row number (how many full rows passed).
	var current_row = floor(float(current_index) / COLUMNS_PER_ROW)
	# Modulo tells us the column number within that row.
	var current_col = current_index % COLUMNS_PER_ROW

	var target_row: int = current_row
	var target_col: int = current_col


	if Input.is_action_pressed("move_up"):
		# Move Up: Decrement row. Handle wrap-around to the last row.
		target_row -= 1
		if target_row < 0:
			# Wrap around to the last possible row (total rows - 1)
			var max_rows = int(ceil(float(total_buttons) / COLUMNS_PER_ROW))
			target_row = max_rows - 1
		target_col = current_col

	elif Input.is_action_pressed("move_down"):
		# Move Down: Increment row. Handle wrap-around to the first row (Row 0).
		target_row += 1
		if target_row >= int(ceil(float(total_buttons) / COLUMNS_PER_ROW)):
			# Wrap around to Row 0
			target_row = 0
		target_col = current_col

	elif Input.is_action_pressed("move_left"):
		# Move Left: Decrement column. Handle wrap-around left/right side of the grid.
		target_col -= 1
		if target_col < 0:
			# Wrapped off the left edge (Column -1). Must teleport to the rightmost column.
			target_col = COLUMNS_PER_ROW - 1
			# Crucial Step: Moving left past the boundary means we must move UP one row.
			target_row -= 1
			if target_row < 0: # Check if this upward movement takes us off the top boundary
				target_row = int(ceil(float(total_buttons) / COLUMNS_PER_ROW)) - 1


	elif Input.is_action_pressed("move_right"):
		# Move Right: Increment column. Handle wrap-around left/right side of the grid.
		target_col += 1
		if target_col >= COLUMNS_PER_ROW:
			# Wrapped off the right edge (Column = Columns). Must teleport to Column 0.
			target_col = 0
			# Crucial Step: Moving right past the boundary means we must move DOWN one row.
			target_row += 1


	# --- Step 3: Convert target (Row, Col) back to a linear Index ---
	var new_index = int(target_row * COLUMNS_PER_ROW + target_col)

	# Final boundary check just in case of logic errors or variable changes
	if new_index < 0 or new_index >= total_buttons:
		push_error(
			"Calculation Error: Index out of bounds! Target R:",
			target_row,
			"C:",
			target_col,
		)
		return -1

	return new_index
