extends "res://tests/caso_de_teste.gd"
## Menu inicial V2: recursos, camadas, relógios independentes e redução de movimento.


func _arte() -> MenuInicialArte:
	var arte := MenuInicialArte.new()
	arte.montar()
	return arte


func test_manifesto_e_trinta_pngs() -> void:
	verdadeiro(FileAccess.file_exists("res://assets/art/menu/inicial_v2/manifesto.json"), "manifesto")
	var bruto: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/menu/inicial_v2/manifesto.json"))
	verdadeiro(typeof(bruto) == TYPE_DICTIONARY, "json")
	var manifesto: Dictionary = bruto
	var canvas: Array = manifesto.get("canvas", [])
	igual(int(canvas[0]), 844, "canvas largura")
	igual(int(canvas[1]), 390, "canvas altura")
	var camadas: Array = manifesto.get("camadas", [])
	igual(camadas.size(), 7, "sete camadas")
	var ids: Array[String] = []
	for item in camadas:
		ids.append(str(item.get("id", "")))
	igual(ids, ["fundo", "livros", "caneca", "dev", "gato_corpo", "gato_rabo", "cafe_fumaca"], "ordem")
	igual(int(camadas[3]["duracoes_ms"][0]), 180, "dev 180")
	igual(int(camadas[5]["duracoes_ms"][0]), 350, "rabo 350")
	igual(int(camadas[6]["duracoes_ms"][0]), 140, "fumaca 140")


func test_compositor_carrega_as_sete_camadas() -> void:
	var arte := _arte()
	igual(arte.quantidade_camadas(), 7, "camadas montadas")
	verdadeiro(arte.texturas_carregadas(), "texturas no ready lógico")
	igual(arte.quadro_atual("dev"), 0, "dev base")
	igual(arte.quadro_atual("gato_rabo"), 0, "rabo base")
	igual(arte.quadro_atual("cafe_fumaca"), 0, "fumaca base")
	arte.free()


func test_relogios_independentes_e_wrap() -> void:
	var arte := _arte()
	arte.avancar_ms(180)
	igual(arte.quadro_atual("dev"), 1, "digitação mudou")
	igual(arte.quadro_atual("gato_rabo"), 0, "rabo ainda no primeiro")
	igual(arte.quadro_atual("cafe_fumaca"), 1, "fumaça no segundo quadro")
	arte.avancar_ms(170)
	igual(arte.quadro_atual("gato_rabo"), 1, "rabo avançou")
	var arte_dev := _arte()
	arte_dev.avancar_ms(570)
	igual(arte_dev.quadro_atual("dev"), 0, "ciclo do dev fecha")
	var arte_rabo := _arte()
	arte_rabo.avancar_ms(1810)
	igual(arte_rabo.quadro_atual("gato_rabo"), 0, "ciclo do rabo fecha")
	var arte_fumo := _arte()
	arte_fumo.avancar_ms(1680)
	igual(arte_fumo.quadro_atual("cafe_fumaca"), 0, "ciclo da fumaça fecha")
	arte.free()
	arte_dev.free()
	arte_rabo.free()
	arte_fumo.free()


func test_reduzir_movimento_fixa_quadro_zero() -> void:
	var arte := _arte()
	arte.avancar_ms(400)
	verdadeiro(arte.quadro_atual("dev") != 0 or arte.quadro_atual("cafe_fumaca") != 0, "andou antes")
	arte.reduzir_forcado = true
	arte.avancar_ms(9999)
	igual(arte.quadro_atual("dev"), 0, "dev parado")
	igual(arte.quadro_atual("gato_rabo"), 0, "rabo parado")
	igual(arte.quadro_atual("cafe_fumaca"), 0, "fumaça parada")
	arte.free()


func test_pausa_congela_os_relogios() -> void:
	var arte := _arte()
	arte.avancar_ms(180)
	igual(arte.quadro_atual("dev"), 1, "antes da pausa")
	arte.notification(Node.NOTIFICATION_PAUSED)
	arte.avancar_ms(400)
	igual(arte.quadro_atual("dev"), 1, "pausa congela")
	arte.notification(Node.NOTIFICATION_UNPAUSED)
	arte.avancar_ms(120)
	igual(arte.quadro_atual("dev"), 2, "depois da pausa")
	arte.free()


func test_cena_real_nao_carrega_referencia() -> void:
	verdadeiro(ResourceLoader.exists("res://scenes/menu/tela_inicial.tscn"), "cena")
	var texto := FileAccess.get_file_as_string("res://scenes/menu/tela_inicial.tscn")
	verdadeiro(texto.contains("inicial_v2/logo.png"), "logo novo")
	verdadeiro(not texto.contains("referencia/"), "referência fora da cena")
	verdadeiro(not texto.contains("previa-menu"), "prévia fora da cena")
	verdadeiro(texto.contains("menu_inicial_arte.gd"), "compositor único")
