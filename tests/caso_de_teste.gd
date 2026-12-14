extends RefCounted
## Base dos testes. Cada método que começa com "test_" vira um teste.

var falhas: Array[String] = []


func igual(obtido, esperado, contexto := "") -> void:
	if obtido != esperado:
		falhas.append("esperado %s, veio %s %s" % [str(esperado), str(obtido), contexto])


func verdadeiro(condicao: bool, contexto := "") -> void:
	if not condicao:
		falhas.append("esperado verdadeiro %s" % contexto)
