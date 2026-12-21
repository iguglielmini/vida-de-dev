# ADR 0012 — Melhorias e débito técnico do repositório

## Contexto

Em 2026-12-21 uma análise completa do projeto, depois de 28 commits e cerca de 256 mil linhas adicionadas, levantou pontos de estrutura que não bloqueiam o desenvolvimento, mas encarecem o trabalho com o tempo. O proprietário decidiu registrar esses pontos para atuar mais à frente, sem mexer agora.

## Problema

O repositório cresce a cada pacote de arte. Arquivos de cache, referências e versões antigas entram no Git junto com o jogo. Ao mesmo tempo, quase todas as entregas visuais estão como candidato, e a fila de aceites aumenta.

Números da análise:

- 17.811 arquivos versionados. 8.562 deles estão em `.godot/`, o cache do editor.
- Pacote do Git com 175 MB.
- `assets/` com 50 MB, `referencia/` com 145 MB (220 arquivos versionados) e `_arquivo_local/` com 913 MB (17 arquivos versionados, o resto ignorado).
- Caminhada na casa jogável para 3 aparências. As outras 70 geometrias ficam na pose frontal.

## Decisão

Registrar os itens abaixo como melhorias planejadas. Nenhum foi executado. Cada item entra numa tarefa própria, com teste e documentação na mesma entrega, como pede o `AGENTS.md`.

### 1. Tirar `.godot/` do Git (prioridade alta)

O cache do editor é recriado pelo Godot em cada máquina. Versionado, gera conflito a cada abertura do editor e incha o histórico.

- Adicionar `.godot/` ao `.gitignore`.
- Rodar `git rm -r --cached .godot` para tirar do índice sem apagar do disco.
- Conferir que `*.import` e `*.uid` continuam versionados, porque esses o projeto precisa.

### 2. Reduzir o peso do repositório (prioridade média)

- Avaliar Git LFS para PNG, ZIP e demais binários de arte.
- Decidir se `referencia/` fica no repositório ou num armazenamento à parte, com um link no `docs/`.
- Conferir os 17 arquivos versionados de `_arquivo_local/` e manter só o `.gitkeep`.
- Limpar o histórico só se o tamanho do clone virar problema, porque reescrever o histórico exige combinar com todas as máquinas.

### 3. Fila de aceite visual (prioridade alta)

Menu inicial V2, pets V2, animações e comportamentos dos pets, Novo Jogo V2.1, popup de validação, âncoras do palco, moradias V1 e V1.1, caminhada V3A, moradia V3B.1 e mobília V1.2 estão como candidato.

- Fazer uma rodada de revisão com o proprietário e registrar cada aceite ou reprovação no `CHANGELOG.md` e em `roadmap/art-production.md`.
- Combinar um limite de candidatos abertos ao mesmo tempo antes de começar pacote novo.

### 4. Limpeza de versões superadas (prioridade média)

Convivem catálogos e pastas de várias versões para rollback, como caminhada V3A e V3B, moradias V1 a V1.2, Novo Jogo V2 e V2.1, `paper/v1/`, a arte antiga do menu e `quitinete_vazia.png`.

- Depois do aceite de cada versão, mover a anterior para fora do jogo ou apagar, mantendo o rollback pelo histórico do Git.
- Unificar os itens de `roadmap/technical-debt.md` que dependem disso, como `Aparencia.CAMADAS` e `ANCORA_PE`, `Catalogo.personagem_padrao()` e os caminhos antigos de `prova.json`.

### 5. Cobertura de caminhada e poses (prioridade média)

O jogador que monta uma aparência fora dos presets não vê a caminhada nem as poses de atividade.

- Planejar a produção por geometria, começando pelas combinações mais escolhidas no Novo Jogo.
- Enquanto não houver cobertura total, avisar no Novo Jogo, ou limitar as opções, para não prometer animação que não existe.

### 6. Faltas para publicar (prioridade baixa agora, alta antes do lançamento)

- Áudio: há barramentos, não há som.
- `export_presets.cfg` para Android e iOS, com medição de memória da coleção de sprites no aparelho.
- Cena de cliente, freela e startup, já no roadmap.

### 7. Robustez do código (prioridade baixa)

- Enum ou constantes para os nomes de evento, que hoje são strings soltas.
- Chamar `CatalogoPaper` sempre do mesmo jeito, carregando o script, para evitar o erro de reload já visto no editor.
- Renomear `MotorRotaPetV2` para um nome neutro, já que o personagem também usa.

## Alternativas

Resolver tudo agora foi descartado: a prioridade atual é visual, e o item 1 sozinho mexe em milhares de arquivos do índice. Não registrar foi descartado porque os itens 1 e 2 pioram a cada commit.

## Consequências

Os itens ficam visíveis para qualquer pessoa ou agente que abrir o projeto. Quem pegar um deles atualiza este ADR, o `roadmap/technical-debt.md` e o `CHANGELOG.md`, marcando o que foi feito.

## Status

PROPOSTO. Nenhum item deste ADR foi executado como tarefa própria em 2026-12-21. Depois disso, o clique de digitação da abertura e da saída entrou no jogo. Trilha e os demais efeitos continuam pendentes.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0012 |
| Versão de destino | Transversal |
| Status da decisão | PROPOSTA |
| Status de execução | PLANEJADA |
| Aceite visual | Não se aplica |
| Dependências | Nenhuma |
| Critérios de aceite | Cada item em tarefa própria com teste e documentação |
| Pendências | Todos os itens |
| Compatibilidade | Nenhuma mudança no save |
