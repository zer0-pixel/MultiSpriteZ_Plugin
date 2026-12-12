@tool
extends Control

var selected_row: Node = null

# Store the sprite awaiting deletion confirmation
var pending_delete: Node = null

var folders = FolderLayer.new()
var folder_count: int = 0
var current_scene: Node = null

const LAYER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/layer_row.tscn")
const FOLDER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/folder_row.tscn")
@onready var layer_list: VBoxContainer = \
	$MarginContainer2/ScrollContainer/LayerList

# Declare variables to access and update the rotation UI controls for the selected sprite
@onready var rotation_slider: HSlider = %RotationSlider
@onready var degree_input: SpinBox = %DegreeInput
@onready var reset_rotation: Button = %ResetRotation

# Declare variables to access and update the horizontal and vertical flip buttons
@onready var flip_horizontal: Button = %FlipHorizontal
@onready var flip_vertical: Button = %FlipVertical

# Declare variables to access the Delete button and confirmation dialog
@onready var delete_button: Button = %DeleteButton
@onready var delete_confirmation: ConfirmationDialog = %DeleteConfirmation

# Declare a variable to access the Create Folder button
@onready var create_folder_button: Button = %CreateFolderButton

# Initialize the rotation, flip, and delete controls & connect them to their respective functions
func _ready() -> void:
	# Connect the Create Folder button to the folder creation function
	create_folder_button.pressed.connect(get_folders)


	# Connect the rotation UI controls to the rotation function to detect and apply changes made by the user
	rotation_slider.value_changed.connect(_on_rotation_changed)
	degree_input.value_changed.connect(_on_rotation_changed)
	reset_rotation.pressed.connect(func(): _on_rotation_changed(0.0))

	# Connect the flip buttons to the flip function to apply the selected direction to the sprite
	flip_horizontal.pressed.connect(func(): SpriteFlip.flip(get_rotation_target(), true))
	flip_vertical.pressed.connect(func(): SpriteFlip.flip(get_rotation_target(), false))

	# Assign the Godot editor's delete icon to the Delete button
	delete_button.icon = EditorInterface.get_editor_theme().get_icon("Remove", "EditorIcons")

	# Assign the Godot editor's folder icon to the Create Folder button
	create_folder_button.icon = EditorInterface.get_editor_theme().get_icon("FolderCreate", "EditorIcons")

	# Assign the Godot editor's icons to the reset rotation and flip buttons
	reset_rotation.icon = EditorInterface.get_editor_theme().get_icon("Reload", "EditorIcons")
	flip_horizontal.icon = EditorInterface.get_editor_theme().get_icon("MirrorX", "EditorIcons")
	flip_vertical.icon = EditorInterface.get_editor_theme().get_icon("MirrorY", "EditorIcons")

	# Connect the Delete button to the function that removes the selected layer and sprite
	delete_button.pressed.connect(_on_delete_pressed)

	# Delete the selected layer only when the user confirms the deletion
	delete_confirmation.confirmed.connect(_on_delete_confirmed)

# Folder Creation
func get_folders():
	print("Folder is calling")
	folder_count += 1
	var folder = folders.create_folder("Folder " + str(folder_count))
	var folder_row = FOLDER_ROW_SCENE.instantiate()
	layer_list.add_child(folder_row)
	# Place the new folder after existing folders and their sprites
	var insert_index = 0
	for row in layer_list.get_children():
		if row == folder_row:
			continue
		if "folder_contents" in row:
			insert_index = row.get_index() + 1
		elif "asset_node" in row:
			if row.has_theme_constant_override("margin_left"):
				insert_index = row.get_index() + 1
	layer_list.move_child(folder_row, insert_index)
	folder_row.setup_folder(folder)
	

func populate_layers(assets: Array[Node]) -> void:
	print("\nPOPULATING LAYERS")

	# Clear the previous sprite selection & update the rotation controls before rebuilding the layer list
	selected_row = null
	sync_rotation()

	# Check whether the user switched to a different scene
	var scene = EditorInterface.get_edited_scene_root()

	# Remove sprite rows, but preserve folders in the same scene
	for child in layer_list.get_children():
		if scene != current_scene or "asset_node" in child:
			child.queue_free()

	current_scene = scene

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
		# Skip folder rows when displaying the sprite layer order
		if "asset_node" in row and row.asset_node:
			print(row.asset_node.name, " : ", row.asset_node.z_index)


func _on_asset_selected(asset: Node) -> void:
	for row in layer_list.get_children():
		# Skip folder rows when selecting a sprite
		if not "asset_node" in row:
			continue
		var is_selected = row.asset_node == asset

		row.set_selected(is_selected)

		if is_selected:
			selected_row = row

	print("Selected asset: ", asset.name)

	# Update the rotation controls to display the current rotation of the newly selected sprite.
	sync_rotation()

func update_layers() -> void:
	print("\nUPDATE_LAYERS CALLED")
	# Only include sprite rows when updating the layer order
	var rows = layer_list.get_children().filter(func(row): return "asset_node" in row)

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


# Update the rotation, flip, and delete controls based on the currently selected sprite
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

	# Enable the Delete button when a valid layer is selected
	delete_button.disabled = not LayerDelete.can_delete(asset) or asset == EditorInterface.get_edited_scene_root()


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


# Display a confirmation dialog before deleting the selected layer and sprite
func _on_delete_pressed() -> void:
	var asset = get_rotation_target()

	if delete_button.disabled or not LayerDelete.can_delete(asset):
		return

	# Store the selected sprite to ensure the correct sprite is deleted upon confirmation
	pending_delete = asset
	
	# Display a warning message with the selected sprite's name and available undo options
	delete_confirmation.dialog_text = "Are you sure you want to delete the \"%s\" layer and its associated sprite?\n\nYou can restore the deleted layer and sprite using Godot's Undo option (Scene > Undo) or by pressing Ctrl + Z (Cmd + Z on macOS)." % asset.name
	delete_confirmation.popup_centered()


# Delete the stored sprite after the user confirms the deletion
func _on_delete_confirmed() -> void:
	var asset = pending_delete
	pending_delete = null

	# Verify that the sprite still belongs to the current scene
	var scene = EditorInterface.get_edited_scene_root()
	if not LayerDelete.can_delete(asset) or scene == null:
		return

	if asset == scene or not scene.is_ancestor_of(asset):
		return

	# Delete the layer and sprite with Undo/Redo support
	LayerDelete.delete_layer(asset, EditorInterface.get_editor_undo_redo(), self)

# Refresh the layer list after deleting or restoring a sprite
func refresh_layers() -> void:
	var scene = EditorInterface.get_edited_scene_root()
	if scene == null:
		return

	var assets = AssetFinder.new().find_assets(scene)
	populate_layers(LayerSort.new().asset_sort(assets) if not assets.is_empty() else assets)


	
	
