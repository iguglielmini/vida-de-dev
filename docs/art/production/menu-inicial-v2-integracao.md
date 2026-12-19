# Prompt de integração — Vida de Dev | Menu Inicial V2

**Estado atual:** integrado na cena `scenes/menu/tela_inicial.tscn` como candidato. O aceite visual do proprietário ainda não está registrado. O texto abaixo é o prompt original.

Atue como desenvolvedor Godot 4.8/GDScript do projeto original Vida de Dev. Integre o novo menu inicial como candidato visual, usando o pacote deste pedido e a segunda referência como alvo. Preserve a identidade pixel art e as funcionalidades existentes.

## Etapa 1 — diagnóstico e staging
1. Leia AGENTS.md, CLAUDE.md, README, ADRs e documentação viva relevantes. Inspecione a cena e o script reais do menu inicial, roteador de cenas, save, configurações e acessibilidade. Não suponha nomes de arquivos que não existem.
2. Localize o ZIP em `_arquivo_local/pacotes/recebidos/` ou, se realmente estiver na raiz, reporte. Extraia em `_arquivo_local/temporarios/menu_inicial_v2/`. Não extraia sobre a raiz: inclui project.godot e uma cena de demonstração independentes.
3. Copie `assets/art/menu/inicial_v2/` integralmente; preserve PNGs e manifesto. Copie referências para `referencia/menu_inicial/v2/`, contrato para `docs/art/production/` e validador Python para `tools/`. Adapte um teste headless e/ou verificador à cena real. A referência não deve ser carregada em runtime. Os arquivos do demo são exemplos, não substituições do projeto.
4. Rode baseline dos testes antes de editar. Registre falhas preexistentes separadamente. Preserve estado de Git e arte anterior para rollback.

## Etapa 2 — arte e composição
- Use o canvas base 844×390 e filtro nearest conforme projeto. Não reescale individualmente sprites desnecessariamente; use as coordenadas inteiras do manifesto. Preserve aspect ratio e safe area em mobile landscape, sem distorcer, recortar conteúdo essencial ou tornar opções inacessíveis.
- Fundo único sem texto; logo separado; decoração do painel separada; posição do personagem, gato, livros e café conforme manifesto. O logo e o painel não recebem cliques.
- Adicione um único nó compositor visual à cena inicial existente (use o demo como referência). Use 7 camadas na ordem declarada; cache de texturas no _ready, sem I/O a cada frame. Um relógio local com três fases/cadências independentes; não criar um Timer por quadro, não usar await em loop infinito.
- Dev: 4 quadros com 180/120/150/120 ms. Gato: 8 quadros com 350/220/180/180/300/180/180/220 ms; rabo por cima do corpo com pivô estável. Café: 12 quadros de 140 ms; vapor sobre o bocal. Não mover o cenário, o corpo do gato ou a figura inteira. Não use GIF de referência como asset de runtime.
- A animação não altera o estado do save nem depende de aparência escolhida. A figura decorativa da abertura é distinta da FiguraPersonagem, PostoTrabalho e sistema Paper Doll. Não modificar V1/V2A/V2 aprovados, não duplicar o compositor/relógio de expediente, não mexer em personagem, jogo, daily, entrevista, desktop, economia ou mecânicas.
- Respeite a opção existente de reduzir movimento: exibir quadro 0 fixo e suspender avanço. Respeite pausa e ciclo de vida (ao sair da cena, nenhuma animação/Timer fica ativo).

## Etapa 3 — interface viva
- Menu à direita (painel x422 y104, 308×205), dev/gato/café à esquerda, título central superior (logo x222 y21, 400×50), subtítulo e rodapé. Preservar o visual do PNG de referência e o texto existente. Fontes já aprovadas, em especial VT323 para menu/rótulos.
- Reutilize o controlador do menu existente: Continuar, Novo jogo, Opções, Sair. Não duplicar lógica de navegação, confirmação, carregamento, criação do personagem, limitações por plataforma, localização, salvamento ou áudio. Preserve comportamento real de Sair em cada plataforma.
- Sem save: Continuar deve refletir regra atual do jogo, ficar indisponível quando aplicável; Novo jogo recebe foco inicial se Continuar desabilitado. Com save válido, mostrar resumo real (nome/data/saldo) conforme padrão original. Nunca inserir os valores fictícios da prévia.
- Seleção com faixa âmbar e seta, texto escuro, opções normais em creme; foco visual consistente por teclado, controle, mouse e toque; não depender de hover no mobile. Se idioma/texto aumenta, ajuste conteúdo sem cortar. Proteja toques acidentais; respeite safe area. Versão dinâmica no rodapé.
- Não adicionar overlays, texto de debug, botões ou ícones extras sem autorização. Não usar o mockup achatado como tela final.

## Etapa 4 — validação e aceite
1. `python3 tools/validar_menu_inicial_v2.py` deve validar os 30 PNGs, manifesto, alpha, localidade da animação, estabilidade do dev e raiz do rabo.
2. `godot --headless --import` e suíte real `godot --headless -s tests/rodar_testes.gd` (baseline informado anteriormente: 209 testes, 0 falhas, mas confirme esta árvore).
3. Escreva testes reais de save presente/ausente, foco e navegação, clocks independentes em diferentes cadências, wrap de cada ciclo, reduzir movimento, pause/unpause, saída da cena e carregamento dos recursos. Execute validadores/regressões existentes relevantes inclusive personagens/expediente.
4. Capture a cena real em Godot (não a prévia estática), em 844×390 e uma dimensão landscape móvel representativa. Crie GIF real da abertura e prancha com os três movimentos. Confira mãos no teclado, ausência de jitter, rabo preso ao corpo, fumaça contínua a partir do café, contraste, legibilidade, títulos e alvos de toque.
5. Documente os resultados reais, arquivos criados/modificados, diferenças visuais identificadas, decisões e falhas antigas/novas. Não declare aprovação visual automaticamente: mantenha candidato até revisão do usuário.
6. Se integrado com sucesso, mova o ZIP para `_arquivo_local/pacotes/importados/`; relatórios e capturas para `_arquivo_local/relatorios_validacao/`; mantenha a raiz sem ZIP, relatório ou LEIA-ME soltos. Documente a arte e roadmap sem carimbar aceite visual antes da revisão.

Entregue relatório de integração e capturas com os estados com/sem save, seleção de opções, dimensões móveis e os três loops. Não faça redesign de outras telas nesta tarefa.
