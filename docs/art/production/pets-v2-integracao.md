# Prompt para integração no Vida de Dev — Pets V2

Atue como desenvolvedor Godot 4.8/GDScript no projeto original. O pacote de artes Pets V2 é candidato à adoção. A tarefa é substituir a aparência simplificada dos pets atualmente mostrados na etapa 2 (Pet) do Novo Jogo e em todas as outras prévias frontais que já utilizem os mesmos pets. Preserve integralmente regras, IDs, nomes e saves existentes.

## 1. Diagnóstico e organização
- Leia AGENTS.md, CLAUDE.md, README e documentação do jogo e arte. Rode baseline da suíte real e registre resultado, inclusive falhas preexistentes.
- Localize o ZIP em `_arquivo_local/pacotes/recebidos/` ou na raiz se for o local real. Extraia para `_arquivo_local/temporarios/pets_v2/`.
- Inspecione onde os pets são registrados, desenhados e usados. Descubra IDs reais de Caramelo, Pug, Golden, Salsicha, Laranja, Frajola, Siamês, Persa, Peixinho e a ausência de pet; não invente IDs nem mude o schema de save.
- Copie `assets/art/pets/v2/`, referências, contrato e ferramentas nos mesmos diretórios do projeto. Mantenha arquivos de pet antigos disponíveis para rollback. Não sobrescreva assets do personagem, menu inicial ou posto de trabalho.

## 2. Resolvedor e aparência
- Use um catálogo/resolvedor único para as associações já existentes. O manifesto oferece chaves ARTÍSTICAS; mapeie as chaves reais a elas de forma explícita. Não espalhe carregamentos de PNG por telas. Use textura já carregada/cache quando apropriado e fallback anterior para asset faltante com diagnóstico.
- Cada pet usa dois PNGs derivados da mesma arte: sprite 128×112 para a prévia de palco/frontais, ícone 80×80 para o cartão seletor. Respeite filtros nearest, transparência, proporção e limites do espaço. Considere mudanças na altura/tamanho da figura humana.
- Na prévia de palco, alinhe a âncora (64,104) ao chão, ao lado do dev; não alinhe pelo topo do canvas. Garanta cauda, orelhas, patas e aquário visíveis. Se necessário ajuste a área visual do pet mantendo personagem, palco, UI e navegação intactos. Os ícones podem ter enquadramento diferente, mas não devem deformar ou recortar a arte.
- Sem pet deve continuar sem textura e sem nome obrigatório, conforme lógica atual. Preservar os textos, categorias, opções, informações, regras de humor/custo, nomes editáveis e persistência já existentes. Não criar novos pets, novas animações, atributos ou minigames. Não substituir lógica de passeio ou aquário.
- Avalie usos do pet na quitinete, confirmações e demais cenas. Troque a arte para V2 onde o mesmo sprite frontal for apropriado; preserve vistas especiais e animações existentes se houver. Não force um sprite estático sobre uma animação em funcionamento.

## 3. Testes e aceite
- `python3 tools/validar_pets_v2.py` — 18 PNGs, nove pares ícone/sprite, dimensões, alpha, âncora, hashes e catálogo.
- `godot --headless --import` e `godot --headless -s tools/verificar_assets_pets_v2.gd`.
- Rode `godot --headless -s tests/rodar_testes.gd` e verificadores relevantes. Acrescente testes de mapeamento de todas as opções, sem pet, alternância de espécie, nome, reabertura do Novo Jogo, save anterior, fallback e textura.
- Capture o Novo Jogo, etapa Pet: abas cachorro, gato e peixe; nove prévias ao lado do personagem e sem pet. Confira o alinhamento ao piso, leitura dos cartões, tamanho e transparência em 844×390 e landscape mobile. Não confunda pranchas de referência com screenshots reais do jogo.
- Não declarar integração/aceite antes dos testes e revisão. Informe os arquivos modificados, resultados reais e limitações/fallback.
- Ao fim, mova o ZIP para `_arquivo_local/pacotes/importados/`, relatórios e capturas para `_arquivo_local/relatorios_validacao/`. Atualize documentação/roadmap. Não deixe arquivos soltos na raiz.

O usuário aprovou o padrão visual do personagem e da abertura V2 anteriormente. Não é aprovação automática desta coleção de pets. Apresente o resultado real para aceite visual.
