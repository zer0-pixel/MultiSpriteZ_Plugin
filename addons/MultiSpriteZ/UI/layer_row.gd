@tool
extends MarginContainer

signal asset_selected(asset: Node)

@onready var node_name: Label = $HBoxContainer/"Node Name"
@onready var node_image: TextureRect = get_node("HBoxContainer/MarginContainer/Node Image")
@onready var select_button: Button = $Button

var asset_node: Node = null


func _ready():
	select_button.pressed.connect(_on_select_pressed)


func setup(asset: Node):
	asset_node = asset

	node_image.texture = get_asset_texture(asset)
	# Display the asset's name in the layer row.
	node_name.text = asset.name

func get_asset_texture(asset: Node) -> Texture2D:
	if asset is Sprite2D:
		return asset.texture
	elif asset is AnimatedSprite2D:
		# Have to do all this since Animated Sprites don't have one specific Texture
		var frames = asset.sprite_frames
		
		if frames != null:
			var animation = asset.animation
			var frame = asset.frame
			
			if frames.has_animation(animation):
				return frames.get_frame_texture(animation, frame)
	elif asset is TextureRect:
		return asset.texture
	elif asset is NinePatchRect:
		return asset.texture
	elif asset is Polygon2D:
		return asset.texture
	return null

func _on_select_pressed():
	if asset_node != null and is_instance_valid(asset_node):
		asset_selected.emit(asset_node)
		
func set_selected(is_selected: bool) -> void:
	select_button.button_pressed = is_selected
