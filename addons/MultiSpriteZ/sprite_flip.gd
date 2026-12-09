@tool
extends RefCounted
class_name SpriteFlip

# Check if the selected sprite supports flipping.
static func can_flip(asset: Node) -> bool:
	return is_instance_valid(asset) and \
		(asset is Sprite2D or asset is AnimatedSprite2D)


# Flip the selected sprite horizontally or vertically based on the direction selected by the user.
static func flip(asset: Node, horizontal: bool) -> void:
	if not can_flip(asset):
		return

	if horizontal:
		asset.flip_h = not asset.flip_h
	else:
		asset.flip_v = not asset.flip_v
