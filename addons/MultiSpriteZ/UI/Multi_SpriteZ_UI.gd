
@tool
extends Control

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


func _on_asset_selected(asset: Node):
	print("Selected asset: ", asset.name)
