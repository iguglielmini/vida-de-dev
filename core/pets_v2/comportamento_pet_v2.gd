class_name ComportamentoPetV2
extends RefCounted
## Motor de referência, independente de cena, save, economia e relógio global.
## Necessidades são DÉFICITS 0..100. game_minutes alteram déficits;
## segundos da cena dirigem somente ações/locomoção e decisões.
## Não consome inventário, cobra dinheiro, muda humor do jogador nem cria Timer.
signal estado_mudou(estado: String)
signal destino_solicitado(destino: String, token: int)
signal consumo_solicitado(recurso: String, token: int)
signal pedido_cancelado(token: int)
signal acao_finalizada(acao: String)
signal pedido_atencao(necessidade: String)
signal necessidades_mudaram(valores: Dictionary)

const ESPECIES := {
	"caramelo":"cachorro", "pug":"cachorro", "golden":"cachorro", "salsicha":"cachorro",
	"laranja":"gato", "frajola":"gato", "siames":"gato", "persa":"gato",
	"peixe":"peixe", "peixinho":"peixe"
}
const PARAMETROS := {
	"taxas_minuto":{"fome":0.10, "sede":0.13, "atencao":0.08, "cansaco":0.10},
	"taxa_peixe_fome":0.055,
	"limiares":{"fome":62.0,"sede":60.0,"atencao":70.0,"cansaco":72.0},
	"alivio":{"fome":50.0,"sede":55.0,"atencao":45.0,"cansaco":45.0},
	"duracoes_s":{"latir":0.50,"miar":0.56,"comer":2.0,"beber":1.62,"carinho":0.96,"dormir":7.0,"peixe_comer":1.46,"observar":1.17},
	"intervalo_decisao_s":0.6, "intervalo_vocal_s":12.0,
	"rota_timeout_s":8.0, "consumo_timeout_s":3.0,
	"passeio_min_s":3.0,"passeio_max_s":6.0,"repetir_s":2.0
}

var id_pet := ""
var especie := ""
var estado := ""
var necessidades: Dictionary = {}
var parametros: Dictionary = PARAMETROS.duplicate(true)
var rng := RandomNumberGenerator.new()
var _ctx: Dictionary = {}
var _token := 0
var _rota_token := 0
var _destino := ""
var _consumo_token := 0
var _recurso := ""
var _restante := 0.0
var _rota_restante := 0.0
var _consumo_restante := 0.0
var _decisao := 0.0
var _vocal := 0.0
var _passeio := 0.0
var _repetir := 0.0
var _pausado := false
var _ativo := true

func configurar(id: String, salvo: Dictionary = {}, seed_rng: int = 1, ajustes: Dictionary = {}) -> bool:
	cancelar_transitorios()
	id_pet = id
	especie = ESPECIES.get(id, "")
	parametros = PARAMETROS.duplicate(true)
	# Só aceita valores finitos e não negativos para chaves conhecidas.
	for k in ajustes:
		if not parametros.has(k):
			continue
		if parametros[k] is Dictionary and ajustes[k] is Dictionary:
			for sub in ajustes[k]:
				if parametros[k].has(sub) and _numero_valido(ajustes[k][sub]):
					parametros[k][sub] = maxf(0.001, float(ajustes[k][sub]))
		elif _numero_valido(ajustes[k]):
			parametros[k] = maxf(0.001, float(ajustes[k]))
	rng.seed = seed_rng
	necessidades = {}
	_ctx = {}
	_pausado = false
	_ativo = true
	_decisao = 0.0
	_vocal = 0.0
	_repetir = 0.0
	_passeio = rng.randf_range(float(parametros["passeio_min_s"]), maxf(float(parametros["passeio_min_s"]),float(parametros["passeio_max_s"])))
	if especie.is_empty():
		_set_estado("")
		return false
	var padrao := {"fome":20.0, "sede":18.0, "atencao":15.0, "cansaco":10.0}
	var raw: Dictionary = {}
	if salvo.get("necessidades", null) is Dictionary:
		raw = salvo["necessidades"]
	else:
		raw = salvo
	var chaves := ["fome"] if especie == "peixe" else ["fome","sede","atencao","cansaco"]
	for k in chaves:
		var valor = raw.get(k,padrao[k])
		necessidades[k] = clampf(float(valor),0.0,100.0) if _numero_valido(valor) else padrao[k]
	_set_estado(_base())
	necessidades_mudaram.emit(necessidades.duplicate())
	return true

func _numero_valido(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

func id_arte() -> String:
	return "peixinho" if especie == "peixe" else id_pet

func _base() -> String:
	return "nadar" if especie == "peixe" else ("parado" if not especie.is_empty() else "")

func serializar() -> Dictionary:
	# Persistir somente déficits, jamais estado/tokens/consumos em voo.
	return {"versao":1,"necessidades":necessidades.duplicate(true)}

func aplicar_necessidades(valores: Dictionary) -> void:
	for k in necessidades:
		if valores.has(k) and _numero_valido(valores[k]):
			necessidades[k] = clampf(float(valores[k]),0.0,100.0)
	necessidades_mudaram.emit(necessidades.duplicate())

func avancar_tempo_jogo(minutos: float) -> void:
	# Única fonte de crescimento: relógio real do jogo. Não chamar via delta.
	if especie.is_empty() or _pausado or not is_finite(minutos) or minutos <= 0.0:
		return
	for k in necessidades:
		if k == "cansaco" and estado == "dormir":
			continue
		var taxa: float = parametros["taxa_peixe_fome"] if especie == "peixe" else parametros["taxas_minuto"][k]
		necessidades[k] = clampf(float(necessidades[k]) + taxa * minutos,0.0,100.0)
	necessidades_mudaram.emit(necessidades.duplicate())

func pausar(valor: bool) -> void:
	_pausado = valor

func definir_ativo(valor: bool) -> void:
	# Fora da cena, necessidades podem evoluir pelo relógio do jogo, mas
	# não existem decisões/ações visuais ou pedidos de consumo novos.
	_ativo = valor
	if not valor:
		cancelar_transitorios()
		_set_estado(_base())

func atualizar_contexto(contexto: Dictionary) -> void:
	# Contexto é snapshot autoritativo do jogo. Não supõe comida ou água.
	_ctx = contexto.duplicate()

func atualizar(delta_s: float, contexto: Dictionary) -> void:
	atualizar_contexto(contexto)
	if especie.is_empty() or _pausado or not _ativo or not is_finite(delta_s) or delta_s <= 0.0:
		return
	# Não simula vários minutos de decisões numa retomada de frame.
	var dt := minf(delta_s,0.5)
	_vocal = maxf(0.0,_vocal-dt)
	_passeio = maxf(0.0,_passeio-dt)
	_repetir = maxf(0.0,_repetir-dt)
	if _consumo_token != 0:
		_consumo_restante -= dt
		if _consumo_restante <= 0.0:
			var t := _consumo_token
			_limpar_consumo()
			_repetir = float(parametros["repetir_s"])
			_set_estado(_base())
			pedido_cancelado.emit(t)
		return
	if estado == "andar":
		_rota_restante -= dt
		if _rota_restante <= 0.0:
			rota_falhou(_rota_token)
		return
	if estado != _base():
		_restante -= dt
		if _restante <= 0.0:
			_finalizar_acao()
		return
	_decisao -= dt
	if _decisao <= 0.0 and _repetir <= 0.0:
		_decisao = float(parametros["intervalo_decisao_s"])
		_decidir()

func _alto(k: String) -> bool:
	return necessidades.has(k) and float(necessidades[k]) >= float(parametros["limiares"][k])

func _disponivel(recurso: String) -> bool:
	return bool(_ctx.get("comida_disponivel" if recurso == "comida" else "agua_disponivel",false))

func _livre() -> bool:
	return not especie.is_empty() and _ativo and not _pausado and estado == _base() and _consumo_token == 0

func _decidir() -> void:
	if not _livre():
		return
	if _alto("sede") and _disponivel("agua"):
		if _buscar_recurso("agua"):
			return
	if _alto("fome") and _disponivel("comida"):
		if _buscar_recurso("comida"):
			return
	if especie == "peixe":
		if _alto("fome") and _vocal <= 0.0:
			_vocal = float(parametros["intervalo_vocal_s"])
			pedido_atencao.emit("fome")
		return
	var necessidade := ""
	if _alto("sede") and not _disponivel("agua"):
		necessidade = "sede"
	elif _alto("fome") and not _disponivel("comida"):
		necessidade = "fome"
	elif _alto("atencao"):
		necessidade = "atencao"
	if not necessidade.is_empty() and _vocal <= 0.0:
		_vocal = float(parametros["intervalo_vocal_s"])
		_iniciar("latir" if especie == "cachorro" else "miar")
		pedido_atencao.emit(necessidade)
		return
	if _alto("cansaco") and bool(_ctx.get("pode_dormir",true)):
		if bool(_ctx.get("rota_sono",false)):
			_pedir_rota("sono")
		else:
			_iniciar("dormir")
		return
	if _passeio <= 0.0 and bool(_ctx.get("pode_andar",false)):
		_passeio = rng.randf_range(float(parametros["passeio_min_s"]),maxf(float(parametros["passeio_min_s"]),float(parametros["passeio_max_s"])))
		_pedir_rota("passeio")

func solicitar_comida(contexto: Dictionary) -> bool:
	atualizar_contexto(contexto)
	return _livre() and _buscar_recurso("comida")

func solicitar_agua(contexto: Dictionary) -> bool:
	atualizar_contexto(contexto)
	return _livre() and especie != "peixe" and _buscar_recurso("agua")

func solicitar_carinho() -> bool:
	if especie.is_empty() or especie == "peixe" or not _ativo or _pausado or _consumo_token != 0:
		return false
	# Não interrompe alimentação já confirmada; permite carinho durante
	# passeio, repouso, sono ou pedido vocal, sem concluir ação cancelada.
	if estado in ["comer","beber","carinho"]:
		return false
	cancelar_transitorios()
	_iniciar("carinho")
	_aliviar("atencao")
	return true

func solicitar_observar() -> bool:
	if especie != "peixe" or not _livre():
		return false
	_iniciar("observar")
	return true

func solicitar_dormir(contexto: Dictionary) -> bool:
	atualizar_contexto(contexto)
	if not _livre() or especie == "peixe" or not bool(_ctx.get("pode_dormir",true)):
		return false
	if bool(_ctx.get("rota_sono",false)):
		_pedir_rota("sono")
	else:
		_iniciar("dormir")
	return true

func _buscar_recurso(recurso: String) -> bool:
	if not _disponivel(recurso) or (especie == "peixe" and recurso == "agua"):
		return false
	var deficit := "fome" if recurso == "comida" else "sede"
	if float(necessidades.get(deficit,0.0)) < 1.0:
		return false
	var chave_rota := "rota_comida" if recurso == "comida" else "rota_agua"
	if especie != "peixe" and bool(_ctx.get(chave_rota,false)):
		_pedir_rota(recurso)
		return true
	# Na quitinete sem pote separado, compositor mostra pote incorporado.
	if especie != "peixe" and not bool(_ctx.get("pote_embutido",true)):
		return false
	_pedir_consumo(recurso)
	return true

func _pedir_rota(destino: String) -> void:
	_token += 1
	_rota_token = _token
	_destino = destino
	_rota_restante = float(parametros["rota_timeout_s"])
	_set_estado("andar")
	destino_solicitado.emit(destino,_rota_token)

func chegou_destino(token: int, contexto: Dictionary) -> bool:
	if estado != "andar" or token == 0 or token != _rota_token or _pausado or not _ativo:
		return false
	atualizar_contexto(contexto)
	var destino := _destino
	_limpar_rota()
	_set_estado(_base())
	if destino == "sono" and bool(_ctx.get("pode_dormir",true)):
		_iniciar("dormir")
	elif destino in ["comida","agua"] and _disponivel(destino):
		_pedir_consumo(destino)
	else:
		_repetir = float(parametros["repetir_s"])
	return true

func rota_falhou(token: int) -> bool:
	if estado != "andar" or token == 0 or token != _rota_token:
		return false
	_limpar_rota()
	_repetir = float(parametros["repetir_s"])
	_set_estado(_base())
	return true

func _pedir_consumo(recurso: String) -> void:
	_token += 1
	_consumo_token = _token
	_recurso = recurso
	_consumo_restante = float(parametros["consumo_timeout_s"])
	consumo_solicitado.emit(recurso,_consumo_token)

func confirmar_consumo(token: int, aceito: bool) -> bool:
	# Adaptador autoritativo deve validar/disponibilizar e confirmar de
	# forma síncrona. Token repetido/atrasado não concede alívio.
	if token == 0 or token != _consumo_token or _pausado or not _ativo:
		return false
	var recurso := _recurso
	_limpar_consumo()
	if not aceito:
		_repetir = float(parametros["repetir_s"])
		return true
	_iniciar("comer" if recurso == "comida" else "beber")
	_aliviar("fome" if recurso == "comida" else "sede")
	return true

func _aliviar(k: String) -> void:
	if necessidades.has(k):
		necessidades[k] = clampf(float(necessidades[k])-float(parametros["alivio"][k]),0.0,100.0)
		necessidades_mudaram.emit(necessidades.duplicate())

func _iniciar(acao: String) -> void:
	var chave := "peixe_comer" if especie == "peixe" and acao == "comer" else acao
	_restante = float(parametros["duracoes_s"].get(chave,1.0))
	_set_estado(acao)

func _finalizar_acao() -> void:
	var anterior := estado
	_restante = 0.0
	# Descanso só recupera déficit ao completar, não por interromper.
	if anterior == "dormir":
		_aliviar("cansaco")
	_repetir = float(parametros["repetir_s"])
	_set_estado(_base())
	acao_finalizada.emit(anterior)

func _set_estado(novo: String) -> void:
	if estado == novo:
		return
	estado = novo
	estado_mudou.emit(estado)

func _limpar_rota() -> void:
	_rota_token = 0
	_destino = ""
	_rota_restante = 0.0

func _limpar_consumo() -> void:
	_consumo_token = 0
	_recurso = ""
	_consumo_restante = 0.0

func cancelar_transitorios() -> void:
	var pedido := _consumo_token
	_limpar_rota()
	_limpar_consumo()
	_restante = 0.0
	if pedido != 0:
		pedido_cancelado.emit(pedido)
	_set_estado(_base())

func token_rota() -> int:
	return _rota_token

func token_consumo() -> int:
	return _consumo_token
