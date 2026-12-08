@tool
extends Control

var selected_row: Node = null

const LAYER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/layer_row.tscn")

@onready var layer_list: VBoxContainer = \
	$MarginContainer2/ScrollContainer/LayerList

# Declare variables to access and update the rotation UI controls for the selected sprite
@onready var rotation_slider: HSlider = %RotationSlider
@onready var degree_input: SpinBox = %DegreeInput
@onready var reset_rotation: Button = %ResetRotation

# Declare variables to access and update the horizontal and vertical flip buttons
@onready var flip_horizontal: Button = %FlipHorizontal
@onready var flip_vertical: Button = %FlipVertical

# Initialize the rotation and flip controls and connect them to their respective functions
func _ready() -> void:
	# Connect the rotation UI controls to the rotation function to detect and apply changes made by the user
	rotation_slider.value_changed.connect(_on_rotation_changed)
	degree_input.value_changed.connect(_on_rotation_changed)
	reset_rotation.pressed.connect(func(): _on_rotation_changed(0.0))

	# Connect the flip buttons to the flip function to apply the selected direction to the sprite
	flip_horizontal.pressed.connect(func(): SpriteFlip.flip(get_rotation_target(), true))
	flip_vertical.pressed.connect(func(): SpriteFlip.flip(get_rotation_target(), false))


func populate_layers(assets: Array[Node]) -> void:
	print("\nPOPULATING LAYERS")

	# Clear the previous sprite selection and update
	# the rotation controls before rebuilding the layer list.
	selected_row = null
	sync_rotation()

	# Remove existing rows
	for child in layer_list.get_children():
		child.queue_free()

	# Force the container to clear references
	await get_tree().process_frame

	# Add rows in the order received
	for asset in assets:
		print("Adding: ", asset.name)

		var layer_row = LAYER_ROW_SCENE.instantiate()

		layer_list.add_child(layer_row)

		layer_row.setup(asset)
		layer_row.asset_selected.connect(_on_asset_selected)

	print("Rows Populated: ", layer_list.get_child_count())

	print("Current UI Order:")

	for row in layer_list.get_children():
		if row.asset_node:
			print(row.asset_node.name, " : ", row.asset_node.z_index)


func _on_asset_selected(asset: Node) -> void:
	for row in layer_list.get_children():
		var is_selected = row.asset_node == asset

		row.set_selected(is_selected)

		if is_selected:
			selected_row = row

	print("Selected asset: ", asset.name)

	# Update the rotation controls to display the current rotation of the newly selected sprite.
	sync_rotation()

func update_layers() -> void:
	print("\nUPDATE_LAYERS CALLED")
	var rows = layer_list.get_children()

	print("Rows found: ", rows.size())

	for i in range(rows.size()):
		var row = rows[i]

		if row.asset_node == null:
			continue

		var asset = row.asset_node
		var new_z = rows.size() - 1 - i

		asset.z_index = new_z

	print("\nCurrent Layer Order:")

	for row in rows:
		if row.asset_node:
			print(row.asset_node.name, " : ", row.asset_node.z_index)

# Retrieve the selected sprite and verify that it still exists in the currently edited scene
func get_rotation_target() -> Node:
	if not is_instance_valid(selected_row):
		return null

	var asset = selected_row.asset_node
	var scene = EditorInterface.get_edited_scene_root()

	if not is_instance_valid(asset) or scene == null:
		return null

	if asset != scene and not scene.is_ancestor_of(asset):
		return null

	return asset


# Update the rotation and flip controls based on the currently selected sprite
func sync_rotation() -> void:
	var asset = get_rotation_target()
	var valid = SpriteRotate.can_rotate(asset)
	var angle = SpriteRotate.normalize(SpriteRotate.get_degrees(asset))

	rotation_slider.editable = valid
	degree_input.editable = valid
	reset_rotation.disabled = not valid

	rotation_slider.set_value_no_signal(angle)
	degree_input.set_value_no_signal(angle)

	# Enable or disable the flip buttons when a valid sprite is selected
	var flip_valid = SpriteFlip.can_flip(asset)
	flip_horizontal.disabled = not flip_valid
	flip_vertical.disabled = not flip_valid


# Apply rotation changes to the selected sprite and synchronize the rotation controls
func _on_rotation_changed(angle: float) -> void:
	var asset = get_rotation_target()

	if not SpriteRotate.can_rotate(asset):
		return

	var previous = SpriteRotate.get_degrees(asset)

	if is_equal_approx(previous, angle):
		return

	SpriteRotate.set_degrees(asset, angle,
		EditorInterface.get_editor_undo_redo(),
		EditorInterface.get_edited_scene_root())

	sync_rotation()
	print("Rotate: %s | %.1f° -> %.1f°" % [asset.name, previous, angle])
