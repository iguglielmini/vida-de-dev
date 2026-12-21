class_name Moradores
extends Control
## Coloca o personagem e o pet da partida dentro de um cômodo (escala ×2 das cenas).
## O motor decide; o compositor só apresenta. Gato anda mais devagar. Peixe fica no aquário.

@export var pe_personagem := Vector2(444, 250)
@export var canto_pet := Vector2(560, 252)
@export var area_passeio := Rect2(220, 254, 480, 36)

const PASSO := 0.15
const MotorScript := preload("res://core/pets_v2/comportamento_pet_v2.gd")
const RotaScript := preload("res://core/pets_v2/motor_rota_pet_v2.gd")
const VEL_PET_CAO := 40.0
const VEL_PET_GATO := 26.0
## Corte curto da introdução para aparências sem caminhada ou sem passagem pela porta:
## a tela escurece, o personagem aparece já dentro, num ponto livre, e a tela clareia.
const DURACAO_CORTE := 0.6
## Quitinete vazia, porta fechada, antes da porta abrir: o plano de estabelecimento.
const DURACAO_ESTABELECIMENTO := 1.6

var _figura: FiguraPersonagem
var _pet: CompositorPet
var _motor: ComportamentoPetV2
var _rota: MotorRotaPetV2
var _tipo_pet := ""
var _raca_pet := ""
var _andando := false
var _tempo_passo := 0.0
var _no_ar := false
## Posição lógica em ponto flutuante. O sprite só recebe o pixel inteiro.
var _pe_pet_logico := Vector2.ZERO
var _deslocou_pet := false
var _sorteio := RandomNumberGenerator.new()
## Só o verificador liga isto para capturar comer/beber. O jogo real não autoriza estoque.
var recursos_captura := false
var motor_ativo := true

## Casa jogável: circulação candidata. Laboratório e mudança permanecem no fluxo antigo.
var circulacao_casa := false
var chegada_ativa := false
var controle_liberado := true
var _pe_dev_logico := Vector2.ZERO
var _rota_dev: MotorRotaPetV2
var _nav_dev: NavegacaoPisoMoradia
var _nav_pet: NavegacaoPisoMoradia
var _dir_dev := "frente"
var _fase_dev := 0.0
var _quadro_dev := 0
var _andando_dev := false
var _ocioso := 0.0
var _rotina_i := 0
var _token_dev := 1
var _estado_chegada := ""
var _relogio_chegada := 0.0
var _quadro_porta := 0
var _aparencia: Dictionary = {}
var _destino_jogador := false
var _interacao_porta := false
var _alcance := false
var _olhando := 0.0
var _layout: Dictionary = {}
var _rota_pet_nav := false
var _destino_dev := Vector2.ZERO
var _destino_pet_chegada := Vector2.ZERO
var _rota_do_motor := false # a rota em andamento foi pedida pelo motor (passeio, sono, pote)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_sorteio.randomize()
	_figura = FiguraPersonagem.new()
	add_child(_figura)
	_rota_dev = RotaScript.new()
	if Game.state != null:
		mostrar(Game.state.personagem, Game.state.pet)
	if Game.has_signal("tempo_mudou") and not Game.tempo_mudou.is_connected(_ao_tempo):
		Game.tempo_mudou.connect(_ao_tempo)


func mostrar(aparencia: Dictionary, pet: Dictionary) -> void:
	_aparencia = aparencia.duplicate(true)
	_figura.definir(aparencia)
	if Game.state != null:
		_figura.definir_base(Expressoes.do_jogador(Game.state))
	_pe_dev_logico = pe_personagem
	_colocar_dev(_pe_dev_logico)
	_tipo_pet = "" if pet.is_empty() else str(pet["tipo"])
	_raca_pet = "" if pet.is_empty() else str(pet["raca"])
	_andando = false
	_no_ar = false
	_soltar_pet()
	if pet.is_empty():
		_anexar_ao_quarto()
		_ordenar()
		return
	_garantir_pet()
	_pet.visible = true
	_pet.usa_pote_na_cena = false
	_pet.definir(_raca_pet, _tipo_pet)
	_pet.definir_olhando_direita(true)
	_colocar_pet(canto_pet)
	_ligar_motor(pet)
	_aplicar_estado()
	_anexar_ao_quarto()
	_ordenar()


func ativar_circulacao(layout: Dictionary) -> void:
	circulacao_casa = true
	_layout = layout.duplicate(true)
	_montar_navegacao()
	_pe_dev_logico = pe_personagem
	if _nav_dev != null and not _nav_dev.livre(_pe_dev_logico, _dyn_dev()):
		_pe_dev_logico = _nav_dev.ponto_livre_proximo(_pe_dev_logico, _dyn_dev())
	_colocar_dev(_pe_dev_logico)
	if _tipo_pet != "" and _tipo_pet != "peixe":
		var pe_pet := canto_pet
		if _nav_pet != null and not _nav_pet.livre(pe_pet, _dyn_pet()):
			pe_pet = _nav_pet.ponto_livre_proximo(pe_pet, _dyn_pet())
		_colocar_pet(pe_pet)
	var limite := CatalogoCaminhada.limitacao(_aparencia)
	if limite != "":
		print("Moradia V3B.1: ", limite)


func iniciar_chegada() -> void:
	if not circulacao_casa:
		return
	chegada_ativa = true
	controle_liberado = false
	_estado_chegada = "vazia"
	_relogio_chegada = 0.0
	_quadro_porta = 0
	_figura.visible = false
	if _pet != null:
		_pet.visible = false
	_definir_porta(0)
	if _reduzir_movimento():
		pular_chegada()


func pular_chegada() -> void:
	if not chegada_ativa and _estado_chegada == "":
		_encerrar_chegada()
		return
	# Para tudo o que estava em curso antes de reposicionar: nada de rota pela metade.
	if _rota_dev != null:
		_rota_dev.cancelar()
	if _rota != null:
		_rota.cancelar()
	_andando_dev = false
	_andando = false
	_alcance = false
	_interacao_porta = false
	_rota_pet_nav = false
	_destino_pet_chegada = Vector2.ZERO
	_definir_porta(0)
	_montar_navegacao()
	_figura.visible = true
	_figura.modulate.a = 1.0
	_colocar_dev(_ponto_livre_dev(CatalogoMoradiasV1.ponto_dentro("quitinete") if circulacao_casa else pe_personagem))
	_figura.definir_caminhada(_aparencia, "frente", 0, false)
	if _pet != null and _tipo_pet != "":
		_pet.visible = true
		if _tipo_pet == "peixe":
			_colocar_pet(canto_pet)
		else:
			_colocar_pet(_livre_pet_perto(canto_pet))
	_aplicar_estado()
	_encerrar_chegada()


## Etapa atual da chegada ("" fora dela). A camada da introdução acompanha por aqui.
func estado_chegada() -> String:
	return _estado_chegada


## A aparência atravessa a porta andando? Sem isso a chegada usa o corte curto.
func cruza_porta() -> bool:
	return CatalogoCaminhada.preset_de(_aparencia) != "" and CatalogoPortaV3B.passagem_liberada(_aparencia)


func _ponto_livre_dev(pe: Vector2) -> Vector2:
	if _nav_dev != null and not _nav_dev.livre(pe, _dyn_dev()):
		return _nav_dev.ponto_livre_proximo(pe, _dyn_dev())
	return pe


func _livre_pet_perto(pe: Vector2) -> Vector2:
	if _nav_pet != null and not _nav_pet.livre(pe, _dyn_pet()):
		return _nav_pet.ponto_livre_proximo(pe, _dyn_pet())
	return pe


func clique_piso(ponto: Vector2) -> bool:
	if not circulacao_casa or not controle_liberado or chegada_ativa:
		return false
	if _quarto() != null and _quarto().retangulo_porta().has_point(ponto):
		return interagir_porta()
	_destino_jogador = true
	_interacao_porta = false
	_alcance = false
	return ir_para(ponto)


func interagir_porta() -> bool:
	if not circulacao_casa or not controle_liberado:
		return false
	_destino_jogador = true
	var marcador := CatalogoMoradiasV1.ponto_porta("quitinete")
	marcador.x -= 28.0
	if _pe_dev_logico.distance_to(marcador) <= 6.0:
		_comecar_contato_porta()
		return true
	_interacao_porta = true
	return ir_para(marcador)


## Só desloca quem tem caminhada desenhada. Sem as poses, o personagem fica parado:
## mover a figura de frente seria deslizar (flutuar), o que é proibido.
func pode_andar() -> bool:
	return CatalogoCaminhada.preset_de(_aparencia) != ""


func ir_para(destino: Vector2) -> bool:
	if not circulacao_casa or not pode_andar():
		return false
	_montar_navegacao()
	if _nav_dev == null:
		return false
	var alvo := destino
	if not _nav_dev.livre(alvo, _dyn_dev()):
		alvo = _nav_dev.ponto_livre_proximo(destino, _dyn_dev())
	if not _nav_dev.livre(alvo, _dyn_dev()):
		return false
	var origem := _pe_dev_logico
	if not _nav_dev.livre(origem, _dyn_dev()):
		origem = _nav_dev.ponto_livre_proximo(origem, _dyn_dev())
		_pe_dev_logico = origem
	var rota: PackedVector2Array = _nav_dev.rota(origem, alvo, _dyn_dev())
	if rota.is_empty():
		return false
	_token_dev += 1
	_fase_dev = 0.0
	_destino_dev = alvo
	var dir := CatalogoCaminhada.direcao_do_vetor(rota[0] - origem)
	return _rota_dev.iniciar(_token_dev, rota, CatalogoCaminhada.velocidade(dir))


func cancelar_rotas() -> void:
	if _rota_dev != null:
		_rota_dev.cancelar()
	if _rota != null:
		_rota.cancelar()
	_andando_dev = false
	_andando = false
	_figura.definir_caminhada(_aparencia, _dir_dev, 0, false, _dir_dev if CatalogoCaminhada.tem_repouso_direcional(CatalogoCaminhada.preset_de(_aparencia)) else "frente")


func pe_do_personagem() -> Vector2:
	return _pe_dev_logico


func em_chegada() -> bool:
	return chegada_ativa


func porta_atual() -> int:
	return _quadro_porta


func reagir_cuidado() -> void:
	if _motor == null or _tipo_pet == "":
		return
	if _tipo_pet == "peixe":
		_motor.solicitar_observar()
	else:
		_motor.solicitar_carinho()
	_gravar_necessidades()
	_aplicar_estado()


func alimentar_captura() -> bool:
	if _motor == null:
		return false
	recursos_captura = true
	var ok := _motor.solicitar_comida(_contexto())
	_aplicar_estado()
	return ok


func dar_agua_captura() -> bool:
	if _motor == null:
		return false
	recursos_captura = true
	var ok := _motor.solicitar_agua(_contexto())
	_aplicar_estado()
	return ok


func definir_base(id: String) -> void:
	_figura.definir_base(id)


func tocar_expressao(id: String, duracao: float) -> void:
	_figura.tocar_expressao(id, duracao)


func definir_expressao(id: String) -> void:
	_figura.definir_expressao(id)


func resetar_expressao() -> void:
	_figura.resetar_expressao()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if circulacao_casa:
		_processar_casa(delta)
	if not motor_ativo or _motor == null or _pet == null or not _pet.visible:
		_ordenar()
		return
	var pausado := get_tree().paused
	_motor.pausar(pausado)
	if pausado:
		return
	if _reduzir_movimento() and _rota != null and _rota.em_rota() and _motor != null and not circulacao_casa:
		var token_reduzir := _motor.token_rota()
		_rota.cancelar()
		if token_reduzir != 0:
			_motor.rota_falhou(token_reduzir)
		_andando = false
		_no_ar = false
	if _rota != null and _rota.em_rota() and _tipo_pet != "peixe" and (circulacao_casa or not _reduzir_movimento()):
		var pe := _pe_do_pet()
		var passo := _rota.avancar(pe, delta, false)
		if not circulacao_casa:
			passo = _limitar_passeio(passo)
		elif circulacao_casa and _rota_pet_nav and _nav_pet != null and not _nav_pet.trecho_livre(pe, passo, _dyn_pet()):
			_rota.cancelar()
			_rota_pet_nav = false
			passo = pe
			if chegada_ativa and _destino_pet_chegada != Vector2.ZERO:
				_ir_pet_para(_destino_pet_chegada)
		var desloc := passo - pe
		_deslocou_pet = desloc.length() > 0.01
		if absf(desloc.x) > 0.01:
			_pet.definir_olhando_direita(desloc.x > 0.0)
		if _pet.usa_fallback():
			_tempo_passo += delta
			if _tempo_passo >= PASSO:
				_tempo_passo = 0.0
				_no_ar = not _no_ar
		_colocar_pet(passo)
		_andando = _deslocou_pet
	else:
		_deslocou_pet = false
		_andando = _motor.estado == "andar" and not _reduzir_movimento() and (_rota != null and _rota.em_rota())
		if _motor.estado != "andar":
			_no_ar = false
		if circulacao_casa and _motor.estado == "andar" and (_rota == null or not _rota.em_rota()):
			_andando = false
	_motor.atualizar(delta, _contexto())
	_aplicar_estado()
	Game.pet_dormindo = _motor.estado == "dormir"
	_ordenar()


func _processar_casa(delta: float) -> void:
	if chegada_ativa:
		_passo_chegada(delta)
		return
	if _alcance:
		_relogio_chegada += delta
		if _relogio_chegada > 0.30:
			_quadro_porta = mini(6, int((_relogio_chegada - 0.30) / CatalogoPortaV3B.DURACAO_QUADRO) + 1)
			_definir_porta(_quadro_porta)
		if _relogio_chegada > 1.45:
			_alcance = false
			_estado_chegada = "fechando_interno"
			_relogio_chegada = 0.0
		return
	if _estado_chegada == "fechando_interno":
		_relogio_chegada += delta
		_quadro_porta = maxi(0, 6 - int(_relogio_chegada / CatalogoPortaV3B.DURACAO_QUADRO))
		_definir_porta(_quadro_porta)
		if _quadro_porta == 0:
			_estado_chegada = ""
			_figura.definir_caminhada(_aparencia, "frente", 0, false)
		return
	_passo_dev(delta)
	if _interacao_porta and (_rota_dev == null or not _rota_dev.em_rota()) and not _andando_dev:
		_interacao_porta = false
		_comecar_contato_porta()
	if controle_liberado and not _destino_jogador and (_rota_dev == null or not _rota_dev.em_rota()) and not _andando_dev:
		_ocioso += delta
		if _ocioso > 1.4:
			_ocioso = 0.0
			_passo_rotina()
	elif _rota_dev != null and _rota_dev.em_rota():
		_ocioso = 0.0
	_seguir_pet()


func _passo_chegada(delta: float) -> void:
	_relogio_chegada += delta
	match _estado_chegada:
		"vazia":
			if _relogio_chegada > DURACAO_ESTABELECIMENTO:
				_estado_chegada = "abrindo"
				_relogio_chegada = 0.0
		"abrindo":
			_quadro_porta = mini(6, int(_relogio_chegada / CatalogoPortaV3B.DURACAO_QUADRO))
			_definir_porta(_quadro_porta)
			if _quadro_porta >= 6 and _relogio_chegada > 7.0 * CatalogoPortaV3B.DURACAO_QUADRO:
				_montar_navegacao()
				_relogio_chegada = 0.0
				var destino := CatalogoMoradiasV1.ponto_dentro("quitinete")
				if cruza_porta():
					_figura.visible = true
					_estado_chegada = "entrando_dev"
					_pe_dev_logico = CatalogoMoradiasV1.ponto_porta("quitinete")
					_colocar_dev(_pe_dev_logico)
					ir_para(destino)
				else:
					# Sem caminhada ou sem passagem: corte curto, nunca deslizar nem atravessar.
					print("Moradia V3B.1: chegada por corte (", CatalogoCaminhada.limitacao(_aparencia) if CatalogoCaminhada.preset_de(_aparencia) == "" else "altura não passa na porta", ")")
					_estado_chegada = "revelando"
		"revelando":
			if not _figura.visible and _relogio_chegada >= DURACAO_CORTE * 0.5:
				_colocar_dev(_ponto_livre_dev(CatalogoMoradiasV1.ponto_dentro("quitinete")))
				_figura.definir_caminhada(_aparencia, "frente", 0, false)
				_figura.visible = true
			if _relogio_chegada >= DURACAO_CORTE:
				_estado_chegada = "entrando_dev"
				_relogio_chegada = 0.0
		"entrando_dev":
			if CatalogoCaminhada.preset_de(_aparencia) != "":
				_passo_dev(delta)
			var dentro := _destino_dev if cruza_porta() and _destino_dev != Vector2.ZERO else CatalogoMoradiasV1.ponto_dentro("quitinete")
			var chegou := _pe_dev_logico.distance_to(dentro) <= 8.0 or not cruza_porta()
			if not chegou and (_rota_dev == null or not _rota_dev.em_rota()):
				ir_para(dentro)
				return
			if chegou and (_rota_dev == null or not _rota_dev.em_rota()):
				if _pet != null and _tipo_pet in ["cachorro", "gato"]:
					_pet.visible = true
					_colocar_pet(CatalogoMoradiasV1.ponto_porta("quitinete") + Vector2(-8, 4))
					_estado_chegada = "entrando_pet"
					_relogio_chegada = 0.0
					_destino_pet_chegada = CatalogoMoradiasV1.pe_pet("quitinete")
					_ir_pet_para(_destino_pet_chegada)
				else:
					if _pet != null and _tipo_pet == "peixe":
						_pet.visible = true
						_colocar_pet(canto_pet)
					_estado_chegada = "fechando"
					_relogio_chegada = 0.0
		"entrando_pet":
			var vao := CatalogoMoradiasV1.ponto_porta("quitinete").x - 36.0
			var pet_dentro := _pet == null or _pe_do_pet().x <= vao
			# Fecha assim que o pet sai do vão; ele termina a caminhada até o canto com a porta fechando.
			if pet_dentro:
				_estado_chegada = "fechando"
				_relogio_chegada = 0.0
			elif (_rota == null or not _rota.em_rota()) and not pet_dentro:
				if _destino_pet_chegada == Vector2.ZERO:
					_destino_pet_chegada = CatalogoMoradiasV1.pe_pet("quitinete")
				_ir_pet_para(_destino_pet_chegada)
		"fechando":
			_quadro_porta = maxi(0, 6 - int(_relogio_chegada / CatalogoPortaV3B.DURACAO_QUADRO))
			_definir_porta(_quadro_porta)
			if _quadro_porta == 0:
				_estado_chegada = "observar"
				_relogio_chegada = 0.0
				_olhando = 0.0
				if CatalogoCaminhada.tem_repouso_direcional(CatalogoCaminhada.preset_de(_aparencia)):
					_figura.definir_caminhada(_aparencia, "costas", 0, false, "costas")
		"observar":
			_olhando += delta
			# Olhar em volta só com as poses de repouso direcionais; sem elas, fica de frente.
			if not CatalogoCaminhada.tem_repouso_direcional(CatalogoCaminhada.preset_de(_aparencia)):
				if _olhando > 0.6:
					_encerrar_chegada()
				return
			if _olhando > 0.45:
				_figura.definir_caminhada(_aparencia, "esquerda", 0, false, "esquerda")
			if _olhando > 0.90:
				_figura.definir_caminhada(_aparencia, "direita", 0, false, "direita")
			if _olhando > 1.35:
				_figura.definir_caminhada(_aparencia, "frente", 0, false)
				_encerrar_chegada()


func _encerrar_chegada() -> void:
	chegada_ativa = false
	controle_liberado = true
	_estado_chegada = ""
	_definir_porta(0)
	_figura.visible = true
	if Game != null:
		Game.chegada_pendente = false


func _passo_dev(delta: float) -> void:
	if not pode_andar():
		if _rota_dev != null and _rota_dev.em_rota():
			_rota_dev.cancelar()
		_andando_dev = false
		return
	if _rota_dev == null or not _rota_dev.em_rota():
		if _andando_dev:
			_andando_dev = false
			_figura.definir_caminhada(_aparencia, _dir_dev, 0, false, _dir_dev if CatalogoCaminhada.tem_repouso_direcional(CatalogoCaminhada.preset_de(_aparencia)) else "frente")
		return
	var anterior := _pe_dev_logico
	var novo := _rota_dev.avancar(anterior, delta, false)
	if _nav_dev != null and not _nav_dev.trecho_livre(anterior, novo, _dyn_dev()):
		_rota_dev.cancelar()
		_andando_dev = false
		_figura.definir_caminhada(_aparencia, _dir_dev, 0, false)
		if _destino_dev != Vector2.ZERO:
			ir_para(_destino_dev)
		return
	_pe_dev_logico = novo
	var v := novo - anterior
	if v.length() > 0.001:
		_dir_dev = CatalogoCaminhada.direcao_do_vetor(v)
		var vel := CatalogoCaminhada.velocidade(_dir_dev)
		_fase_dev = CatalogoCaminhada.avancar_fase(_fase_dev, v.length(), vel)
		_quadro_dev = CatalogoCaminhada.quadro_de_fase(_fase_dev, _reduzir_movimento())
		_andando_dev = true
		if CatalogoCaminhada.preset_de(_aparencia) != "":
			_figura.definir_caminhada(_aparencia, _dir_dev, _quadro_dev, true)
		_colocar_dev(_pe_dev_logico)
	else:
		_andando_dev = false
	if _rota_dev == null or not _rota_dev.em_rota():
		_andando_dev = false
		_figura.definir_caminhada(_aparencia, _dir_dev, 0, false, "frente")
		_colocar_dev(_pe_dev_logico)


func _passo_rotina() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var destinos := RotinaCasaV3B.destinos(piso)
	var atividade := RotinaCasaV3B.proxima(_rotina_i)
	_rotina_i += 1
	if atividade == "descansar" or atividade == "observar":
		_figura.definir_caminhada(_aparencia, "frente", 0, false)
		_figura.tocar_expressao("neutro", 1.2)
		return
	var alvo: Vector2 = destinos.get(atividade, destinos["circular"])
	if atividade == "cama":
		var ponto_cama := CatalogoMoradiasV1.ponto_aproximacao("quitinete", "dormir")
		if ponto_cama != Vector2.ZERO:
			alvo = ponto_cama
	elif atividade == "mesa":
		var ponto_mesa := CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao")
		if ponto_mesa != Vector2.ZERO:
			alvo = ponto_mesa
	if atividade == "circular":
		alvo = Vector2(_sorteio.randf_range(piso.position.x + 40.0, piso.end.x - 80.0), _sorteio.randf_range(piso.position.y + 10.0, piso.end.y - 8.0))
	ir_para(alvo)


func _seguir_pet() -> void:
	if _pet == null or _tipo_pet not in ["cachorro", "gato"] or _reduzir_movimento():
		return
	if _rota != null and _rota.em_rota():
		return
	# Só segue o dono quando está à toa: não levanta de dormir, comer ou latir para andar.
	if _motor != null and _motor.estado != CatalogoPets.descanso(_tipo_pet, false):
		return
	if _pe_do_pet().distance_to(_pe_dev_logico) < 78.0:
		return
	if _sorteio.randf() > 0.02:
		return
	var alvo := _pe_dev_logico + Vector2(-42.0 if _pe_dev_logico.x > 300.0 else 42.0, 6.0)
	_ir_pet_para(alvo)


func _comecar_contato_porta() -> void:
	_dir_dev = "esquerda"
	if CatalogoCaminhada.tem_alcance(CatalogoCaminhada.preset_de(_aparencia)):
		_figura.definir_alcance(_aparencia)
	else:
		_figura.definir_caminhada(_aparencia, "esquerda", 0, false, "esquerda")
	_alcance = true
	_relogio_chegada = 0.0


func _ligar_motor(pet: Dictionary) -> void:
	_motor = MotorScript.new()
	_rota = RotaScript.new()
	_motor.configurar(_raca_pet, pet, int(_sorteio.randi()), {"rota_timeout_s": 24.0})
	_motor.estado_mudou.connect(_ao_estado_motor)
	_motor.destino_solicitado.connect(_ao_destino)
	_motor.consumo_solicitado.connect(_ao_consumo)
	_motor.necessidades_mudaram.connect(func(_valores: Dictionary) -> void: _gravar_necessidades())
	_rota.chegou.connect(_ao_chegar)
	_gravar_necessidades()


func _ao_tempo(_state: GameState) -> void:
	if _motor == null or Game.state == null:
		return
	_motor.aplicar_necessidades(Game.state.pet.get("necessidades", {}))


func _ao_destino(destino: String, token: int) -> void:
	if _pet == null or _tipo_pet == "peixe" or (_reduzir_movimento() and not circulacao_casa):
		_motor.rota_falhou(token)
		return
	if chegada_ativa:
		_motor.rota_falhou(token)
		return
	var pe := _pe_do_pet()
	var alvo := _ponto_passeio() if destino == "passeio" else pe
	if circulacao_casa:
		alvo = _ponto_livre_pet()
	if pe.distance_to(alvo) < 8.0:
		_motor.chegou_destino(token, _contexto())
		return
	_pet.definir_olhando_direita(alvo.x >= pe.x)
	var velocidade := VEL_PET_GATO if _tipo_pet == "gato" else VEL_PET_CAO
	if circulacao_casa:
		_montar_navegacao()
		var rota: PackedVector2Array = _nav_pet.rota(pe, alvo, _dyn_pet()) if _nav_pet != null else PackedVector2Array()
		if rota.is_empty():
			_motor.rota_falhou(token)
			return
		_rota.iniciar(token, rota, velocidade)
		_rota_pet_nav = true
	else:
		_rota.iniciar(token, PackedVector2Array([alvo]), velocidade)
		_rota_pet_nav = false
	_rota_do_motor = true
	_andando = true
	_deslocou_pet = false
	_aplicar_estado()


func _ao_chegar(token: int) -> void:
	if _motor == null:
		return
	_andando = false
	_deslocou_pet = false
	_rota_pet_nav = false
	_rota_do_motor = false
	_no_ar = false
	_motor.chegou_destino(token, _contexto())
	_aplicar_estado()


func _ao_consumo(recurso: String, token: int) -> void:
	if _motor == null:
		return
	var ctx := _contexto()
	var aceito := bool(ctx.get("comida_disponivel" if recurso == "comida" else "agua_disponivel", false))
	_motor.confirmar_consumo(token, aceito)
	_gravar_necessidades()
	_aplicar_estado()


func _contexto() -> Dictionary:
	return NecessidadesPet.contexto_casa(_reduzir_movimento(), recursos_captura)


func _ponto_passeio() -> Vector2:
	var r := area_passeio
	return Vector2(_sorteio.randf_range(r.position.x, r.end.x), _sorteio.randf_range(r.position.y, r.end.y)).round()


func _ponto_livre_pet() -> Vector2:
	_montar_navegacao()
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	for i in 12:
		var cand := Vector2(_sorteio.randf_range(piso.position.x + 16.0, piso.end.x - 24.0), _sorteio.randf_range(piso.position.y + 8.0, piso.end.y - 6.0))
		if _nav_pet != null and _nav_pet.livre(cand, _dyn_pet()) and cand.distance_to(_pe_dev_logico) > 36.0:
			return cand
	return _ponto_passeio()


func _ir_pet_para(destino: Vector2) -> bool:
	if _pet == null or _tipo_pet == "peixe" or _rota == null:
		return false
	_montar_navegacao()
	var pe := _pe_do_pet()
	var rota: PackedVector2Array = PackedVector2Array([destino])
	if circulacao_casa and _nav_pet != null:
		var alvo := destino
		if not _nav_pet.livre(alvo, _dyn_pet()):
			alvo = _nav_pet.ponto_livre_proximo(destino, _dyn_pet())
		if not _nav_pet.livre(pe, _dyn_pet()):
			pe = _nav_pet.ponto_livre_proximo(pe, _dyn_pet())
			_colocar_pet(pe)
		rota = _nav_pet.rota(pe, alvo, _dyn_pet())
		if rota.is_empty():
			return false
	var vel := VEL_PET_GATO if _tipo_pet == "gato" else VEL_PET_CAO
	_rota.iniciar(maxi(1, _token_dev + 50), rota, vel)
	_rota_pet_nav = circulacao_casa
	_rota_do_motor = false
	_andando = true
	return true


## A animação segue o que o pet está fazendo de verdade na tela, não só o pedido do motor.
## Em rota: anda (parado, com reduzir movimento). Parado com o motor em "andar": descanso.
## Fora de rota: a ação do motor (dormir, comer, latir...). Assim ele nunca desliza deitado
## nem atravessa a casa em pé parado.
func _aplicar_estado() -> void:
	if _pet == null or _motor == null:
		return
	_pet.tocar(acao_visual())


func acao_visual() -> String:
	if _motor == null:
		return ""
	var acao := _motor.estado
	if _pet_em_rota():
		return CatalogoPets.descanso(_tipo_pet, true) if _reduzir_movimento() else "andar"
	if acao == "andar" or acao == "":
		return CatalogoPets.descanso(_tipo_pet, _reduzir_movimento())
	return acao


func _pet_em_rota() -> bool:
	return _rota != null and _rota.em_rota() and _tipo_pet != "peixe"


## O motor mudou de ideia: se começou uma ação (dormir, comer, latir, carinho) ou desistiu da
## própria rota (tempo esgotado), o pet para onde está em vez de continuar deslizando.
## Na chegada pela porta a rota é da cena e não é interrompida.
func _ao_estado_motor(estado: String) -> void:
	if estado != "andar" and _pet_em_rota() and not chegada_ativa:
		var descanso := CatalogoPets.descanso(_tipo_pet, false)
		if estado != descanso or _rota_do_motor:
			_rota.cancelar()
			_rota_do_motor = false
			_rota_pet_nav = false
			_andando = false
			_deslocou_pet = false
			_no_ar = false
	_aplicar_estado()


func _reduzir_movimento() -> bool:
	if not is_inside_tree():
		return false
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))


func _limitar_passeio(pe: Vector2) -> Vector2:
	if circulacao_casa:
		var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
		return Vector2(clampf(pe.x, piso.position.x, piso.end.x), clampf(pe.y, piso.position.y, piso.end.y))
	var r := area_passeio
	var y0 := minf(r.position.y, canto_pet.y)
	var y1 := maxf(r.end.y, canto_pet.y)
	return Vector2(clampf(pe.x, r.position.x, r.end.x), clampf(pe.y, y0, y1))


func _gravar_necessidades() -> void:
	if _motor == null or Game.state == null:
		return
	NecessidadesPet.gravar(Game.state, _motor.necessidades)


func _garantir_pet() -> void:
	if _pet != null and is_instance_valid(_pet):
		return
	_pet = CompositorPet.new()
	add_child(_pet)


func _soltar_pet() -> void:
	if _rota != null:
		_rota.cancelar()
	if _motor != null:
		_motor.definir_ativo(false)
		_gravar_necessidades()
	_motor = null
	_rota = null
	Game.pet_dormindo = false
	if _pet == null:
		return
	_pet.encerrar()
	_pet.queue_free()
	_pet = null
	_pe_pet_logico = Vector2.ZERO
	_deslocou_pet = false
	_andando = false


func _ancora_pet() -> Vector2:
	if CatalogoPets.sprite_v2(_raca_pet) or CatalogoPets.animacao_pronta(_raca_pet):
		return CatalogoPets.ANCORA
	return Vector2(0, CatalogoPets.PE_FALLBACK_CASA)


func _pe_do_pet() -> Vector2:
	if _pet == null:
		return canto_pet
	return _pe_pet_logico


func _colocar_pet(pe: Vector2) -> void:
	if _pet == null:
		return
	_pe_pet_logico = pe
	_pet.position = (pe - _ancora_pet() - Vector2(0, 2 if _no_ar else 0)).round()
	_pet.z_index = int(pe.y)


func _colocar_dev(pe: Vector2) -> void:
	_pe_dev_logico = pe
	_figura.position = (pe - _figura.ancora_pes()).round()
	_figura.z_index = int(pe.y)
	pe_personagem = pe


func _montar_navegacao() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var fechada := _quadro_porta <= 0
	var obst := CatalogoMoradiasV1.obstaculos_palco("quitinete", _layout if not _layout.is_empty() else CatalogoMoradiasV1.layout_inicial(), fechada)
	_nav_dev = NavegacaoPisoMoradia.new(piso, obst, Vector2(17, 5))
	_nav_pet = NavegacaoPisoMoradia.new(piso, obst, Vector2(12, 4))


func _dyn_dev() -> Array[Rect2]:
	var a: Array[Rect2] = []
	if _pet != null and _pet.visible and _tipo_pet in ["cachorro", "gato"]:
		a.append(Rect2(_pe_pet_logico - Vector2(13, 5), Vector2(26, 10)))
	return a


func _dyn_pet() -> Array[Rect2]:
	var a: Array[Rect2] = []
	if _figura != null and _figura.visible:
		a.append(Rect2(_pe_dev_logico - Vector2(18, 6), Vector2(36, 12)))
	return a


func _quarto() -> CompositorMoradia:
	var pai := get_parent()
	if pai == null:
		return null
	return pai.get_node_or_null("Quarto") as CompositorMoradia


func _anexar_ao_quarto() -> void:
	var quarto := _quarto()
	if quarto == null:
		return
	if _figura != null:
		quarto.anexar_ator(_figura)
	if _pet != null:
		quarto.anexar_ator(_pet)


func _definir_porta(quadro: int) -> void:
	_quadro_porta = quadro
	var quarto := _quarto()
	if quarto != null:
		quarto.definir_quadro_porta(quadro)


func _ordenar() -> void:
	if _figura != null:
		_figura.z_index = int(_pe_dev_logico.y)
	if _pet != null:
		_pet.z_index = int(_pe_pet_logico.y)


func _notification(what: int) -> void:
	if _motor == null:
		return
	if what == NOTIFICATION_PAUSED:
		_motor.pausar(true)
	elif what == NOTIFICATION_UNPAUSED:
		_motor.pausar(false)


func _exit_tree() -> void:
	_soltar_pet()
	if Game.tempo_mudou.is_connected(_ao_tempo):
		Game.tempo_mudou.disconnect(_ao_tempo)
