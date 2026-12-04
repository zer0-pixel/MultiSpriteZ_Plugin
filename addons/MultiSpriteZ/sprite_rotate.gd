@tool
extends RefCounted
class_name SpriteRotate

# Rotate the selected sprite (UC8, Joshua).


static func can_rotate(node) -> bool:
	return is_instance_valid(node) and (node is Node2D or node is Control)


static func get_degrees(node) -> float:
	if not can_rotate(node):
		return 0.0
	return node.rotation_degrees


static func normalize(degrees: float) -> float:
	var d: float = fmod(degrees, 360.0)
	if d > 180.0:
		d -= 360.0
	elif d < -180.0:
		d += 360.0
	return d


static func set_degrees(node, degrees: float, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_rotate(node):
		return
	if undo_redo == null:
		node.rotation_degrees = degrees
		return

	undo_redo.create_action("MultiSprite Z: Rotate %s" % node.name, UndoRedo.MERGE_ENDS, context)
	undo_redo.add_do_property(node, "rotation_degrees", degrees)
	undo_redo.add_undo_property(node, "rotation_degrees", node.rotation_degrees)
	if refresh_target != null:
		undo_redo.add_do_method(refresh_target, "sync_rotate")
		undo_redo.add_undo_method(refresh_target, "sync_rotate")
	undo_redo.commit_action()
