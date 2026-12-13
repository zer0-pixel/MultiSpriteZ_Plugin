@tool
extends PanelContainer

# Transform Menu: position, scale, rotation and flip for the selected layer.
#
# Every change previews live on the sprite. Save adds all of them to Godot's
# Undo history as one step (Ctrl + Z); Cancel puts the sprite back to how it
# was when you started editing. Built on the shared helper classes:
#   SpritePosition / SpriteScale  -> position and scale
#   SpriteRotate / SpriteFlip     -> rotation and flip
#   TransformCancel               -> Save / Cancel

@onready var target_label: Label = %TargetLabel

@onready var pos_x: SpinBox = %PosX
@onready var pos_y: SpinBox = %PosY

@onready var scale_x: SpinBox = %ScaleX
@onready var scale_y: SpinBox = %ScaleY
@onready var keep_ratio: CheckBox = %KeepRatio
@onready var reset_scale: Button = %ResetScale

@onready var rotation_slider: HSlider = %RotationSlider
@onready var degree_input: SpinBox = %DegreeInput
@onready var reset_rotation: Button = %ResetRotation

@onready var flip_horizontal: Button = %FlipHorizontal
@onready var flip_vertical: Button = %FlipVertical

@onready var save_button: Button = %SaveButton
@onready var cancel_button: Button = %CancelButton

# The layer (sprite) the menu is editing; set by the main UI with set_target()
var target: Node = null

# Remembers the sprite's original transform so Save/Cancel know what changed
var _session := TransformCancel.new()

# Last values shown in the fields, used to notice edits made elsewhere
# (dragging the sprite in the 2D view, the Inspector, Ctrl + Z)
var _last_values: Array = []


func _ready() -> void:
	# Don't run while this scene itself is open for editing in Godot
	if _is_being_edited():
		return

	var editor_theme := EditorInterface.get_editor_theme()
	reset_scale.icon = editor_theme.get_icon("Reload", "EditorIcons")
	reset_rotation.icon = editor_theme.get_icon("Reload", "EditorIcons")
	flip_horizontal.icon = editor_theme.get_icon("MirrorX", "EditorIcons")
	flip_vertical.icon = editor_theme.get_icon("MirrorY", "EditorIcons")

	# Position
	pos_x.value_changed.connect(_on_position_changed.bind(Vector2.AXIS_X))
	pos_y.value_changed.connect(_on_position_changed.bind(Vector2.AXIS_Y))

	# Scale
	scale_x.value_changed.connect(_on_scale_changed.bind(Vector2.AXIS_X))
	scale_y.value_changed.connect(_on_scale_changed.bind(Vector2.AXIS_Y))
	reset_scale.pressed.connect(_on_reset_scale)

	# Rotation
	rotation_slider.value_changed.connect(_on_rotation_changed)
	degree_input.value_changed.connect(_on_rotation_changed)
	reset_rotation.pressed.connect(_on_rotation_changed.bind(0.0))

	# Flip
	flip_horizontal.pressed.connect(_on_flip.bind(true))
	flip_vertical.pressed.connect(_on_flip.bind(false))

	# Save / Cancel
	save_button.pressed.connect(save_changes)
	cancel_button.pressed.connect(cancel_changes)

	sync_transform()


# Keep the fields in step with the sprite if it's changed outside the menu
func _process(_delta: float) -> void:
	if _is_being_edited() or not is_visible_in_tree():
		return
	if _read_values() != _last_values:
		sync_transform()


# ---------- Called by the main UI ----------

# Point the menu at a new layer (or null when nothing is selected).
# Unsaved edits on the previous layer are kept and added to Undo, not lost.
func set_target(node: Node) -> void:
	if node != target and _session.is_active():
		# Deferred: this can run in the middle of an Undo (e.g. undoing a delete
		# refreshes the layer list), and Godot can't add a new Undo step then.
		save_changes.call_deferred()
	target = node
	sync_transform()


# Save: add the previewed changes to Undo history as one step
func save_changes() -> void:
	_session.save(EditorInterface.get_editor_undo_redo(), self)
	sync_transform()


# Cancel: put the sprite back to how it was before editing
func cancel_changes() -> void:
	_session.cancel(self)
	sync_transform()


# Refresh every field from the sprite. Also called by Undo/Redo and TransformCancel.
func sync_transform() -> void:
	if not is_node_ready():
		return

	var valid := _is_valid(target)
	var pending := _session.is_active()

	for field in [pos_x, pos_y, scale_x, scale_y, degree_input]:
		field.editable = valid
	rotation_slider.editable = valid
	keep_ratio.disabled = not valid
	reset_scale.disabled = not valid
	reset_rotation.disabled = not valid

	var can_flip := SpriteFlip.can_flip(target)
	flip_horizontal.disabled = not can_flip
	flip_vertical.disabled = not can_flip

	save_button.disabled = not pending
	cancel_button.disabled = not pending

	if valid:
		target_label.text = "Editing: %s%s" % [target.name, "  (unsaved)" if pending else ""]
	else:
		target_label.text = "Select a layer to transform"

	var pos := SpritePosition.get_position(target)
	var scale_value := SpriteScale.get_scale(target)
	var angle := SpriteRotate.normalize(SpriteRotate.get_degrees(target))

	pos_x.set_value_no_signal(pos.x)
	pos_y.set_value_no_signal(pos.y)
	scale_x.set_value_no_signal(scale_value.x)
	scale_y.set_value_no_signal(scale_value.y)
	rotation_slider.set_value_no_signal(angle)
	degree_input.set_value_no_signal(angle)

	_last_values = _read_values()


# ---------- Field handlers ----------

func _on_position_changed(value: float, axis: int) -> void:
	if not _start_edit():
		return
	SpritePosition.set_axis(target, axis, value)
	sync_transform()


func _on_scale_changed(value: float, axis: int) -> void:
	if not _start_edit():
		return
	# With "Keep ratio" on, the other axis follows so the sprite doesn't stretch
	SpriteScale.set_axis(target, axis, value, keep_ratio.button_pressed)
	sync_transform()


func _on_reset_scale() -> void:
	if not _start_edit():
		return
	SpriteScale.reset(target)
	sync_transform()


func _on_rotation_changed(angle: float) -> void:
	if not _start_edit():
		return
	SpriteRotate.set_degrees(target, angle)
	sync_transform()


func _on_flip(horizontal: bool) -> void:
	if not SpriteFlip.can_flip(target) or not _start_edit():
		return
	SpriteFlip.flip(target, horizontal)
	sync_transform()


# ---------- Helpers ----------

# Snapshot the sprite before its first change, so Save/Cancel have a "before"
func _start_edit() -> bool:
	if not _is_valid(target):
		return false
	if not _session.is_active():
		_session.capture(target)
	return true


func _is_valid(node) -> bool:
	return SpritePosition.can_move(node)


func _read_values() -> Array:
	if not _is_valid(target):
		return []
	return [target.position, target.scale, target.rotation_degrees]


func _is_being_edited() -> bool:
	if not is_inside_tree():
		return false
	var root := get_tree().edited_scene_root
	return root != null and (root == self or root.is_ancestor_of(self))
