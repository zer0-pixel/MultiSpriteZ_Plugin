#Helper Class
@tool
extends RefCounted
class_name LayerLock

const LOCK_META := "_edit_lock_"

#Verifies that the node/sprite can be locked (Hasn't been deleted and inherits Node2D/Control for _edit_lock_; Returns boolean
static func can_lock(node: Node) -> bool:
	return is_instance_valid(node) and (node is Node2D or node is Control)

#Checks if the node is already locked; Returns boolean
static func is_locked(node: Node) -> bool:
	if not can_lock(node):
		return false
	return bool(node.get_meta(LOCK_META, false))

#Convenience wrapper for UI Toggle
static func toggle_lock(node: Node, undo_redo: EditorUndoRedoManager = null, refresh_target: Object = null) -> void:
	set_locked(node, not is_locked(node), undo_redo, refresh_target)

#Applies the lock state and records it in Godot's Undo/Redo History if no undo_redo is passed in then it applies the lock/unlock
static func set_locked(node: Node, locked: bool, undo_redo: EditorUndoRedoManager = null, refresh_target: Object = null) -> void:
	if not can_lock(node):
		return
	var current := is_locked(node)
	if current == locked:
		return
	if undo_redo == null:
		_apply(node, locked, refresh_target)
		return
	var action_name := "MultiSprite Z: %s %s" % ["Lock" if locked else "Unlock", node.name]
	undo_redo.create_action(action_name)
	undo_redo.add_do_method(LayerLock, "_apply", node, locked, refresh_target)
	undo_redo.add_undo_method(LayerLock, "_apply", node, current, refresh_target)
	undo_redo.commit_action()

#Internal Helper that actually modifies the node and updates the UI; Unlocking removes metadata to keep the scene file clean
static func _apply(node: Node, locked: bool, refresh_target: Object = null) -> void:
	if not is_instance_valid(node):
		return
	if locked:
		node.set_meta(LOCK_META, true)
	elif node.has_meta(LOCK_META):
		node.remove_meta(LOCK_META)
		
	if refresh_target != null and refresh_target.has_method("sync_lock_state"):
		refresh_target.sync_lock_state()
