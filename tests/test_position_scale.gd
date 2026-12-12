extends SceneTree

# Quick checks for SpritePosition and SpriteScale (no editor needed).
# Run from the repo folder:
#   godot --headless --path . -s res://tests/test_position_scale.gd

const Pos = preload("res://addons/MultiSpriteZ/sprite_position.gd")
const Scl = preload("res://addons/MultiSpriteZ/sprite_scale.gd")

var failures := 0


func _init() -> void:
	var sprite := Sprite2D.new()
	sprite.name = "TestSprite"
	var rect := TextureRect.new()
	var plain := Node.new()

	# --- Position ---
	check(Pos.can_move(sprite), "Sprite2D can move")
	check(Pos.can_move(rect), "TextureRect (Control) can move")
	check(not Pos.can_move(plain), "plain Node cannot move")
	check(not Pos.can_move(null), "null cannot move")

	Pos.set_position(sprite, Vector2(100, 50))
	check(sprite.position == Vector2(100, 50), "set_position")
	Pos.set_axis(sprite, Vector2.AXIS_X, 300)
	check(sprite.position == Vector2(300, 50), "set_axis X keeps Y")
	Pos.set_axis(sprite, Vector2.AXIS_Y, -20)
	check(sprite.position == Vector2(300, -20), "set_axis Y keeps X")
	Pos.nudge(sprite, Vector2(5, 5))
	check(sprite.position == Vector2(305, -15), "nudge adds offset")
	Pos.set_position(rect, Vector2(12, 34))
	check(rect.position == Vector2(12, 34), "set_position on Control")

	# --- Scale ---
	check(Scl.sanitize(Vector2(0, -0.001)) == Vector2(Scl.MIN_SCALE, -Scl.MIN_SCALE), "sanitize keeps sign, blocks zero")
	check(Scl.scaled_axis(Vector2(2, 1), Vector2.AXIS_X, 4, true) == Vector2(4, 2), "keep ratio doubles Y")
	check(Scl.scaled_axis(Vector2(2, 1), Vector2.AXIS_Y, 3, false) == Vector2(2, 3), "no ratio changes one axis")

	Scl.set_scale(sprite, Vector2(2, 3))
	check(sprite.scale == Vector2(2, 3), "set_scale")
	Scl.set_axis(sprite, Vector2.AXIS_X, 4, true)
	check(sprite.scale == Vector2(4, 6), "set_axis with ratio")
	Scl.set_scale(sprite, Vector2.ZERO)
	check(sprite.scale == Vector2(Scl.MIN_SCALE, Scl.MIN_SCALE), "zero scale clamped")
	Scl.reset(sprite)
	check(sprite.scale == Vector2.ONE, "reset to (1, 1)")

	# --- Undo/Redo (plain UndoRedo stands in for the editor's manager) ---
	var ur := UndoRedo.new()
	sprite.position = Vector2.ZERO
	Pos.set_position(sprite, Vector2(10, 0), ur)
	Pos.set_position(sprite, Vector2(20, 0), ur)  # merged with the step above
	Pos.set_position(sprite, Vector2(30, 0), ur)
	check(sprite.position == Vector2(30, 0), "undoable move applied")
	ur.undo()
	check(sprite.position == Vector2.ZERO, "one undo reverts a run of moves")
	ur.redo()
	check(sprite.position == Vector2(30, 0), "redo re-applies")

	Scl.set_scale(sprite, Vector2(5, 5), ur)
	ur.undo()
	check(sprite.scale == Vector2.ONE, "undo scale")

	var before := ur.get_history_count()
	Scl.set_scale(sprite, Vector2.ONE, ur)
	check(ur.get_history_count() == before, "no-op change adds no undo step")

	ur.free()
	sprite.free()
	rect.free()
	plain.free()

	print("\n%s" % ("ALL TESTS PASSED" if failures == 0 else "%d TEST(S) FAILED" % failures))
	quit(1 if failures > 0 else 0)


func check(ok: bool, label: String) -> void:
	print(("  PASS  " if ok else "  FAIL  ") + label)
	if not ok:
		failures += 1
