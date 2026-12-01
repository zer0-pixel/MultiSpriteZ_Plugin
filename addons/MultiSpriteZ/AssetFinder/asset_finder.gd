@tool
extends RefCounted
class_name AssetFinder

func find_assets(root: Node) -> Array[Node]:
	var assets: Array[Node] = []
	_search_recursive(root, assets)
	return assets

func _search_recursive(node: Node, assets: Array[Node]) -> void:
	if node is Sprite2D and node.texture != null:
		assets.append(node)
	elif node is AnimatedSprite2D and node.sprite_frames != null:
		assets.append(node)
	elif node is TextureRect and node.texture != null:
		assets.append(node)
	elif node is NinePatchRect and node.texture != null:
		assets.append(node)
	elif node is Polygon2D and node.texture != null:
		assets.append(node)

	for child in node.get_children():
		_search_recursive(child, assets)
