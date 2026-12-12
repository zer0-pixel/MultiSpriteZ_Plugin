@tool
extends MarginContainer

var folder_contents

@onready var folder_name: Label = $FolderName

func setup_folder(folder):
	folder_contents = folder
	folder_name.text = folder.folder_name
