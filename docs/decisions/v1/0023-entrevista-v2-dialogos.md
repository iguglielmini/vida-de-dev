# ADR 0023 — Entrevista V2: videochamada e conversa por diálogos ramificados

| Campo | Valor |
|---|---|
| Identificador | ADR-0023 |
| Versão de destino | V1 (revisão interna do sistema de entrevista do MVP; não é a release V2 do produto) |
| Status da decisão | Direção de produto CONFIRMADA pelo proprietário (conversa, alternativas embaralhadas, impacto de −3 a +5, dificuldade por senioridade, sátira). Balanceamento de integração CONFIRMADO em 2026-12-22 (ver "Decisões de integração"). |
| Status de execução | IMPLEMENTADA como CANDIDATA A ACEITE VISUAL/FUNCIONAL em 2026-12-22. |
| Aceite visual | PENDENTE de revisão humana em janela real |
| Data | 2026-12-21 (pacote), 2026-12-22 (integração) |
| Origem | Pacote `vida-de-dev-entrevista-v2-assets.zip`, arquivo `docs/ADR-entrevista-v2-rpg-dialogos.md` (sem número). Cópia literal em `referencia/entrevista_v2/pacote/docs/`. |
| Relacionados | [0003](../0003-persistencia-versionada.md), [0005](../0005-paper-doll.md), [0013](../0013-linkadao-v1.md), [0014](../0014-escopo-e-evolucao-do-jogo.md), [0015](0015-progressao-origens-e-atributos.md), [0017](0017-recrutamento-entrevista-e-estagio.md), [0018](0018-remoto-e-minigames.md) |

## Contexto

O MVP já tem candidatura no Linkadão, teste técnico, entrevista, proposta e contratação ([0013](../0013-linkadao-v1.md)). A entrevista antiga era uma chamada sobre um fundo pintado, com 5 perguntas comportamentais, deltas de −12 a +14 na impressão e um delta de nervoso por alternativa. A interface não seguia o padrão visual aprovado, e respostas óbvias deixavam a entrevista fácil.

O pacote pediu uma entrevista que pareça um bate-papo com recrutador ou Tech Lead, não uma prova com gabarito.

## Problema

Trocar a entrevista por uma conversa contextual sem criar um motor paralelo de contratação, sem mudar o save e sem reescrever as regras aprovadas do processo seletivo (impressão inicial, bônus de Faculdade, penalidade de remarcar, nervoso, mínimo por nível).

## Decisão confirmada (pacote)

1. Videochamada original em três fases: apresentação → conversa → encerramento. Aparência Paper Doll do jogador e de quem entrevista; fundo independente do personagem; indicadores, texto e botões dinâmicos.
2. Perguntas por especialização, senioridade e perfil de quem entrevista. Alternativas plausíveis, sem gabarito. A sátira vem do ambiente e das reações, não de alternativas absurdas.
3. Cada alternativa tem delta inteiro de impressão entre −3 e +5, oculto antes da escolha. Depois da escolha, a impressão e a reação aparecem; nada revela a melhor resposta antes.
4. O próximo diálogo depende da resposta. Árvores offline e versionadas, sem IA em tempo de jogo. Alternativas embaralhadas por nó e por tentativa, com id, texto, delta e destino sempre juntos. Sem reembaralhar em redimensionamento, foco ou redesenho.
5. Atributos novos, níveis, penalidades de origem, XP e contratos seguem os ADRs próprios. Nada é somado duas vezes.
6. O resultado vai para o processo seletivo real. Aprovação não é contratação. Linkadão continua só com vagas e candidaturas; feed ([0021](../v2/0021-linkadao-rede-social.md)) e networking ([0022](../v3/0022-networking-e-reputacao.md)) ficam fora.

## Decisões de integração (proprietário, 2026-12-22)

O pacote deixou o balanceamento em aberto. O domínio atual usava deltas de −12 a +14 e 5 perguntas; com o intervalo novo, 5 respostas de no máximo +5 não alcançariam o mínimo de Sênior (75) partindo de 50. O proprietário escolheu:

| Tema | Decisão | Onde |
|---|---|---|
| Quantidade e peso | **7 respostas, delta 1:1.** Conversa = comportamental (2) + técnica da vaga (2) + segunda árvore (2) + fechamento (1). O delta soma direto na impressão. Impressão inicial 50, bônus Faculdade +5, remarcar −10 e mínimos 55/65/75 continuam. | `ProcessoSeletivo.PERGUNTAS_ENTREVISTA = 7`, `DialogoEntrevista.RESPOSTAS_TOTAIS` |
| Nervoso | **Derivado do delta.** Delta ≤ 0: +8. Delta 1 a 3: +2. Delta 4 ou 5: −4. Nervoso inicial (25, 50 cansado, mais o do recrutador) e o limite 80 → −10 na nota continuam. | `DialogoEntrevista.nervoso_do_delta` |
| Quem entrevista | **Davi e Caio trocam o cabelo "baguncado" por "curto"** (mesma cor), para aparecerem em Paper Doll como os outros quatro. | `Catalogo.RECRUTADORES` |

Média possível por nível com as 7 respostas, partindo de 50: Júnior precisa de média ~0,7 por resposta, Pleno ~2,1, Sênior ~3,6. Simulação de 20.000 entrevistas com o catálogo atual (escolha aleatória, sem cansaço, Bootcamp): Júnior aprova 89%, Pleno 46%, Sênior 7%. Sempre a segunda melhor alternativa: Júnior e Pleno 100%, Sênior 67%. Esses números são medição, não regra. Qualquer ajuste de dificuldade é proposta nova antes de mudar código.

## Desenho técnico

- **Dados** em `data/entrevista_v2/dialogos.json` (`schema_version` 1). Árvore: `id`, `categoria` (`tecnica`, `comportamental`, `fechamento`), `especializacao`, `senioridades`, `perfil`, `inicio`, `nos`. Nó: `id`, `fala`, `opcoes`. Alternativa: `id`, `texto`, `impressao` (−3..+5), `reacao`, `proximo` (`null` encerra a árvore). Campo opcional `requer` reservado para atributos ([0015](0015-progressao-origens-e-atributos.md)); hoje nenhuma alternativa usa, e o validador exige uma rota livre em todo nó.
- **Motor** em `core/dialogo_entrevista.gd` (`DialogoEntrevista`), fora da cena: carrega e valida o catálogo, escolhe o roteiro, embaralha, aplica a escolha e registra. A sessão é um `Dictionary` em memória.
- **Validação**: schema, ids únicos (árvore, nó, alternativa), destinos existentes, todos os nós alcançáveis, sem ciclos, cada caminho com o número certo de respostas (2, 2 ou 1), início ramificado, pesos diferentes em cada nó, rota livre, e cobertura mínima de cada vaga do MVP (stack × nível).
- **Seleção**: stack da vaga → especialização (`back` → `backend`; `geral` → `front` ou `backend`). Perfil de quem entrevista (`rh`, `tech_lead`, `gestor`) só dá preferência; nunca bloqueia. IA e QA ficam no catálogo, sem vaga no MVP ([0018](0018-remoto-e-minigames.md)).
- **Semente** = hash(id da candidatura + horário marcado). Reabrir a mesma chamada repete roteiro e ordem; remarcar muda o horário e vira outra tentativa. A ordem de cada nó é calculada uma vez e guardada na sessão.
- **Escolha atômica** por id global (`arvore:opcao`), nunca por índice de botão. Id fora do nó atual, toque duplo, tecla repetida ou sessão encerrada não mudam nada.
- **Resultado**: `ProcessoSeletivo.registrar_entrevista` uma vez só. Aprovado → etapa `proposta` e proposta por mensagem (`Contratacao.oferecer`). Reprovado → etapa `reprovada` e retorno satírico do RH. Contratação só ao aceitar a proposta.
- **Desligar antes do fim** pede confirmação e registra com a impressão que já existe. A V1 não tinha saída no meio; isso evita sair sem consequência e repetir a mesma chamada.
- **Save**: nenhum campo novo; `SCHEMA_VERSION` continua 14. A entrevista nunca foi salva no meio; fechar o jogo durante a chamada não registra nada e a chamada reabre com o mesmo roteiro, como antes.
- **Microfone e câmera** são simulados na tela (ícone, estado e imagem da sua câmera). Não pedem permissão, não transmitem nada e não mexem na pontuação.

## Alternativas consideradas

- Manter 5 perguntas com delta escalado (×2 ou ×3): rejeitado pelo proprietário; o número na tela deixaria de bater com o dado.
- Manter 5 perguntas e baixar os mínimos: rejeitado; mexe numa regra aprovada.
- Quiz com cor, pontos ou gabarito: rejeitado no pacote.
- Perguntas geradas por IA em tempo real: rejeitado (custo, rede, QA, determinismo).
- Mockup como fundo de tela inteira: rejeitado; perde personalização e acessibilidade. As referências ficam em `referencia/entrevista_v2/`.
- Contratar ao atingir a meta: rejeitado; ignora proposta e aceite.

## Consequências

- A cena `scenes/entrevista/entrevista.tscn` passa a ser a videochamada V2. A versão anterior fica em `referencia/entrevista_v2/rollback_v1/`. O banco `data/entrevista.json` e `BancoPerguntas.sortear_entrevista` ficam para rollback.
- O catálogo tem 17 árvores (6 do piloto, 11 novas) e 188 alternativas. Cobre toda combinação stack × nível do MVP com pelo menos uma árvore técnica, mas não cobre todos os temas de cada stack. Expansão incremental, com revisão técnica por stack.
- O conteúdo do piloto de IA e QA (incluindo nível estagiário) fica guardado até o [ADR 0018](0018-remoto-e-minigames.md) e o estágio do [ADR 0017](0017-recrutamento-entrevista-e-estagio.md).

## Compatibilidade

Save antigo carrega igual: nenhum campo novo, nenhuma migração. Candidaturas em etapa `entrevista` abrem a chamada V2 normalmente. Os dados da entrevista V1 continuam no repositório.

## Dependências

[0013](../0013-linkadao-v1.md) (fluxo de candidatura), [0017](0017-recrutamento-entrevista-e-estagio.md) (atributos e origem na entrevista: continuam PLANEJADOS; a fórmula do 0017 não foi aplicada), [0015](0015-progressao-origens-e-atributos.md) (atributos para o campo `requer`).

## Critérios de aceite

- As três fases em janela real (844×390 e 1688×780).
- Clique, toque e teclado reais nas alternativas, com rolagem; id, delta e destino conferidos; toque repetido não pontua duas vezes.
- Embaralhamento determinístico e testável que não separa texto e pontuação.
- Todas as rotas terminam; nenhum nó órfão ou alternativa morta.
- Fluxo real: Linkadão → candidatura → entrevista → resultado → Linkadão. Sem contratação fictícia, sem regressão de save.
- Nenhum texto cortado, nenhum controle por cima das câmeras ou da moldura.
- Testes anteriores verdes; testes novos de motor, integração e interface por input real.
- Aceite visual humano.

## Verificação (2026-12-22)

Suíte: 357 testes, 0 falharam. `tests/verificar_entrevista_v2.gd` (entrada real, headless e com janela em 844×390 e 1688×780): 1393 checagens, 0 falhas. Regressões, celular, Celular V4, Linkadão, Novo Jogo V2, desktop e posto V2 sem falha. Capturas e GIF em `_arquivo_local/relatorios_validacao/entrevista_v2/`. Detalhe em [entrevista-v2-integracao.md](../../art/production/entrevista-v2-integracao.md).

## Pendências

- Aceite visual e funcional do proprietário.
- Revisão técnica do conteúdo por especialista de cada stack.
- Atributos e penalidade de origem na entrevista ([0017](0017-recrutamento-entrevista-e-estagio.md)): quando existirem, entram pelo campo `requer` ou por um ajuste único, sem passar o delta de −3..+5.
- Proposta de balanceamento se a taxa de aprovação medida não agradar.
