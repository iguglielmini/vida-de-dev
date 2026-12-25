class_name JanelaDevLab
extends Control
## DevLab V1 (ADR 0019): adaptador entre o componente DevLab e o jogo real. Abre sobre a
## quitinete cobrindo o palco inteiro (sem HUD por trás, sem navegação duplicada), liga
## os pedidos da UI ao Game e devolve só resultados canônicos e já gravados.
signal fechado

var lab: DevLab


func _ready() -> void:
	name = "DevLab"
	position = Vector2.ZERO
	size = Vector2(844, 390)
	# Os móveis da moradia usam z_index = y do pé (até ~390); a janela fica acima de tudo do Palco.
	z_as_relative = false
	z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	mouse_filter = Control.MOUSE_FILTER_STOP
	lab = DevLab.new()
	lab.name = "Componente"
	lab.size = size
	add_child(lab)
	lab.iniciar_pedido.connect(_ao_iniciar)
	lab.confirmar_pedido.connect(_ao_confirmar)
	lab.cancelar_pedido.connect(_ao_cancelar)
	lab.sair_pedido.connect(fechar)
	lab.configurar(Estudos.catalogo(), Estudos.perfil(Game.state), false)


func _ao_iniciar(desafio_id: String) -> void:
	if desafio_id.is_empty():
		return
	var r := Game.estudo_iniciar(desafio_id)
	if not bool(r.get("ok", false)):
		lab.informar_rejeicao(str(r.get("motivo", "Treino indisponível agora.")))
		return
	if not lab.abrir_desafio(desafio_id, str(r["tentativa_id"])):
		Game.estudo_cancelar(str(r["tentativa_id"]))
		lab.informar_rejeicao("Treino indisponível agora.")


func _ao_confirmar(resultado_local: Dictionary) -> void:
	# A UI manda a submission e o id; o delta de XP que ela calculou é ignorado.
	var tentativa := str(resultado_local.get("tentativa_id", ""))
	var r := Game.estudo_confirmar(tentativa, resultado_local.get("submission", {}))
	if not bool(r.get("ok", false)):
		lab.informar_rejeicao(str(r.get("motivo", "Não foi possível registrar.")))
		return
	if not lab.confirmar_aplicacao(tentativa, Estudos.perfil(Game.state), r):
		# ACK repetido ou fora de ordem: nada muda na UI nem no save (DL-13).
		return


func _ao_cancelar() -> void:
	var tentativa := str(lab.sessao.tentativa)
	if Game.estudo_cancelar(tentativa) or lab.sessao.estado == "ativa":
		lab.confirmar_cancelamento()
		lab.atualizar_perfil(Estudos.perfil(Game.state))


func fechar() -> void:
	if lab != null and lab._pending:
		lab.informar_rejeicao("Aguarde o registro do resultado.")
		return
	Game.estudo_fechar()
	fechado.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Esc volta uma etapa; no início fecha. Em desafio, pede confirmação da própria UI.
		get_viewport().set_input_as_handled()
		match lab.tela:
			"inicio": fechar()
			"trilhas", "historico", "resultado": lab.mostrar_inicio()
			"desafio": lab._pedir_cancelar()
