extends SceneTree
## Verifica a importação das texturas no Godot, sem modificar o gameplay.
const DIR := "res://assets/art/pets/v2/"
func _initialize() -> void:
	var falhas := 0
	var total := 0
	var dados = JSON.parse_string(FileAccess.get_file_as_string(DIR + "manifesto.json"))
	if not dados is Dictionary or not dados.has("pets"):
		push_error("Manifesto inválido ou ausente.")
		quit(1)
		return
	for id in dados["pets"]:
		for tipo in ["sprite", "icone"]:
			var path: String = DIR + dados["pets"][id][tipo]["arquivo"]
			var esperado := Vector2i(128, 112) if tipo == "sprite" else Vector2i(80, 80)
			var tex := load(path) as Texture2D
			if tex == null or Vector2i(tex.get_size()) != esperado:
				falhas += 1
				push_error("Textura incorreta: " + path)
			else:
				total += 1
	if total != 18:
		falhas += 1
	print("Pets V2: ", total, " PNGs importados; ", falhas, " falhas.")
	quit(falhas)
