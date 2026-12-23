# Proposta de atualização — ADR 0014: Progressão RPG, origens e atributos

**Release:** V1 (MVP). **Data:** 2026-12-22. **Status:** regras de produto confirmadas, integração/plano de migração pendentes. Este adendo deve ser reconciliado com a revisão atual do ADR 0014 em `docs/decisions/v1`, não substituir sua versão em bloco nem criar um ADR concorrente.

## Regras confirmadas nesta etapa

- Level geral inteiro 1–100. Cada um dos oito atributos também inteiro 1–100. Começar em 1 em todos os atributos, pontos de origem adicionais.
- Cinco Hard Skills: Front-end, Back-end, DevOps, IA, QA. Três atributos pessoais: Carisma, Humor e Energia. Humor/Energia desenvolvidos são diferentes dos medidores atuais do personagem.
- Faculdade inicia com level 5 e 10 pontos livres; obrigação de R$ 1.000/mês durante 60 meses (ADR 0015, não criar boleto duplicado). Bootcamp e Autodidata recebem 4 pontos livres; penalidades de entrevista -3/-4 conforme regra atual. Não mudar bônus anterior da Faculdade sem decisão.
- Fluxo: criação e confirmação de personagem → abertura/entrada na quitinete aprovada (mesmo para Pular) → distribuição obrigatória inicial, com relógio e interações de gameplay bloqueados → Começar carreira somente após distribuir todo orçamento inicial → gameplay.
- Atribuição permanente. **Não há operação de desatribuir, restaurar, recomprar, reembolsar ou respec.** Avisar antes de confirmar. A prévia de um ponto ainda não efetivado pode ser cancelada; após confirmação é débito/atributo persistido e não reversível. Não criar rascunho que possa estornar pontos já atribuídos.
- A partida parcialmente distribuída deve voltar ao mesmo gate e manter os pontos. O orçamento de origem nunca é concedido duas vezes. Uma partida antiga não deve receber novamente orçamento de origem nem dívida e não deve repetir a abertura.
- Durante o jogo, app Evolução (celular página 2, painel à esquerda) exibe level, XP na faixa atual, saldos de pontos e oito habilidades; distribui pontos novos. Não mostrar nível como senioridade profissional.

## Candidatos de implementação coerentes com a proposta anterior e o layout

Reconfirmar na versão atual do ADR 0014 antes de consolidar as decisões ainda propostas:
- Bootcamp level 2 e Autodidata level 1. Level inicial da Faculdade já confirmado. Fórmula de XP = level atual × 100; XP acumulado para chegar ao level L = 50×L×(L−1). Level 5 corresponde a 1.000 XP acumulados e 0/500 na faixa atual. Não receber retroativamente recompensas referentes a níveis iniciais.
- Cada level alcançado durante jogo dá +1 ponto técnico e +1 ponto livre. Técnico gasta somente nas cinco Hard Skills, livre em qualquer atributo. Saldo inteiro não negativo, atributo não aumenta acima de 100, e operação inválida não debita saldo.
- No level 100, última transição dá os dois pontos; não há transição adicional. O modelo demonstrativo limita XP acumulado a 495.000 e deixa de acumular após o cap (política de excedente a confirmar). Pontos não gastos continuam disponíveis. 
- Com somente pontos de origem e level ups, orçamento máximo acumulável ao atingir level 100: Faculdade 200, Bootcamp 200, Autodidata 202. Em oito atributos há 792 incrementos possíveis. Portanto o jogador deve se especializar; não pode maximizar todos via level ups. Não introduzir outros créditos para permitir todas as habilidades máximas sem aprovação.
- A curva a 100 implica 495.000 XP acumulados; o balanceamento dos valores de estudo/trabalho deve ser simulado. Não tratar os antigos exemplos de +10 XP por questão como valor final. XP excedente cruza vários níveis, sem perder saldo intermediário.

## Arquitetura e invariantes

Um motor de progressão no core, fonte única de concessão de XP e pontos, com IDs estáveis de evento, proteção idempotente e validação de atomicidade. Ex.: o mesmo resultado de desafio não pode pagar XP duas vezes ao reabrir/clicar/carregar. A interface chama o domínio para atribuir; nunca grava atributos/XP diretamente. IDs de ponto/XP devem ser estáveis por operação legítima e persistidos junto aos efeitos. Se o jogo não comportar um registro ilimitado, usar política de deduplicação baseada nos eventos existentes, sem remover proteção de eventos ainda possíveis. Não usar o modelo isolado como esquema de save.

No gate inicial, inicialização acontece uma vez no início da nova partida, não em cada _ready. Desabilitar input de gameplay, abrir/fechar celular, avanço de tempo, ir ao trabalho e sono enquanto pendente, sem travar input UI do modal. Pular introdução ou retomar jogo pendente leva ao gate. O botão Começar grava a conclusão atômica e libera o jogo; fechamento abrupto não reembolsa operações já efetivadas. Não duplicar dívida/origem/pet. O estado de confirmação controla se gate deve aparecer, não a hora do relógio.

## Compatibilidade e pontos de decisão antes de produção

- O relato anterior indica schema 14; verificar versão real. A progressão exige persistência nova; propor/confirmar esquema e migração explícita conforme ADR 0003 e testes sem alterar save antigo irreversivelmente. Nunca carregar/save antigo e surgir novo orçamento de origem, dívida ou perda de skill.
- Auditar todos consumidores de stacks legadas, inclusive entrevista V2, desafios, vagas, estudos/teste técnico, Mobile/Dados, Claudete. Não mapear Mobile/Dados para IA/QA nem sobrescrever 0–5 legado com número 1–100. Preservar dados e benefícios existentes. Planejar adaptador de leitura/conversão com testes e simulação de efeito no começo e no fim; aprovar a escala antes de trocar as regras. Nenhuma fórmula de conversão ou bônus novo foi autorizada aqui.
- Entrevista V2 usa 7 deltas -3..+5 e regra atual de nervoso/resultado. Não trocar score, thresholds, aprovação ou origem só para encaixar progressão. Habilidades poderão influenciar contexto/possibilidades e futuras tarefas, sem revelar gabarito. Aprovar efeitos e normalização em lote próprio.
- Rever concessão legada de ponto técnico por entregas antes de ativar XP de trabalho para não duplicar recompensas. O motor pode ser testado em laboratório, sem habilitar fonte de XP artificial no jogo. Definir fontes/recompensas reais com ADRs 0017/0018, sem expor botões de XP debug no runtime.
- Estudos ainda é próximo lote. Deixar app Estudos planejado até existir rota jogável. Não antecipar outras releases.

## Aceite

Testes iniciais para origens, orçamento e base, permanência, cap 100 e múltiplos levels; gates com Pular, abandono, recuperação e reabertura, save antigo/nova migração, click/toque repetido, falta de saldo, pool incorreto, 99→100, 100/100 em UI, presença de ID estável, energia/humor transitórios intactos. Validação real em duas resoluções com todas as origens, Paper Doll personalizado, abas/pool, saída e retorno do app Evolução. Atualizar docs e pendências. Integração só candidata até aceite humano. Sem commit/push.
