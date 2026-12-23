# ADR — V1: Entrevista V2 por diálogos ramificados

- Data: 2026-12-21
- Direção de produto: CONFIRMADA pelo proprietário (conversa, alternativas embaralhadas, impacto de -3 a +5, dificuldade por senioridade, sátira).
- Execução: PLANEJADA (pacote visual e conteúdo piloto; não integrado).
- Aceite visual: conceitos de apresentação/conversa/encerramento aprovados; assets candidatos pendentes em janela real.
- Destino proposto: `docs/decisions/v1/` com próximo número global disponível. Conferir o índice da branch; não reservar/renumerar números sem verificar.
- Relacionados: ADR 0013 (escopo/evolução), ADRs existentes do celular, persistência, processo seletivo, atributos e animação.

## Contexto

O MVP de Vida de Dev contém candidaturas no Linkadão, entrevistas, teste técnico, contratação e progressão de carreira. A interface de entrevista antiga não acompanha o padrão visual aprovado e respostas óbvias diminuem a dificuldade. Uma entrevista precisa parecer bate-papo com recrutador/Tech Lead, não uma prova com gabarito visual. "Entrevista V2" é revisão interna do sistema do MVP V1; não significa release V2 do produto.

## Decisão confirmada

1. Videochamada original, três fases: apresentação → conversa → encerramento. Preservar aparência Paper Doll do jogador e dos NPCs; fundo independente; indicadores, texto, botões e dados dinâmicos.
2. Perguntas contextuais por especialização, senioridade e personalidade. Respostas plausíveis, contextualizadas, sem gabarito indicado. A sátira vem do ambiente, pressões, exigências e reações, não de alternativas artificialmente absurdas.
3. Cada resposta possui delta base inteiro de impressão entre -3 e +5 (inclusive); oculto antes da escolha. Após responder, atualizar impressão e reação narrativa; nenhum atributo revela automaticamente a melhor resposta.
4. O próximo diálogo depende da resposta e contexto: árvore/grafo offline, dados versionáveis, sem LLM/API durante o jogo. Embaralhar alternativas por nó e tentativa, mantendo IDs, texto, delta e destino juntos. Não reembaralhar durante resize/foco/frame; não permitir rerrolar para alterar respostas já dadas.
5. Manter as habilidades previstas (Front, Backend, DevOps, IA, QA, Carisma, Humor, Energia). Usar atributos como possibilidades de diálogo e reações contextualizadas; níveis, penalidades de formação, XP e contratos devem respeitar os ADRs específicos e regras já aprovadas. Não somar o mesmo modificador duas vezes.
6. Resultado atualizado no processo seletivo real; aprovação em entrevista não é contratação automática. Linkadão continua apenas vagas e candidaturas no MVP. Feed social V2 de produto e networking V3 ficam fora.

## Desenho técnico proposto (a validar na branch)

- Modelo de dados estável: id da árvore, especialização, níveis, perfil, nó inicial, nós com fala e opções; cada opção tem id persistente, texto, delta, reação e destino (ou final).
- Seleção de árvore filtrada pelo stack, senioridade e perfil reais. Regras satíricas de exigência acima do cargo precisam ser dados aprovados, não elevação aleatória oculta.
- Motor de conversa separado da cena: controla escolha idempotente, avanço, estado, score acumulado e decisão de encerramento; recebe serviços existentes, sem criar um motor paralelo de contratação.
- Seed ligada à tentativa e ordem salva/memorizada da questão conforme política de save existente. Se save no meio não for suportado, manter o comportamento atual e documentar. Qualquer alteração de schema requer ADR/migração/teste específico.
- Modelo de impressão/nervosismo, limites, impressão inicial, meta, efeito energético, duração e quantidade de nós: reutilizar domínio atual; se forem insuficientes, propor balanceamento antes de modificar. Exemplo de barra 0..100 é representação visual, não regra nova de corte. Se atributos afetarem delta efetivo por resposta, obedecer ao limite aprovado -3..+5 e evitar aplicação duplicada.
- Condições de acesso a alternativas por atributo podem ser campos opcionais data-driven, nunca bloquear o diálogo sem rota acessível. MVP deve ter pelo menos as respostas base independentemente de atributos quando aplicável.
- Perfil de entrevistador não determina discriminação por aparência; expectativas técnicas/comportamentais são dados de personagem/empresa.
- Fala do participante ativo, pausa e reduzir movimento respeitam os contratos existentes. Sem transmissão real de microfone/câmera; esses controles são simulados localmente. Se não houver comportamento de gameplay aprovado para silenciar câmera/mic, não introduzir efeito em pontuação; apresentar estado visual funcional ou remover controle inerte até aprovação.

## Alternativas rejeitadas

- Quiz que evidencia resposta correta por texto, ordem ou cor.
- Geração de perguntas por IA em tempo real (não determinística, custo, rede, dificuldade de QA).
- Renderizar mockup como fundo completo, perdendo edição, personalização e acessibilidade.
- Contratação direta ao alcançar meta de impressão, ignorando regras de outros processos.

## Critérios de aceite

- Exercitar todas as três fases em janela real (844×390 e 1688×780).
- Clicar/toque real em alternativas, incluindo scroll, e conferir id/delta/destino; mesma resposta não sofre dupla pontuação com toque repetido.
- Embaralhamento determinístico/testável não dissocia texto e pontuação.
- Todas as rotas terminam ou têm limite explícito, sem nó órfão ou opção morta.
- Reações são naturais; alternativas competitivas; banco auditado por especialista de stack.
- Fluxo pela vaga real: Linkadão → candidatura/etapa → entrevista → resultado real → Linkadão. Sem contratação fictícia nem regressão do save.
- Nenhum texto cortado, nenhum controle por cima das webcams ou moldura. Aceite visual humano pendente.
- Testes anteriores continuam verdes; novos testes de motor, integração, persistência quando aplicável e UI por input real. Evidências reais, não apenas mockups.

## Consequências e pendências

O catálogo inicial possui 6 árvores de exemplo (cinco hard skills + comportamental), 18 nós e 72 opções. Não cobre ainda todas as combinações de stack e nível. Expandir de modo incremental, com curadoria de dificuldade, inconsistência técnica e distribuição de pontuações. Parâmetros de balanceamento não foram fixados além do intervalo confirmado. A implementação será decidida após levantamento da branch e integração em lotes; o pacote não promove a funcionalidade a concluída.
