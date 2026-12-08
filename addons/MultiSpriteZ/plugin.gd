@tool
extends EditorPlugin


var previous_scene: Node = null
var asset_finder = AssetFinder.new()
var layer_sort = LayerSort.new()

const UI_SCENE = preload("res://addons/MultiSpriteZ/UI/Multi_Sprite_Z.tscn")
var plugin_ui: Control = null

func _enter_tree():
	# Turns on process
	print("Multi Sprite Z Enabled")
	plugin_ui = UI_SCENE.instantiate()
	plugin_ui.name = "Multi Sprite Z"
	
	add_control_to_dock(
		DOCK_SLOT_RIGHT_UL, plugin_ui
	)
	
	set_process(true)

func _exit_tree():
	# turns off process
	set_process(false)
	if plugin_ui != null:
		remove_control_from_docks(plugin_ui)
		plugin_ui.queue_free()
		plugin_ui = null

func _process(_delta):
	var curr_scene = EditorInterface.get_edited_scene_root()

	# Ignore if the same scene
	if curr_scene == previous_scene:
		return
	
	previous_scene = curr_scene
	if curr_scene == null:
		print("No Scene is open")
	else:
		print("\nScene Detected", curr_scene.name)
		scan_scene(curr_scene)

func scan_scene(scene_root: Node):
	var assets = asset_finder.find_assets(scene_root)
	var sorted_assets = layer_sort.asset_sort(assets)
	
	print("\nFound ", assets.size(), " assets:" )
	for asset in assets:
		print(asset.name)
	if plugin_ui != null:
		plugin_ui.populate_layers(sorted_assets)
