# Pipeline de assets

## Produção

A arte de personagem, objeto, mobília, cenário, equipamento, pet e identidade visual é produzida fora do Godot, de preferência em ZIP com manifesto JSON e um `LEIA-ME`. Os pacotes já integrados estão na raiz, com nomes `vida-de-dev-*.zip`, e os textos de integração `LEIA-ME-*.md`.

## Integração

O agente de código importa, aponta os caminhos em `CatalogoPaper`, compõe, anima, recolore, persiste ids e testa. Não redesenha pixel aprovado. Não troca arte aprovada por alternativa procedural.

Passos:

1. Produção.
2. Aprovação da referência visual.
3. Produção dos PNG e do manifesto.
4. `python3 tools/validar_paper.py`.
5. Integração no Godot, com importação sem compressão destrutiva.
6. Testes de `tests/test_paper_doll.gd` e da suíte.
7. Captura real do Godot.
8. Aprovação visual.
9. Atualização desta documentação.

Um pacote pode estar no passo 5 ou 6 sem estar no 8. Os pacotes de expressão, piscar, fala e respiração estão integrados e cobertos por teste. A aprovação visual formal de cada piloto continua sendo uma decisão do projeto, separada do teste automático.

## Contrato técnico em uso

- Canvas, pés, ordem e âncoras: `prova.json` versão 2.
- Coleção: `colecao_aprovada/colecao.json`.
- Corpos e alturas: `expansao_corpos.json`.
- Cabelos: `expansao_cabelos.json`.
- Expressões: `expansao_expressoes.json`.
- Piscar e fala: `expansao_animacoes_rosto.json`.
- Respiração: `expansao_respiracao.json`.
- Guia de produção: `assets/art/personagem/paper/guia_producao.md`.
- Contrato legado: `assets/art/personagem/paper/v1/`.

`tools/template_paper.py`, `montar_camadas.py` e `acabar_cabecas.py` ajudam a produção. Não geram um substituto da coleção aprovada.
