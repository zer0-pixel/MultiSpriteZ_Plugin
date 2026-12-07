
@tool
extends Control
var selected_row: Node = null
const LAYER_ROW_SCENE = preload(
	"res://addons/MultiSpriteZ/UI/layer_row.tscn"
)

@onready var layer_list: VBoxContainer = $MarginContainer2/ScrollContainer/LayerList

func populate_layers(assets: Array[Node]):
	# Remove the old layer rows.
	for child in layer_list.get_children():
		layer_list.remove_child(child)
		child.queue_free()

	# Create a row for every asset found.
	for asset in assets:
		var layer_row = LAYER_ROW_SCENE.instantiate()
		layer_list.add_child(layer_row)
		layer_row.setup(asset)
		layer_row.asset_selected.connect(_on_asset_selected)

func _on_asset_selected(asset: Node) -> void:
	for row in layer_list.get_children():
		var is_selected = row.asset_node == asset
		row.set_selected(is_selected)

		if is_selected:
			selected_row = row
	print("Selected asset: ", asset.name)
