extends SceneTree
const DIR := "res://assets/art/pets/v2_anim/"
var falhas := 0
var estados := 0
var quadros := 0
func check(ok: bool, msg: String) -> void:
	if not ok:
		falhas += 1
		push_error(msg)
func _initialize() -> void:
	call_deferred("_executar")
func _executar() -> void:
	var dados = JSON.parse_string(FileAccess.get_file_as_string(DIR + "manifesto.json"))
	check(dados is Dictionary, "manifesto inválido")
	if not dados is Dictionary:
		quit(1)
		return
	for id: String in dados["pets"]:
		var pet: Dictionary = dados["pets"][id]
		var sf := load(DIR + pet["sprite_frames"]) as SpriteFrames
		check(sf != null, "SpriteFrames ausente: " + id)
		if sf == null:
			continue
		for nome: String in pet["animacoes"]:
			var a: Dictionary = pet["animacoes"][nome]
			check(sf.has_animation(nome), id + "/" + nome)
			if not sf.has_animation(nome):
				continue
			check(sf.get_frame_count(nome) == a["sequencia"].size(), "contagem: " + id + "/" + nome)
			check(sf.get_animation_loop(nome) == a["loop"], "loop: " + id + "/" + nome)
			check(is_equal_approx(sf.get_animation_speed(nome),10.0), "cadência")
			for i in range(a["sequencia"].size()):
				var t := sf.get_frame_texture(nome,i)
				check(t != null and Vector2i(t.get_size()) == Vector2i(128,112), "textura: " + id + "/" + nome)
				check(is_equal_approx(sf.get_frame_duration(nome,i)*100.0,float(a["duracoes_ms"][i])), "duração: " + id + "/" + nome)
				quadros += 1
			estados += 1
		# Exercise the resource with an AnimatedSprite2D instance.
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = sf
		sprite.centered = false
		sprite.offset = Vector2(-64,-104)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(sprite)
		sprite.play("nadar" if id == "peixinho" else "andar")
		check(sprite.is_playing(), "não iniciou: " + id)
		sprite.stop()
		sprite.queue_free()
	for key: String in dados["props"]:
		var p: Dictionary = dados["props"][key]
		var tex := load(DIR + p["arquivo"]) as Texture2D
		check(tex != null and Vector2i(tex.get_size()) == Vector2i(p["tamanho"][0],p["tamanho"][1]), "prop: " + key)
	await process_frame
	check(estados == 76 and quadros == 195, "total de estados/quadros")
	print("Pets V2 completo: ", estados, " estados, ", quadros, " entradas de quadro nos SpriteFrames; ", falhas, " falhas.")
	quit(falhas)
