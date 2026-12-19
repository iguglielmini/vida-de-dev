extends SceneTree
const ROOT = "res://assets/art/personagem/paper/cabelos_frontais_v2/"
func _init() -> void:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "manifesto.json"))
	if not manifest is Dictionary:
		printerr("Manifesto indisponível")
		quit(1)
		return
	var checked: int = 0
	var failed: int = 0
	for entry in manifest.entradas:
		for key in entry.camadas:
			var path: String = ROOT + str(entry.camadas[key])
			var image := Image.load_from_file(path)
			checked += 1
			if image == null or image.is_empty() or image.get_size() != Vector2i(128,256):
				failed += 1
				printerr("PNG inválido: ", path)
	print("Godot ", Engine.get_version_info().string, ": ", checked, " PNGs frontais carregados; ", failed, " falhas.")
	quit(0 if failed == 0 and checked == 16 else 1)
