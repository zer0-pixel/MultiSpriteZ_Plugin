@tool
extends RefCounted
class_name SpriteScale

# Resize the selected sprite (Scale, part of the Transform menu).
#
# Works on every asset type AssetFinder returns: Node2D-based sprites
# (Sprite2D, AnimatedSprite2D, Polygon2D) and Control-based ones
# (TextureRect, NinePatchRect). All changes go through Undo/Redo when an
# undo_redo manager is passed in, so Ctrl + Z works like any other edit.

# Undo/Redo calls this method on refresh_target (the plugin UI) after every
# do/undo so the menu's fields always show the sprite's real scale.
const REFRESH_METHOD := "sync_transform"

# Smallest size allowed on each axis. A scale of 0 makes the sprite vanish
# and breaks "keep aspect ratio" math, so we never go below this.
const MIN_SCALE := 0.01

const DEFAULT_SCALE := Vector2.ONE


# Check if the selected sprite has a scale we can edit.
static func can_scale(node) -> bool:
	return is_instance_valid(node) and (node is Node2D or node is Control)


# Read the sprite's scale (1 = original size, 2 = double, 0.5 = half).
static func get_scale(node) -> Vector2:
	if not can_scale(node):
		return DEFAULT_SCALE
	return node.scale


# Keep each axis at least MIN_SCALE away from zero. The sign is kept so a
# sprite that was mirrored with a negative scale in the Inspector stays mirrored.
static func sanitize(value: Vector2) -> Vector2:
	return Vector2(_clamp_axis(value.x), _clamp_axis(value.y))


# Work out a new scale when one axis changes. With keep_ratio on, the other
# axis grows or shrinks by the same factor so the sprite doesn't stretch.
static func scaled_axis(current: Vector2, axis: int, value: float, keep_ratio: bool) -> Vector2:
	current = sanitize(current)
	value = _clamp_axis(value)
	var result := current
	if keep_ratio:
		var other: int = Vector2.AXIS_Y if axis == Vector2.AXIS_X else Vector2.AXIS_X
		var factor: float = value / current[axis]
		result[other] = current[other] * factor
	result[axis] = value
	return sanitize(result)


# Set the sprite to an exact scale.
static func set_scale(node, new_scale: Vector2, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_scale(node):
		return
	new_scale = sanitize(new_scale)
	if node.scale.is_equal_approx(new_scale):
		return
	_commit(node, new_scale, undo_redo, context, refresh_target)


# Change one axis (used by the X and Y number fields in the menu).
# axis is Vector2.AXIS_X or Vector2.AXIS_Y.
static func set_axis(node, axis: int, value: float, keep_ratio: bool = false, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	if not can_scale(node):
		return
	set_scale(node, scaled_axis(node.scale, axis, value, keep_ratio), undo_redo, context, refresh_target)


# Put the sprite back to its original size (1, 1).
static func reset(node, undo_redo = null, context: Object = null, refresh_target: Object = null) -> void:
	set_scale(node, DEFAULT_SCALE, undo_redo, context, refresh_target)


static func _clamp_axis(v: float) -> float:
	if absf(v) >= MIN_SCALE:
		return v
	return -MIN_SCALE if v < 0.0 else MIN_SCALE


# Internal helper that applies the change, with Undo/Redo when available.
# MERGE_ENDS folds a run of edits on the same sprite (like dragging a slider
# or holding a spin box arrow) into a single Undo step.
static func _commit(node, new_scale: Vector2, undo_redo, context: Object, refresh_target: Object) -> void:
	if undo_redo == null:
		node.scale = new_scale
		_refresh(refresh_target)
		return

	var action_name: String = "MultiSprite Z: Scale %s" % node.name
	# EditorUndoRedoManager takes the scene as a 3rd argument so the action
	# lands in that scene's history. Plain UndoRedo (used by the test) doesn't.
	if context != null:
		undo_redo.create_action(action_name, UndoRedo.MERGE_ENDS, context)
	else:
		undo_redo.create_action(action_name, UndoRedo.MERGE_ENDS)
	undo_redo.add_do_property(node, "scale", new_scale)
	undo_redo.add_undo_property(node, "scale", node.scale)
	if refresh_target != null and refresh_target.has_method(REFRESH_METHOD):
		undo_redo.add_do_method(refresh_target, REFRESH_METHOD)
		undo_redo.add_undo_method(refresh_target, REFRESH_METHOD)
	undo_redo.commit_action()


static func _refresh(refresh_target: Object) -> void:
	if refresh_target != null and refresh_target.has_method(REFRESH_METHOD):
		refresh_target.call(REFRESH_METHOD)
