# Helper Class
@tool
extends RefCounted
class_name TransformCancel

var _target: Node = null
var _snapshot: Dictionary = {}
var _active: bool = false

#Checks if the node supports transform operations
static func can_transform(node: Node) -> bool:
	return is_instance_valid(node) and (node is Node2D or node is Control)

#Captures the original position, scale, rotation, and flip state before previewing and saves it to _snapshot
func capture(node: Node) -> bool:
	if not can_transform(node):
		return false

	_target = node
	_snapshot.clear()

	_snapshot["position"] = node.position #placeholder
	_snapshot["scale"] = node.scale #placeholder
	_snapshot["rotation_degrees"] = node.rotation_degrees

	if node is Sprite2D or node is AnimatedSprite2D:
		_snapshot["flip_h"] = node.flip_h
		_snapshot["flip_v"] = node.flip_v

	_active = true
	return true


#Returns true while a transform preview session is in progress
func is_active() -> bool:
	return _active and is_instance_valid(_target)

#Reverts all previewed changes back to the original state (Transform Cancel)
func cancel(refresh_target: Object = null) -> void:
	if is_active():
		for prop in _snapshot:
			_target.set(prop, _snapshot[prop])

		if refresh_target != null and refresh_target.has_method("sync_transform"):
			refresh_target.sync_transform()

	_clear()


#Commits the previewed changes to Godot's Undo/Redo history (Transform Save)
func save(undo_redo: EditorUndoRedoManager = null, refresh_target: Object = null) -> void:
	if not is_active():
		_clear()
		return

	var changed_props: Array[String] = []
	for prop in _snapshot:
		if _target.get(prop) != _snapshot[prop]:
			changed_props.append(prop)

	if not changed_props.is_empty(): #If any changes were made
		if undo_redo != null:
			undo_redo.create_action("MultiSprite Z: Transform %s" % _target.name)
			for prop in changed_props:
				undo_redo.add_do_property(_target, prop, _target.get(prop))
				undo_redo.add_undo_property(_target, prop, _snapshot[prop])
			if refresh_target != null and refresh_target.has_method("sync_transform"):
				undo_redo.add_do_method(refresh_target, "sync_transform")
				undo_redo.add_undo_method(refresh_target, "sync_transform")
			undo_redo.commit_action()
		elif refresh_target != null and refresh_target.has_method("sync_transform"):
			refresh_target.sync_transform()

	_clear()


#Resets internal tracking state
func _clear() -> void:
	_target = null
	_snapshot.clear()
	_active = false
