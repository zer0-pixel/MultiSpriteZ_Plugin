@tool
extends EditorPlugin

const UI_SCENE = preload(
    "res://addons/plugin/Multi_Sprite_Z_UI.tscn"
)

const LAYER_ROW_SCENE = preload(
    "res://addons/plugin/layer_row.tscn"
)

var dock: Control


var previous_scene: Node = null
var asset_finder = AssetFinder.new()

func _enter_tree():
	# Turns on process
	print("Multi Sprite Z Enabled")
	
	dock = UI_SCENE.instantiate()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	set_process(true)

func _exit_tree():
	# turns off process
	set_process(false)
	
	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()

func _process(_delta):
	var curr_scene = EditorInterface.get_edited_scene_root()

	# Ignore if the same scene
	if curr_scene == previous_scene:
		return
	
	previous_scene = curr_scene
	_populate_layers(curr_scene)

	if curr_scene == null:
		print("No Scene is open")
	else:
		print("Scene Detected", curr_scene.name)
		scan_scene(curr_scene)

func scan_scene(scene_root: Node):
	var assets = asset_finder.find_assets(scene_root)

	print("Found ", assets.size(), " assets" )
	for asset in assets:
		print(asset.name)
	
func _populate_layers(scene_root: Node) -> void:
	var layer_list := dock.get_node_or_null(
        "Layer Scroll/MarginContainer/Layer List" 
	) as VBoxContainer

	if layer_list == null:
		push_error("Layer List not found. Check its exact name and position under the UI root.")
		return

	print("Layer List found: ", layer_list.get_path())

	# Clear old rows.
	for child in layer_list.get_children():
		child.queue_free()

	if not is_instance_valid(scene_root):
		print("No scene root to scan.")
		return

	var assets: Array[Node] = asset_finder.find_assets(scene_root)
	print("Assets found: ", assets.size())

	for asset in assets:
		print("Creating row for: ", asset.name)

		var row: LayerRow = LAYER_ROW_SCENE.instantiate()
		layer_list.add_child(row)
		row.setup(asset)

	print("Rows in Layer List: ", layer_list.get_child_count())
