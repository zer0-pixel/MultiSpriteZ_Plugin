@tool
extends MarginContainer

var folder_contents
var expanded: bool = false

@onready var folder_name: Label = $HBoxContainer/Label
@onready var folder_icon: TextureRect = $HBoxContainer/FolderIcon
@onready var expand_button: Button = $HBoxContainer/ExpandButton

func _ready():
	expand_button.pressed.connect(_on_expand_pressed)

func setup_folder(folder):
	folder_contents = folder.duplicate(true)
	folder_name.text = folder["name"]
	folder_icon.texture = EditorInterface.get_editor_theme().get_icon("Folder", "EditorIcons")

func _on_expand_pressed():
	expanded = not expanded
	if expanded:
		expand_button.text = "v"
	else:
		expand_button.text = ">"
	update_folder_contents()

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return (
		data is MarginContainer
		and "asset_node" in data
		and get_global_rect().has_point(get_global_mouse_position())
	)

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var asset = data.asset_node

	# Prevent the same sprite from being added twice
	if asset in folder_contents["asset"]:
		return

	for row in get_parent().get_children():
		if row != self and "folder_contents" in row:
			row.folder_contents["asset"].erase(asset)

	folder_contents["asset"].append(asset)
	update_folder_contents()

	print("Added ", asset.name, " to ", folder_name.text)
	print("Folder contents: ", folder_contents["asset"])

# Position, indent, and display grouped sprite rows
func update_folder_contents():
	var layer_list = get_parent()
	var previous_row = self

	for row in layer_list.get_children():
		if "asset_node" in row:
			if row.asset_node in folder_contents["asset"]:
				var next_index = previous_row.get_index() + 1

				if row.get_index() < next_index:
					next_index -= 1

				layer_list.move_child(row, next_index)
				row.visible = expanded
				row.add_theme_constant_override("margin_left", 35)
				previous_row = row
