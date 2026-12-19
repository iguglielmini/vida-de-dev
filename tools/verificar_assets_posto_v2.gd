extends SceneTree
# Teste isolado de carregamento dos arquivos do candidato. Não substitui rodar_testes.gd.
const PAPER = "res://assets/art/personagem/paper/"
const ROOT = PAPER + "posto_v2/"
var checks: int = 0
var failures: int = 0

func _init() -> void:
	var raw = FileAccess.get_file_as_string(ROOT + "manifesto.json")
	var manifest = JSON.parse_string(raw)
	if not manifest is Dictionary:
		printerr("Manifesto V2 ausente ou inválido.")
		quit(1)
		return
	var paths: Dictionary = {}
	for id in manifest.poses:
		var pose: Dictionary = manifest.poses[id]
		for frame_id in pose.frames:
			var frame: Dictionary = pose.frames[frame_id]
			var root: String = PAPER + str(frame.raiz) + "/"
			paths[root + frame.sprite] = Vector2i(128, 256)
			for n in frame.camadas:
				paths[root + frame.camadas[n]] = Vector2i(128, 256)
			for n in frame.mascaras:
				paths[root + frame.mascaras[n]] = Vector2i(128, 256)
			paths[ROOT + frame.pele_sem_cabeca] = Vector2i(128, 256)
			paths[ROOT + frame.pele_sem_cabeca_mapa] = Vector2i(128, 256)
	for id in manifest.cabecas:
		var h: Dictionary = manifest.cabecas[id]
		for name in ["pele", "pele_mapa", "cabelo", "cabelo_mapa"]:
			if h[name] != null:
				paths[ROOT + h[name]] = Vector2i(64, 64)
	for id in manifest.acessorios:
		var a: Dictionary = manifest.acessorios[id]
		paths[ROOT + a.sprite] = Vector2i(64, 64)
		if a.has("mapa"):
			paths[ROOT + a.mapa] = Vector2i(64, 64)
	for name in manifest.mobilia:
		var m: Dictionary = manifest.mobilia[name]
		paths[PAPER + "posto_v1/" + m.arquivo] = Vector2i(m.tamanho[0], m.tamanho[1])
	for path in paths:
		var image := Image.load_from_file(path)
		checks += 1
		if image == null or image.is_empty() or image.get_size() != paths[path]:
			failures += 1
			printerr("Arquivo inválido: ", path)
	print("Godot ", Engine.get_version_info().string, ": ", checks, " PNGs únicos carregados; ", failures, " falhas.")
	print("Teste isolado de leitura e dimensões, não integração do jogo.")
	quit(1 if failures else 0)
