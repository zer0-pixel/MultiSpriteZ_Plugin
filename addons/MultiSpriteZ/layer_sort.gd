@tool
extends RefCounted
class_name LayerSort

var asset_import = AssetImport.new()

func asset_sort(assets):
	if assets.is_empty():
		print("Array is empty")
		return Array([], TYPE_OBJECT, "Node", null)	
	
	var arr = assets.duplicate()
	arr.sort_custom(func(i, j): return i.z_index > j.z_index)
	return arr
