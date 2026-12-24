extends SceneTree
## Introdução de partida nova na própria quitinete (CinematicaChegada + chegada de Moradores).
## godot --headless -s tests/verificar_introducao.gd
## O save do jogador (user://save.json) é guardado antes e devolvido no fim.

const PASSO := 1.0 / 30.0
const LIMITE_S := 30.0

var falhas := 0
var _save_original := PackedByteArray()
var _tinha_save := false
## Carregado em tempo de execução: com -s o teste compila antes dos autoloads, e
## Moradores/CinematicaChegada dependem de Game.
var _cine


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)
	else:
		print("ok: " + mensagem)


func acomodar(n := 6) -> void:
	for i in n:
		await process_frame


func _guardar_save() -> void:
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save_original = FileAccess.get_file_as_bytes("user://save.json")


func _devolver_save() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		f.store_buffer(_save_original)
		f.close()
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))


func _partida(pet: Dictionary, personagem: Dictionary, chegada := true, reduzir := false, caminhada := true) -> void:
	var game: Node = root.get_node("Game")
	var escolha := {
		"personagem": personagem,
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	}
	if not pet.is_empty():
		escolha["pet"] = pet
	game.state = Simulation.nova_partida(escolha)
	game.chegada_pendente = chegada
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = reduzir
	root.get_node("Settings").caminhada_casa = caminhada


func _casa() -> Control:
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func _fechar(casa: Control) -> void:
	casa.queue_free()
	await acomodar(4)


## Avança a chegada à mão, quadro a quadro, até a condição ou o limite.
## Registra o que aconteceu no caminho para as verificações.
func _avancar(casa: Control, ate: Callable, registro: Dictionary = {}) -> void:
	var moradores = casa.get_node("%Moradores")
	var porta = casa.get_node("%Quarto")
	var t := 0.0
	while t < LIMITE_S and not ate.call():
		moradores._process(PASSO)
		if casa.em_introducao():
			casa.introducao().passo(PASSO)
		registro["porta_max"] = maxi(int(registro.get("porta_max", 0)), int(porta.quadro_porta()))
		registro["andou"] = bool(registro.get("andou", false)) or moradores._figura.em_caminhada()
		var etapa: String = moradores.estado_chegada()
		if etapa != "" and not (registro.get("etapas", []) as Array).has(etapa):
			var lista: Array = registro.get("etapas", [])
			lista.append(etapa)
			registro["etapas"] = lista
		if casa.em_introducao():
			var leg: String = casa.introducao().legenda()
			var vistas: Array = registro.get("legendas", [])
			if not vistas.has(leg):
				vistas.append(leg)
			registro["legendas"] = vistas
		t += PASSO
		if int(t / PASSO) % 15 == 0:
			await process_frame


## Distribuição inicial (ADR 0015): aparece depois da chegada, segura o jogo e só sai
## com todos os pontos da origem distribuídos pela interface real (+ → confirmar → Começar).
func _concluir_gate(casa: Control, nome: String) -> void:
	var game: Node = root.get_node("Game")
	await acomodar(4)
	verificar(casa.em_gate(), nome + ": distribuição inicial depois da chegada")
	if not casa.em_gate():
		return
	var gate = casa.gate()
	verificar(not game.rodando, nome + ": relógio parado na distribuição")
	verificar(not casa.get_node("Palco/Botoes").visible and not casa.get_node("Palco/ChipTempo").visible, nome + ": HUD escondido na distribuição")
	var minuto: int = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == minuto, nome + ": relógio não anda na distribuição")
	casa._abrir_celular()
	await acomodar(2)
	verificar(not casa.has_node("Palco/Celular"), nome + ": celular bloqueado na distribuição")
	verificar(gate.botao_comecar().disabled, nome + ": Começar carreira desabilitado com pontos")
	var guarda := 0
	while Progressao.saldo(game.state, Progressao.POOL_LIVRES) > 0 and guarda < 20:
		guarda += 1
		gate.linha("back").botao().pressed.emit()
		await acomodar(2)
		gate.confirmacao().find_child("Confirmar", true, false).pressed.emit()
		await acomodar(2)
	verificar(Progressao.saldo(game.state, Progressao.POOL_LIVRES) == 0, nome + ": todos os pontos distribuídos")
	verificar(not gate.botao_comecar().disabled, nome + ": Começar carreira liberado")
	gate.botao_comecar().pressed.emit()
	await acomodar(30)
	verificar(not casa.em_gate() and not Progressao.gate_pendente(game.state), nome + ": distribuição concluída e salva")


func _dentro_do_piso(pe: Vector2) -> bool:
	return CatalogoMoradiasV1.piso_retangulo("quitinete").grow(2.0).has_point(pe)


func _fora_do_vao(pe: Vector2) -> bool:
	return pe.x < CatalogoMoradiasV1.ponto_porta("quitinete").x - 36.0


## Fluxo completo de uma partida nova, sem pular.
func _caso_completo(nome: String, pet: Dictionary, personagem: Dictionary, espera_andar: bool) -> void:
	_partida(pet, personagem)
	var game: Node = root.get_node("Game")
	var casa := _casa()
	await acomodar()
	var moradores = casa.get_node("%Moradores")
	var quarto = casa.get_node("%Quarto")
	verificar(casa.em_introducao(), nome + ": introdução começa na quitinete jogável")
	verificar(not game.chegada_pendente, nome + ": flag consumida ao entrar")
	verificar(not game.rodando, nome + ": relógio parado")
	verificar(not casa.get_node("Palco/Botoes").visible and not casa.get_node("Palco/ChipStatus").visible, nome + ": HUD escondido")
	verificar(not moradores._figura.visible, nome + ": quitinete sem moradores no começo")
	verificar(quarto.quadro_porta() == 0, nome + ": porta fechada no começo")
	verificar(casa.introducao().legenda().begins_with("Enfim, seu primeiro lar"), nome + ": legenda de abertura")
	verificar(not moradores.clique_piso(Vector2(300, 330)), nome + ": piso sem interação")
	var minuto: int = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == minuto, nome + ": relógio não anda na introdução")

	var reg := {}
	await _avancar(casa, func(): return not moradores.em_chegada(), reg)
	verificar(not moradores.em_chegada(), nome + ": chegada termina")
	verificar(int(reg.get("porta_max", 0)) >= 6, nome + ": porta abre progressivamente até o fim")
	verificar(quarto.quadro_porta() == 0, nome + ": porta fecha no fim")
	var etapas: Array = reg.get("etapas", [])
	if espera_andar:
		verificar(bool(reg.get("andou", false)), nome + ": passada acompanha o deslocamento")
		verificar(not etapas.has("revelando"), nome + ": sem corte quando cruza a porta")
	else:
		verificar(etapas.has("revelando"), nome + ": corte curto sem caminhada ou sem passagem")
		verificar(not bool(reg.get("andou", false)), nome + ": nenhuma caminhada falsa")
	var pe: Vector2 = moradores.pe_do_personagem()
	verificar(_dentro_do_piso(pe) and _fora_do_vao(pe), nome + ": personagem parado no piso, fora do vão")
	verificar(moradores._figura.visible, nome + ": personagem visível")
	verificar(moradores._figura.aparencia.get("sexo", "") == personagem.get("sexo", ""), nome + ": aparência do jogador preservada")
	var tipo: String = str(pet.get("tipo", ""))
	if tipo in ["cachorro", "gato"]:
		verificar(etapas.has("entrando_pet"), nome + ": pet entra pela porta")
		verificar(_dentro_do_piso(moradores._pe_do_pet()) and _fora_do_vao(moradores._pe_do_pet()), nome + ": pet no piso, fora do vão")
	elif tipo == "peixe":
		verificar(not etapas.has("entrando_pet"), nome + ": peixe não anda pela porta")
		verificar(moradores._pe_do_pet() == moradores.canto_pet, nome + ": aquário no lugar dele")
	else:
		verificar(moradores._pet == null, nome + ": sem pet, sem compositor")
	var legendas: Array = reg.get("legendas", [])
	var fala: String = _cine.fala_do_pet(pet)
	verificar(fala == "" or legendas.has(fala), nome + ": legenda do pet quando há pet")

	var intro = casa.introducao()
	verificar(intro != null and intro.fase() == "final", nome + ": cena concluída")
	verificar(intro.continuar_visivel(), nome + ": Continuar aparece")
	verificar(not moradores.controle_liberado, nome + ": personagem não passeia antes do Continuar")
	verificar(intro.aviso_visivel(), nome + ": aviso do Linkadão")
	verificar(intro.texto_aviso() == _cine.texto_linkadao(game.state), nome + ": aviso usa vagas reais")
	verificar(intro.texto_aviso().contains(str(game.state.vagas.size())) or game.state.vagas.is_empty(), nome + ": quantidade real de vagas")
	verificar(not intro.texto_aviso().contains("3 vagas novas"), nome + ": sem texto fixo antigo")
	verificar(intro.legenda().contains(Finance.formatar_curto(game.state.saldo, game.state.moeda)), nome + ": saldo real")
	verificar(intro.legenda().contains(Finance.formatar_curto(game.state.aluguel, game.state.moeda)), nome + ": aluguel real")
	var aviso: Control = intro.get_node("AvisoLinkadao")
	await acomodar(2)
	var rosto := Rect2(pe.x - 44.0, pe.y - 250.0, 88.0, 110.0)
	verificar(not aviso.get_global_rect().intersects(rosto), nome + ": aviso longe do rosto")
	game._process(2.0)
	verificar(game.state.minuto == minuto, nome + ": relógio ainda parado no fim da cena")

	intro.continuar()
	await acomodar(30)
	verificar(not casa.em_introducao(), nome + ": camada removida")
	await _concluir_gate(casa, nome)
	verificar(game.rodando, nome + ": relógio liberado")
	verificar(casa.get_node("Palco/Botoes").visible and casa.get_node("Palco/ChipTempo").visible, nome + ": HUD de volta")
	verificar(moradores.controle_liberado, nome + ": controle liberado")
	var parado: Vector2 = moradores.pe_do_personagem()
	for i in 120:
		moradores._process(PASSO)
	verificar(not moradores.em_chegada() and not game.chegada_pendente, nome + ": sem chegada duplicada")
	if not moradores.pode_andar():
		# Sem caminhada desenhada: nem rotina, nem clique, nem rota movem a figura (nada de flutuar).
		verificar(not moradores.ir_para(parado + Vector2(-80, 0)), nome + ": sem caminhada não aceita rota")
		verificar(not moradores.clique_piso(parado + Vector2(-80, 0)), nome + ": sem caminhada não anda por clique")
		for i in 120:
			moradores._process(PASSO)
		verificar(moradores.pe_do_personagem() == parado, nome + ": sem caminhada fica parado, não desliza")
	else:
		# Tem caminhada (mesmo que a porta não passe): depois de liberado, anda com passada.
		verificar(moradores.ir_para(parado + Vector2(-80, 0)), nome + ": com caminhada aceita rota dentro de casa")
		moradores.cancelar_rotas()
	game.rodando = false
	await _fechar(casa)


func _caso_pular(nome: String, etapa_alvo: String) -> void:
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, CatalogoCaminhadaV3A.aparencia_piloto("m"))
	var game: Node = root.get_node("Game")
	var casa := _casa()
	await acomodar()
	var moradores = casa.get_node("%Moradores")
	await _avancar(casa, func(): return moradores.estado_chegada() == etapa_alvo)
	verificar(moradores.estado_chegada() == etapa_alvo, nome + ": chegou na etapa " + etapa_alvo)
	casa.introducao().pular()
	await acomodar(30)
	verificar(not moradores.em_chegada(), nome + ": pular encerra a chegada")
	verificar(not casa.em_introducao(), nome + ": pular remove a camada")
	verificar(casa.get_node("%Quarto").quadro_porta() == 0, nome + ": porta fechada")
	verificar(not moradores._rota_dev.em_rota(), nome + ": rota do personagem cancelada")
	verificar(moradores._rota == null or not moradores._rota.em_rota(), nome + ": rota do pet cancelada")
	var pe: Vector2 = moradores.pe_do_personagem()
	verificar(_dentro_do_piso(pe) and _fora_do_vao(pe), nome + ": personagem em posição válida")
	verificar(_dentro_do_piso(moradores._pe_do_pet()) and _fora_do_vao(moradores._pe_do_pet()), nome + ": pet em posição válida")
	verificar(moradores._figura.visible and moradores._pet.visible, nome + ": moradores visíveis")
	await _concluir_gate(casa, nome)
	verificar(game.rodando, nome + ": relógio liberado")
	verificar(casa.get_node("%AvisoChip").visible and str(casa.get_node("%Aviso").text).begins_with("Linkadão"), nome + ": aviso do Linkadão no HUD depois de pular")
	game.rodando = false
	await _fechar(casa)


func rodar() -> void:
	create_timer(240).timeout.connect(func():
		printerr("verificar_introducao estourou o tempo")
		_devolver_save()
		quit(1))
	root.size = Vector2i(844, 390)
	_cine = load("res://ui/cinematica_chegada.gd")
	_guardar_save()
	var game: Node = root.get_node("Game")

	var masc := CatalogoCaminhadaV3A.aparencia_piloto("m")
	var fem := CatalogoCaminhadaV3A.aparencia_piloto("f")
	var sem_pose := Catalogo.personagem_padrao()
	# Caso da captura do proprietário: barba longa sem óculos, sem caminhada desenhada.
	var barba_sem_oculos := CatalogoCaminhadaV3B.aparencia_piloto()
	barba_sem_oculos["oculos"] = false
	var alto := CatalogoCaminhadaV3B.aparencia_piloto()
	alto["corpo"] = "gordo"
	alto["altura"] = "alto"

	await _caso_completo("cachorro masc", {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, masc, true)
	await _caso_completo("gato fem", {"tipo": "gato", "raca": "laranja", "nome": "Bug"}, fem, true)
	await _caso_completo("peixe", {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}, masc, true)
	await _caso_completo("sem pet", {}, fem, true)
	await _caso_completo("sem caminhada", {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}, sem_pose, false)
	await _caso_completo("barba sem óculos", {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, barba_sem_oculos, false)
	await _caso_completo("alto sem passagem", {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, alto, false)

	await _caso_pular("pular na porta", "abrindo")
	await _caso_pular("pular no pet", "entrando_pet")

	# Reduzir movimento: a chegada termina no mesmo quadro e a cena vai direto ao fim.
	_partida({"tipo": "gato", "raca": "laranja", "nome": "Bug"}, masc, true, true)
	var casa_rm := _casa()
	await acomodar()
	verificar(casa_rm.em_introducao() and casa_rm.introducao().fase() == "final", "reduzir movimento: direto ao fim")
	verificar(not casa_rm.get_node("%Moradores").em_chegada(), "reduzir movimento: sem animação de chegada")
	verificar(not game.rodando, "reduzir movimento: relógio parado até Continuar")
	casa_rm.introducao().continuar()
	await acomodar(4)
	await _concluir_gate(casa_rm, "reduzir movimento")
	verificar(not casa_rm.em_introducao() and game.rodando, "reduzir movimento: Continuar libera")
	game.rodando = false
	await _fechar(casa_rm)

	# Caminhada desligada nas opções: a flag é consumida e a cena roda só com legendas.
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, masc, true, false, false)
	var casa_sc := _casa()
	await acomodar()
	verificar(not game.chegada_pendente, "caminhada desligada: flag consumida")
	verificar(casa_sc.em_introducao(), "caminhada desligada: introdução com legendas")
	verificar(not casa_sc.get_node("%Moradores").em_chegada(), "caminhada desligada: sem máquina de chegada")
	for i in int(_cine.TEMPO_LEGENDA * 2.0 / PASSO) + 4:
		casa_sc.introducao().passo(PASSO)
	verificar(casa_sc.introducao().fase() == "final", "caminhada desligada: chega ao fim")
	casa_sc.introducao().continuar()
	await acomodar(30)
	await _concluir_gate(casa_sc, "caminhada desligada")
	verificar(game.rodando and not casa_sc.em_introducao(), "caminhada desligada: jogo liberado")
	game.rodando = false
	await _fechar(casa_sc)

	# Save carregado: nenhuma introdução.
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, masc, false)
	var casa_save := _casa()
	await acomodar()
	verificar(not casa_save.em_introducao(), "save carregado: sem introdução")
	verificar(not casa_save.get_node("%Moradores").em_chegada(), "save carregado: sem chegada")
	# Partida salva antes de distribuir os pontos: volta direto à distribuição, sem a chegada.
	await _concluir_gate(casa_save, "save com distribuição pendente")
	verificar(game.rodando, "save carregado: relógio roda")
	# Celular aberto e fechado não traz a introdução de volta.
	casa_save._abrir_celular()
	await acomodar(10)
	casa_save._fechar_celular()
	await acomodar(30)
	verificar(not casa_save.em_introducao() and not casa_save.get_node("%Moradores").em_chegada(), "celular: sem repetição")
	game.rodando = false
	await _fechar(casa_save)

	# Volta para a quitinete (depois de trabalhar, por exemplo): flag já consumida.
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"}, masc, true)
	var primeira := _casa()
	await acomodar()
	primeira.introducao().pular()
	await acomodar(10)
	game.rodando = false
	await _fechar(primeira)
	var volta := _casa()
	await acomodar()
	verificar(not volta.em_introducao() and not volta.get_node("%Moradores").em_chegada(), "retorno à quitinete: sem repetição")
	# Pulou e fechou sem distribuir: ao reabrir, a distribuição continua pendente (não é ignorada).
	verificar(volta.em_gate(), "retorno à quitinete: distribuição pendente volta")
	await _concluir_gate(volta, "retorno à quitinete")
	game.rodando = false
	await _fechar(volta)

	# Novo Jogo vai direto para a quitinete, não para a cena antiga.
	var novo_src := FileAccess.get_file_as_string("res://scenes/novo_jogo/novo_jogo.gd")
	verificar(novo_src.contains("Transicao.ir_para(CENA_CASA)") and not novo_src.contains("Transicao.ir_para(CENA_MUDANCA)"), "Novo Jogo abre a quitinete jogável")
	var casa_src := FileAccess.get_file_as_string("res://scenes/casa/casa.tscn")
	verificar(not casa_src.contains("quitinete_vazia.png"), "quitinete jogável não carrega a arte antiga")

	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true
	_devolver_save()
	print("Introdução na quitinete: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
