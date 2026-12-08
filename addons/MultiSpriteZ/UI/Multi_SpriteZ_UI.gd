@tool
extends Control

var selected_row: Node = null

const LAYER_ROW_SCENE = preload("res://addons/MultiSpriteZ/UI/layer_row.tscn")

@onready var layer_list: VBoxContainer = \
	$MarginContainer2/ScrollContainer/LayerList


func populate_layers(assets: Array[Node]) -> void:
	print("\nPOPULATING LAYERS")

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
