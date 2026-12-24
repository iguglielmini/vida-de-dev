extends RefCounted
## Apoio para os verificadores de cena que precisam da casa jogável: conclui a
## distribuição inicial (ADR 0015) pelo caminho real do domínio, ponto a ponto com IDs
## em sequência, e começa a carreira. Não faz nada se a distribuição já foi feita.
## A distribuição em si é verificada em tests/verificar_evolucao.gd e no verificar_introducao.

static func concluir_distribuicao(s: GameState) -> void:
	if s == null or not Progressao.gate_pendente(s):
		return
	var i := 0
	while Progressao.saldo(s, Progressao.POOL_LIVRES) > 0:
		Progressao.atribuir(s, Progressao.HARD[i % Progressao.HARD.size()], Progressao.POOL_LIVRES, Progressao.proxima_operacao(s))
		i += 1
	Progressao.comecar_carreira(s)
