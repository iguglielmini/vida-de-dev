extends "res://tests/caso_de_teste.gd"
## Cliques da digitação: arquivos, carga, trecho visível e barramento Efeitos.


func test_wavs_da_digitacao_existem() -> void:
	for caminho in SomDigitacao.CAMINHOS_TECLA:
		verdadeiro(FileAccess.file_exists(caminho), caminho)
		var stream := load(caminho) as AudioStream
		verdadeiro(stream != null, "stream " + caminho)
	verdadeiro(FileAccess.file_exists(SomDigitacao.CAMINHO_ESPACO), "espaco")
	verdadeiro(load(SomDigitacao.CAMINHO_ESPACO) is AudioStream, "stream espaco")


func test_caracteres_visiveis_seguem_o_ratio() -> void:
	var rotulo := Label.new()
	rotulo.text = "abcd"
	rotulo.visible_ratio = 0.0
	igual(SomDigitacao.caracteres_visiveis(rotulo), 0, "nada")
	rotulo.visible_ratio = 0.5
	igual(SomDigitacao.caracteres_visiveis(rotulo), 2, "metade")
	rotulo.visible_ratio = 1.0
	igual(SomDigitacao.caracteres_visiveis(rotulo), 4, "tudo")
	rotulo.free()


func test_player_carrega_no_barramento_efeitos() -> void:
	var som := SomDigitacao.new()
	som.preparar()
	verdadeiro(som.pronto(), "cinco streams e seis vozes")
	var bus_esperado := "Efeitos" if AudioServer.get_bus_index("Efeitos") != -1 else "Master"
	igual((som.get_child(0) as AudioStreamPlayer).bus, bus_esperado, "barramento")
	som.tocar_caractere("a")
	igual(som.disparos(), 1, "tecla dispara")
	som.parar()
	som.digitar_trecho("a b", 0, 3)
	igual(som.disparos(), 4, "trecho com espaço")
	som.tocar_caractere("\n")
	igual(som.disparos(), 4, "quebra de linha não clica")
	som.free()


func test_abertura_e_desligar_usam_o_mesmo_som() -> void:
	var abertura := FileAccess.get_file_as_string("res://scenes/abertura/abertura.gd")
	var desligar := FileAccess.get_file_as_string("res://ui/efeito_desligar.gd")
	verdadeiro(abertura.contains("SomDigitacao"), "abertura")
	verdadeiro(abertura.contains("acompanhar"), "abertura acompanha")
	verdadeiro(desligar.contains("SomDigitacao"), "desligar")
	verdadeiro(desligar.contains("acompanhar"), "desligar acompanha")
	verdadeiro(desligar.contains("sudo shutdown"), "texto do terminal intacto")
