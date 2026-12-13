@tool
extends RefCounted
class_name FolderLayer

var folder_name := ""
var assets: Array[Node] = []
var expanded := true

func create_folder(name: String):
	var folder = {
		"name": name,
		"asset": []
	}
	print("folder name: ", folder["name"])
	return folder
