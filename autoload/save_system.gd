extends Node
## Save local em JSON (user://save.json). Escreve primeiro num arquivo temporário
## e só depois troca, para não corromper o save se o app fechar no meio.

const ARQUIVO := "save.json"
const TEMPORARIO := "save.json.tmp"


func tem_save() -> bool:
	return FileAccess.file_exists("user://" + ARQUIVO)


func escrever(dados: Dictionary) -> Error:
	var f := FileAccess.open("user://" + TEMPORARIO, FileAccess.WRITE)
	if f == null:
		push_error("Não consegui salvar: %s" % error_string(FileAccess.get_open_error()))
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(dados, "\t"))
	f.close()
	var dir := DirAccess.open("user://")
	if dir.file_exists(ARQUIVO):
		dir.remove(ARQUIVO)
	return dir.rename(TEMPORARIO, ARQUIVO)


func ler() -> Dictionary:
	if not tem_save():
		return {}
	var texto := FileAccess.get_file_as_string("user://" + ARQUIVO)
	var dados = JSON.parse_string(texto)
	if typeof(dados) != TYPE_DICTIONARY:
		push_warning("Save ilegível, ignorando.")
		return {}
	return dados


func apagar() -> void:
	if tem_save():
		DirAccess.remove_absolute("user://" + ARQUIVO)
