extends EtapaNovoJogo
## Etapa 5: resumo antes de começar. Usa Simulation.nova_partida só para exibir valores.

var _vitrine: Vitrine
var _erro: Label


func montar() -> void:
	var s := Simulation.nova_partida(escolhas)
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	var nome_pet := Catalogo.descrever_pet(s.pet)
	_vitrine.mostrar(s.personagem, s.pet, s.nome if s.pet.is_empty() else "%s e %s" % [s.nome, str(s.pet.get("nome", nome_pet))])
	if not s.pet.is_empty():
		_vitrine.apresentar_interacao()

	var coluna := janela(Vector2(312, 0), Vector2(508, ALTURA), 6)
	rotulo(coluna, "TUDO PRONTO, %s?" % s.nome.to_upper(), "Titulo")
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 12)
	grade.add_theme_constant_override("v_separation", 2)
	coluna.add_child(grade)

	var origem: Dictionary = Catalogo.ORIGENS[s.origem]
	var regiao: Dictionary = Catalogo.REGIOES[s.regiao_grupo]
	_item(grade, "Nome", s.nome)
	_item(grade, "Pet", Catalogo.descrever_pet(s.pet))
	_item(grade, "Origem", origem["nome"])
	_item(grade, "Região", "%s, %s" % [s.regiao_lugar, regiao["nome"]])
	_item(grade, "Começa com", Finance.formatar_curto(s.saldo, s.moeda) + " e uma quitinete")
	_item(grade, "Aluguel", Finance.formatar_curto(s.aluguel, s.moeda) + " a cada 30 dias", Paleta.ROSA)
	_item(grade, "Moradia", "Quitinete")
	for divida in s.dividas:
		_item(grade, "Dívida", "%s/mês por %d meses" % [Finance.formatar_curto(divida["parcela"], s.moeda), divida["restantes"]], Paleta.ROSA)

	if not s.pet.is_empty():
		var proposta := CatalogoNovoJogoV2.proposta_pet(str(s.pet.get("raca", "")))
		rotulo(coluna, "Proposta em revisão: +2 %s · %s" % [proposta.get("bonus", ""), proposta.get("onus", "")], "Sub", Paleta.AMARELO)

	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(espaco)
	caixa_dica(coluna, "Cada dia dura 5 minutos. Primeiro objetivo: uma vaga de júnior antes do aluguel vencer.")
	_erro = rotulo(coluna, "", "Sub", Paleta.ROSA)
	_erro.visible = false


func encerrar() -> void:
	if _vitrine:
		_vitrine.cancelar_animacao()


func mostrar_erros(erros: Array) -> void:
	if erros.is_empty():
		_erro.visible = false
		return
	_erro.text = str(erros[0].get("mensagem", ""))
	_erro.visible = true


func _item(grade: GridContainer, chave: String, valor: String, cor := Paleta.PAPEL) -> void:
	var k := rotulo(grade, chave, "Sub")
	k.add_theme_font_size_override("font_size", 19)
	k.custom_minimum_size = Vector2(110, 0)
	rotulo(grade, valor, "", cor)
