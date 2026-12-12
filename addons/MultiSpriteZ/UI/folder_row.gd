@tool
extends MarginContainer

var folder_contents

@onready var folder_name: Label = $Label

func setup_folder(folder):
	print("Folder: ", ["name"])
	folder_name.text = folder["name"]
