#Helper Class
@tool
extends RefCounted
class_name LayerLabel

const META_KEY := "multisprite_label"

#Reads label of layer to display in UI
static func get_label(node: Node) -> String:
	if not is_instance_valid(node):
		return ""
	if node.has_meta(META_KEY):
		return str(node.get_meta(META_KEY))
	return ""

#Sets the layer label when given the Node and name (string) provided by user, 
#otherwise cleans up input if UndoRedoManager is passed in
static func set_label(node: Node, text: String, undo_redo: EditorUndoRedoManager = null) -> void:
	if not is_instance_valid(node):
		return
	var trimmed := text.strip_edges()
	var old_label := get_label(node)
	if old_label == trimmed:
		return
	if undo_redo == null:
		_apply(node, trimmed)
		return
	undo_redo.create_action("MultiSprite Z: Label %s" % node.name)
	undo_redo.add_do_method(LayerLabel, "_apply", node, trimmed)
	undo_redo.add_undo_method(LayerLabel, "_apply", node, old_label)
	undo_redo.commit_action()

#Internal helper that writes/deletes the metadata on the Node
static func _apply(node: Node, text: String) -> void:
	if text.is_empty():
		if node.has_meta(META_KEY):
			node.remove_meta(META_KEY)
	else:
		node.set_meta(META_KEY, text)
