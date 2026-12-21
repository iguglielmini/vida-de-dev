# Pipeline de assets

## Produção

A arte de personagem, objeto, mobília, cenário, equipamento, pet e identidade visual é produzida fora do Godot, de preferência em ZIP com manifesto JSON e um texto de integração. O ZIP novo entra em `_arquivo_local/pacotes/recebidos/`. Depois da cópia para `assets/`, o mesmo ZIP vai para `_arquivo_local/pacotes/importados/`. O texto de integração fica em [production/](production/). Referências e prévias ficam em `referencia/`. Nenhum ZIP permanece na raiz.

## Integração

O agente de código importa, aponta os caminhos em `CatalogoPaper`, compõe, anima, recolore, persiste ids e testa. Não redesenha pixel aprovado. Não troca arte aprovada por alternativa procedural.

Passos:

1. Produção.
2. Aprovação da referência visual.
3. Produção dos PNG e do manifesto.
4. `python3 tools/validar_paper.py`. O posto usa `python3 tools/validar_posto_v1.py` e `python3 tools/validar_posto_v2a.py`. Nenhum dos dois altera o validador da coleção frontal.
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
- Cabelos: `expansao_cabelos.json`. Longo e cacheado em uso: `cabelos_frontais_v2/manifesto.json`. Os PNG antigos da coleção ficam para rollback.
- Expressões: `expansao_expressoes.json`.
- Piscar e fala: `expansao_animacoes_rosto.json`.
- Respiração: `expansao_respiracao.json`.
- Guia de produção: `assets/art/personagem/paper/guia_producao.md`.
- Contrato legado: `assets/art/personagem/paper/v1/`.
- Posto V1: `assets/art/personagem/paper/posto_v1/manifesto.json`. Namespace separado. Não substitui `prova.json`.
- Posto V2A: `assets/art/personagem/paper/posto_v2a/manifesto.json`. Personagens novos. Mobília continua no V1.
- Posto V2: `assets/art/personagem/paper/posto_v2/manifesto.json`. 72 geometrias. Mobília continua no V1.
- Menu inicial V2: `assets/art/menu/inicial_v2/manifesto.json`. Candidato visual. Validador: `python3 tools/validar_menu_inicial_v2.py`.
- Pets V2: `assets/art/pets/v2/manifesto.json`. Candidato visual. Validador: `python3 tools/validar_pets_v2.py`. Rollback: `assets/art/pets/*.png`.
- Animações de pets V2: `assets/art/pets/v2_anim/manifesto.json`. Candidato visual. Validadores: `python3 tools/validar_pets_v2_anim.py` e `python3 tools/validar_pets_v2_completo.py`. Rollback estático: `assets/art/pets/v2/`.
- Novo Jogo V2: `assets/art/ui/novo_jogo_v2/manifesto.json`. Candidato visual. Validador: `python3 tools/validar_novo_jogo_v2.py`.
- Piloto de contato V2.1B: `assets/art/ui/novo_jogo_v21b/manifesto.json`. Candidato. Validador: `python3 tools/validar_v21b_piloto.py`.
- Ícones do popup de notificação: `assets/art/ui/popup/`. Candidato visual.
- Moradias V1: `assets/art/moradias/v1/manifesto.json`. Candidato visual. Validador: `python3 tools/validar_moradias_v1.py`. Prévia e piloto: `referencia/moradias/v1/`.
- Caminhada V3A: `assets/art/personagem/paper/caminhada_v3a/manifesto.json`. Candidata a aceite visual. Validador: `python3 tools/validar_caminhada_v3a.py`. Prévia: `referencia/personagem/v3a/`.
- Moradia V3B.1: `assets/art/moradias/v1/porta_v3b/` e `assets/art/personagem/paper/caminhada_v3b/`. Candidata. Validador: `python3 tools/validar_moradia_v3b.py`. Prévia: `referencia/moradias/v3b/`.
- Mobília V1.2: `assets/art/moradias/v1/objetos_revisao_v12/`. Candidata. Validador: `python3 tools/validar_moradias_v12.py`. Prévia: `referencia/moradias/v12/`. Os PNG V1 em `objetos/` ficam para rollback.
- Áudio: `assets/audio/`. Importação: `python3 tools/importar_audio_freesound.py`. Validadores: `python3 tools/validar_audio.py` e `python3 tools/validar_digitacao.py`. O clique Mellau não entra.
- Celular V3: `assets/art/ui/celular_v3/manifesto.json`. Candidato visual. Validador: `python3 tools/validar_celular_v3.py`. Rollback: `assets/art/celular/`. Poses de contato em `assets/art/personagem/paper/celular_v2/` não estão aprovadas.

`tools/template_paper.py`, `montar_camadas.py` e `acabar_cabecas.py` ajudam a produção. Não geram um substituto da coleção aprovada.
