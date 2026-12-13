@tool
extends Control

var selected_row: Node = null

# Store the sprite awaiting deletion confirmation
var pending_delete: Node = null

var folders = FolderLayer.new()

const LAYER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/layer_row.tscn")
const FOLDER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/folder_row.tscn")
@onready var layer_list: VBoxContainer = \
	$MarginContainer2/ScrollContainer/LayerList

# Transform Menu (position, scale, rotation, flip) and the button that opens it.
# Rotation and flip now live inside the menu (UI/transform_menu.tscn), which
# still uses SpriteRotate and SpriteFlip to do the work.
@onready var transform_button: Button = %TransformButton
@onready var transform_menu = %TransformMenu

# Declare variables to access the Delete button and confirmation dialog
@onready var delete_button: Button = %DeleteButton
@onready var delete_confirmation: ConfirmationDialog = %DeleteConfirmation


# Initialize the rotation, flip, and delete controls & connect them to their respective functions
func _ready() -> void:
	# Folders
	get_folders()
	# Assign the Godot editor's delete icon to the Delete button
	delete_button.icon = EditorInterface.get_editor_theme().get_icon("Remove", "EditorIcons")

	# The Transform button opens/closes the Transform Menu.
	# Closing it keeps any unsaved changes (they go into Undo history).
	transform_button.icon = EditorInterface.get_editor_theme().get_icon("ToolMove", "EditorIcons")
	transform_button.toggled.connect(_on_transform_toggled)

	# Connect the Delete button to the function that removes the selected layer and sprite
	delete_button.pressed.connect(_on_delete_pressed)

	# Delete the selected layer only when the user confirms the deletion
	delete_confirmation.confirmed.connect(_on_delete_confirmed)


# Keep the plugin's selected layer in step with Godot's own selection
# (Scene panel / 2D view), so edits always go to the sprite you picked.
# Checked every frame; it only does work when the selection actually changes.
var _last_editor_selection: Array = []

func _process(_delta: float) -> void:
	# Skip while this UI scene itself is open for editing in Godot
	var edited_root = get_tree().edited_scene_root
	if edited_root != null and (edited_root == self or edited_root.is_ancestor_of(self)):
		return

	var nodes: Array = EditorInterface.get_selection().get_selected_nodes()
	if nodes != _last_editor_selection:
		_last_editor_selection = nodes
		_on_editor_selection_changed()

# Folder Creation
func get_folders():
	print("Folder is calling")
	var folder = folders.create_folder("test")
	print("Folder: ", folder["name"])
	var folder_row = FOLDER_ROW_SCENE.instantiate()
	layer_list.add_child(folder_row)
	folder_row.setup_folder(folder)
	

func populate_layers(assets: Array[Node]) -> void:
	print("\nPOPULATING LAYERS")

	# Clear the previous sprite selection & update the transform menu and delete button before rebuilding the layer list
	selected_row = null
	sync_selection()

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

	# Re-select the layer for whatever is selected in Godot after rebuilding the list
	_on_editor_selection_changed()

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

	# Point the transform menu and delete button at the newly selected sprite.
	sync_selection()

	# Also select it in Godot (Scene panel, 2D view, Inspector) so both always match
	var selection := EditorInterface.get_selection()
	var current := selection.get_selected_nodes()
	if not (current.size() == 1 and current[0] == asset):
		selection.clear()
		selection.add_node(asset)
		EditorInterface.edit_node(asset)


# When something is selected in Godot's Scene panel or 2D view, select the
# matching layer in the plugin. If it isn't a layer, or several things are
# selected, the plugin selects nothing so no edit lands on the wrong sprite.
func _on_editor_selection_changed() -> void:
	var nodes := EditorInterface.get_selection().get_selected_nodes()
	var asset: Node = nodes[0] if nodes.size() == 1 else null

	selected_row = null
	for row in layer_list.get_children():
		if not "asset_node" in row:
			continue  # not a layer row (e.g. a folder row)
		var is_selected: bool = asset != null and row.asset_node == asset
		row.set_selected(is_selected)
		if is_selected:
			selected_row = row

	if selected_row != null:
		print("Selected in editor: ", asset.name)

	sync_selection()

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


# Update the transform menu and delete button based on the currently selected sprite
func sync_selection() -> void:
	var asset = get_rotation_target()

	# The transform menu handles position, scale, rotation, and flip for this sprite
	transform_menu.set_target(asset)

	# Enable the Delete button when a valid layer is selected
	delete_button.disabled = not LayerDelete.can_delete(asset) or asset == EditorInterface.get_edited_scene_root()


# Show or hide the transform menu; closing it keeps any unsaved changes
func _on_transform_toggled(is_open: bool) -> void:
	transform_menu.visible = is_open
	if not is_open:
		transform_menu.save_changes()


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

	# Keep any unsaved transform changes first so Undo restores them in the right order
	transform_menu.save_changes()

	# Delete the layer and sprite with Undo/Redo support
	LayerDelete.delete_layer(asset, EditorInterface.get_editor_undo_redo(), self)

# Refresh the layer list after deleting or restoring a sprite
func refresh_layers() -> void:
	var scene = EditorInterface.get_edited_scene_root()
	if scene == null:
		return

	var assets = AssetFinder.new().find_assets(scene)
	populate_layers(LayerSort.new().asset_sort(assets) if not assets.is_empty() else assets)
