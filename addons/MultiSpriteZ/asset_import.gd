@tool
extends RefCounted
class_name AssetImport

# Pushing assets into import array
func import_asset(assets: Array[Node]) -> Array[Dictionary]:
	var imported_assets := []
	# Starting import
	print("\nImporting: ")
	for asset in assets:
		imported_assets.append({
			"name": asset.name,
			"type": asset.get_class()
		})
		print(asset.name, ", Imported!")
	# Import has completed
	print("Import Complete!")
	# Returns to plugin.gd
	return imported_assets
	
