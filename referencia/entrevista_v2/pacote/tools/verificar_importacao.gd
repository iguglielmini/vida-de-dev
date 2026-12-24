extends SceneTree

func _initialize() -> void:
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/ui/entrevista_v2/catalogo_ui.json"))
	var falhas := 0
	for nome in catalogo:
		var item: Dictionary = catalogo[nome]
		var textura: Texture2D = load("res://" + str(item["arquivo"])) as Texture2D
		var tam: Array = item["tamanho"]
		if textura == null or textura.get_width() != int(tam[0]) or textura.get_height() != int(tam[1]):
			falhas += 1
			printerr("Falha: ", nome)
	for file in ["escritorio.png", "quitinete.png"]:
		var tex := load("res://assets/art/ui/entrevista_v2/cenarios/" + file) as Texture2D
		if tex == null or tex.get_size() != Vector2(1536, 1024):
			falhas += 1
			printerr("Falha: ", file)
	print("Texturas conferidas: ", catalogo.size() + 2, "; falhas: ", falhas)
	quit(1 if falhas else 0)
