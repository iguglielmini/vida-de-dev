# Validação do pacote

- Python 3 + Pillow: `python3 tools/validar_entrevista_v2.py` — **603 verificações, 0 falhas**. Verifica arquivos/dimensões/alpha/margens, área útil e sobreposição declarada, raízes, nós, opções, encaminhamentos, terminação, alcance e faixa de delta. Embaralhamento é teste de integridade dos dados e não prova motor implementado.
- Godot 4.8.stable: importação headless em projeto temporário isolado — saída 0.
- `godot --headless -s tools/verificar_importacao.gd` no projeto temporário — **26 texturas conferidas, 0 falhas**.

Não foi executada a cena real do repositório, a suíte do jogo, teste de cliques, renderização de UI ou gameplay. Nenhuma alteração de código/save/commit/push. Os mockups são referência visual, não evidência de execução. A qualidade das perguntas e o balanceamento exigem revisão do Tech Lead e QA; o piloto não cobre todas as combinações de especialização e senioridade.
