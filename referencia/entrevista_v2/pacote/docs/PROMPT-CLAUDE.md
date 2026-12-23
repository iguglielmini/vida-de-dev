# Claude — Vida de Dev | Entrevista V2 (revisão interna do MVP V1)

Atue como Tech Lead Godot 4.8/GDScript, arquitetura de gameplay, UI pixel art mobile e QA. Trabalhe no repositório existente, na branch atual (esperada feat/layout-melhorias, confirmar), preservando alterações locais. Leia AGENTS.md, CLAUDE.md, README, ADRs, roadmap, cenas e testes relevantes. Não descarte worktree e não realize commit/push.

## Missão
Integrar a entrevista por videochamada e RPG de diálogos aprovada. Receba `vida-de-dev-entrevista-v2-assets.zip` como pacote candidato, não como projeto para substituir. Entrevista V2 é revisão do sistema do MVP V1; não abrir rede social/Networking de releases posteriores.

## Fase 0 — diagnóstico e baseline
- Registre git status, branch, suíte anterior, cena de entrevista, domínio de ProcessoSeletivo/Contratacao e fluxo real vindo do Linkadão.
- Localize a regra atual de impressão, nervosismo, penalidade de formação, XP, talentos, senioridade e contratos; identifique conflito com o ADR antes de mexer. Não crie novo save paralelo.
- Extraia o ZIP fora do runtime, rode o validador Python; importe apenas assets/art/ui/entrevista_v2 no jogo. Arquive referências em referência/documentação, não como fundo de runtime.
- Adapte o ADR incluso ao próximo número disponível em docs/decisions/v1, confirme índice e relacionamentos. Não criar docs/adr concorrente.

## Fase 1 — interface em janela real
- Manter resolução lógica 844×390, paisagem, Nearest e fontes aprovadas.
- Carcaça notebook original; três fases: apresentação, diálogo e finalização. Respeitar manifest layout.json e recalcular margens reais após Containers, fontes, styleboxes e dimensões de textura.
- Video do entrevistador maior e jogador menor. Usar FiguraPersonagem/Paper Doll existente (personalização integral, NPCs na mesma linguagem artística), enquadrar busto por âncoras sem distorção; fundo e avatar independentes. Cenários sem nome/avatares gravados, nome/empresa/cargo gerados pelos dados. Reusar fala, piscar, expressões, reduzir movimento e pausa conforme contratos já aprovados.
- Durante a conversa, retratos/indicadores à esquerda e pergunta/alternativas à direita. Cards neutralmente iguais, destaque de foco/hover não indica gabarito. Cada opção é um Button de verdade, com texto quebrável e pelo menos 42px lógicos de altura no manifesto; scroll independente se precisar. Cabeçalho/rodapé fixos, sem cortar texto ou cobrir a moldura. Não faça rótulo que apenas parece Button.
- Não inventar chamadas reais, permissões de câmera ou microfone; interações são simulação local. Mic/câmera com estado coerente se já houver UX; sem pontuação nova não aprovada. Encerrar requer confirmação e segue regra real vigente.
- Usar estilo modular 9-patch, barras vinculadas a um único valor real, sem texto de exemplo hardcoded. No final, status conforme domínio; não mostrar "Contratado" por simples fim de entrevista.

## Fase 2 — motor de diálogo e conteúdo
- Catálogo piloto JSON (6 árvores, 18 nós, 72 opções) serve de semente: front, backend, devops, ia, qa e comportamental. Mapear identificadores dos stacks/níveis atuais e ampliar catálogo com revisão técnica. Não afirmar cobertura total das combinações pelo piloto.
- Cada opção: ID estável, texto, delta inteiro -3..+5, reação e próximo nó (null encerra). Namespace por árvore. Manter regras fora de Control e dados fora de cena. Validar esquema, destinos, alcance, ausência de loop e presença de rota acessível.
- Bate-papo real: pergunta complementar depende do caminho escolhido; seleção por vaga, senioridade, especialização e perfil. Recrutadores podem ter hipocrisia/sátira, mas alternativas genuinamente plausíveis. Não apresentar a alternativa correta óbvia, efeito antecipado na barra, cor, indicação de pontos ou feedback de acerto tipo quiz.
- Embaralhar as opções uma vez por nó/tentativa; usar RNG controlável e chave ID, não índice do botão. Nunca reembaralhar em resize/atualização. Garantir escolha aplicada uma vez, atomicamente, mesmo toque duplo, teclado, pausa, save/resume ou mudança de foco.
- Impressão real: delta por resposta entre -3 e +5, sem duplicidade. Preservar limites, penalidades de formação, dinâmica de nervosismo e metas atuais, salvo decisão explícita em ADR. Qualquer novo balanceamento (número de perguntas, atributos/desbloqueios, efeito nervosismo, XP) deve ser proposto antes de alterar regras. Habilidades Front/Backend/DevOps/IA/QA/Carisma/Humor/Energia afetam possibilidades e contexto quando aprovadas; não revelar gabarito. Não criar dependência de IA externa.
- Reação do entrevistador após escolha, emoção e fala coerentes com o conteúdo; depois próximo nó. Atualizar barra de impressão pelo estado real, respeitar reduzir movimento. Avançar com interação clara e impedir repetição do delta. Não modificar economia ou simular contrato.

## Fase 3 — integração de domínio e resultado
- Navegação real: Linkadão -> candidatura/etapa existente -> entrevista -> diálogos -> conclusão -> retorno ao app/fluxo atual. Persistência só por domínio existente. Aprovação na entrevista pode levar a próxima etapa/proposta conforme regras, contratação somente ao aceitar contrato real. Feedback satírico de RH e atualização de candidaturas.
- Preserve save antigo, progressão, salário, formação, banco, pets, animações, moradias e rotas já aptas. Se um requisito exige alteração de schema, pare e proponha migração/teste com ADR antes. Não confundir status satírico com estado do domínio.
- Expandir catálogo só com questões de qualidade: opções equivalentes em plausibilidade, posição embaralhada, níveis adequados, explicação contextual e reações variadas. A sátira pode exigir conteúdo acima da senioridade em casos explicitamente modelados, sem punir arbitrariamente.

## Fase 4 — QA bloqueante
- Baseline e suíte completa `godot --headless -s tests/rodar_testes.gd` e verificadores relevantes (import, Paper Doll, regressões, celular, Linkadão, processo seletivo, save).
- Criar teste do parser/validador, stack/nível, sementes fixas, ordem diferente com dados inseparáveis, deltas extremos -3/+5, clamp conforme domínio, idempotência, percurso por cada ramo, saída antecipada, feedback, foco/scroll, ausência de ciclos, status real, pausa/reduzir movimento e regressão de save.
- Teste funcional com InputEvent real (mouse/toque/teclado), não apenas chamada de método ou sinal emitido manualmente. Exercitar alternativas primeira/última, texto longo, mudança de resolução, voltar/encerrar, abrir próxima entrevista; verificar global rects e mínimos reais dos controles após layout.
- Capturas reais de introdução, conversa antes/depois de responder em dois ramos, término e retorno às candidaturas; também 844×390 e 1688×780. GIF real de entrevista completa; verificar que retratos de personalizações diferentes estão corretos. Não usar mockup como evidência.
- Registrar resultados reais (comandos, contagens, falhas, caminhos de evidência, limitações). Atualize changelog, docs e pendências. Status: CANDIDATA A ACEITE VISUAL/FUNCIONAL, sem marcar aprovada até revisão humana.
