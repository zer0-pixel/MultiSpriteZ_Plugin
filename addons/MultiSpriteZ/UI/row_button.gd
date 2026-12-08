@tool
extends Button

func _get_drag_data(_at_position: Vector2) -> Variant:
	var row := get_parent() as Control

	var preview := row.duplicate() as Control
	preview.size = row.size
	preview.custom_minimum_size = row.size
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

	set_drag_preview(preview)
	return row

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var target_row = get_parent()

	return (
		data is MarginContainer
		and data != target_row
		and data.get_parent() == target_row.get_parent()
	)

func _drop_data(at_position: Vector2, data: Variant) -> void:
	var source_row = data as MarginContainer
	var target_row = get_parent()

	if source_row == null:
		return

	var layer_list = target_row.get_parent()
	var target_index = target_row.get_index()

	if at_position.y > size.y / 2.0:
		target_index += 1

	if source_row.get_index() < target_index:
		target_index -= 1

	layer_list.move_child(source_row, target_index)

	var ui = layer_list.get_parent().get_parent().get_parent()
	if ui.has_method("update_layers"):
		ui.update_layers()
		print("row moved")
