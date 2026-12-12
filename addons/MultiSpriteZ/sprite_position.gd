@tool
extends RefCounted
class_name SpritePosition

# Move the selected sprite (Position, part of the Transform menu).
#
# Works on every asset type AssetFinder returns: Node2D-based sprites
# (Sprite2D, AnimatedSprite2D, Polygon2D) and Control-based ones
# (TextureRect, NinePatchRect). All changes go through Undo/Redo when an
# undo_redo manager is passed in, so Ctrl + Z works like any other edit.

# Undo/Redo calls this method on refresh_target (the plugin UI) after every
# do/undo so the menu's fields always show the sprite's real position.
const REFRESH_METHOD := "sync_transform"


# Check if the selected sprite has a position we can edit.
static func can_move(node) -> bool:
	return is_instance_valid(node) and (node is Node2D or node is Control)


# Read the sprite's position (relative to its parent, same as the Inspector).
static func get_position(node) -> Vector2:
	if not can_move(node):
		return Vector2.ZERO
	return node.position


# Move the sprite to an exact position.
static func set_position(node, new_position: Vector2, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_move(node):
		return
	if node.position.is_equal_approx(new_position):
		return
	_commit(node, new_position, undo_redo, context, refresh_target)


# Change only one axis (used by the X and Y number fields in the menu).
# axis is Vector2.AXIS_X or Vector2.AXIS_Y.
static func set_axis(node, axis: int, value: float, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_move(node):
		return
	var new_position: Vector2 = node.position
	new_position[axis] = value
	set_position(node, new_position, undo_redo, context, refresh_target)


# Move the sprite by an offset instead of to an exact spot (e.g. nudge buttons).
static func nudge(node, offset: Vector2, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_move(node):
		return
	set_position(node, node.position + offset, undo_redo, context, refresh_target)


# Internal helper that applies the change, with Undo/Redo when available.
# MERGE_ENDS folds a run of edits on the same sprite (like dragging a slider
# or holding a spin box arrow) into a single Undo step.
static func _commit(node, new_position: Vector2, undo_redo, context: Object, refresh_target: Object) -> void:
	if undo_redo == null:
		node.position = new_position
		_refresh(refresh_target)
		return

	var action_name: String = "MultiSprite Z: Move %s" % node.name
	# EditorUndoRedoManager takes the scene as a 3rd argument so the action
	# lands in that scene's history. Plain UndoRedo (used by the test) doesn't.
	if context != null:
		undo_redo.create_action(action_name, UndoRedo.MERGE_ENDS, context)
	else:
		undo_redo.create_action(action_name, UndoRedo.MERGE_ENDS)
	undo_redo.add_do_property(node, "position", new_position)
	undo_redo.add_undo_property(node, "position", node.position)
	if refresh_target != null and refresh_target.has_method(REFRESH_METHOD):
		undo_redo.add_do_method(refresh_target, REFRESH_METHOD)
		undo_redo.add_undo_method(refresh_target, REFRESH_METHOD)
	undo_redo.commit_action()


static func _refresh(refresh_target: Object) -> void:
	if refresh_target != null and refresh_target.has_method(REFRESH_METHOD):
		refresh_target.call(REFRESH_METHOD)
