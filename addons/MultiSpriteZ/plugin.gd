@tool
extends EditorPlugin

var previous_scene: Node = null
var asset_finder = AssetFinder.new()

func _enter_tree():
	# Turns on process
	print("Multi Sprite Z Enabled")
	set_process(true)

func _exit_tree():
	# turns off process
	set_process(false)

func _process(_delta):
	var curr_scene = EditorInterface.get_edited_scene_root()

	# Ignore if the same scene
	if curr_scene == previous_scene:
		return
	
	previous_scene = curr_scene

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
