@tool
extends PanelContainer
class_name LayerRow

@onready var node_name_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/NodeName

var asset_node: Node


func setup(node: Node) -> void:
	asset_node = node
	node_name_label.text = node.name
