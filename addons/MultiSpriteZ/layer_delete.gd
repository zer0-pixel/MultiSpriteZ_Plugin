@tool
extends RefCounted
class_name LayerDelete

# Delete the selected layer and its associated sprite
static func can_delete(node: Node) -> bool:
	return is_instance_valid(node) and node.get_parent() != null


# Remove the selected sprite from the scene and allow the user to undo the deletion
static func delete_layer(node: Node, undo_redo, ui: Control) -> void:
	if not can_delete(node):
		return

	var parent = node.get_parent()
	var index = node.get_index()
	var owner = node.owner

	undo_redo.create_action("Delete Sprite: %s" % node.name)

	undo_redo.add_do_method(parent, "remove_child", node)

	undo_redo.add_undo_method(parent, "add_child", node)
	undo_redo.add_undo_method(parent, "move_child", node, index)
	undo_redo.add_undo_property(node, "owner", owner)
	undo_redo.add_undo_reference(node)

	# Refresh the layer list after deletion, undo, or redo
	undo_redo.add_do_method(ui, "refresh_layers")
	undo_redo.add_undo_method(ui, "refresh_layers")

	undo_redo.commit_action()