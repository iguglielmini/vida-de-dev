extends SceneTree
## Roda os testes do núcleo sem abrir janela:
##   godot --headless --import            (só na primeira vez, gera o cache de classes)
##   godot --headless -s tests/rodar_testes.gd
## Sai com código 1 se algum teste falhar, para servir no CI.

const PASTA := "res://tests/"


func _init() -> void:
	var total := 0
	var falharam := 0
	for arquivo in DirAccess.get_files_at(PASTA):
		if not (arquivo.begins_with("test_") and arquivo.ends_with(".gd")):
			continue
		var script: GDScript = load(PASTA + arquivo)
		for metodo in script.get_script_method_list():
			var nome: String = metodo["name"]
			if not nome.begins_with("test_"):
				continue
			total += 1
			var caso = script.new()
			caso.call(nome)
			if caso.falhas.is_empty():
				print("  ok    %s :: %s" % [arquivo, nome])
			else:
				falharam += 1
				for falha in caso.falhas:
					printerr("  FALHA %s :: %s  %s" % [arquivo, nome, falha])
	print("\n%d testes, %d falharam" % [total, falharam])
	quit(1 if falharam > 0 else 0)
