# Expediente

Cena `scenes/trabalho/trabalho.tscn`, também aberta pelo app Expediente. `core/trabalho.gd` guarda a jornada.

Escalas explícitas 7h–16h, 8h–17h e 9h–18h são respeitadas. Texto flexível usa 9h–18h. Híbrido: escritório segunda, quarta e sexta; remoto terça e quinta. O despertar pode antecipar até 2 horas a entrada presencial.

Fases incluem pronto, trajeto, aguardando, justificativa, onboarding, daily, quadro, desafio, interrupção, retorno e concluído. Em trânsito ou no escritório não dá para dormir nem aceitar outro emprego. Fechar e continuar retoma local e etapa.

Onboarding pode ser pulado, com efeito na confiança. Daily, justificativa, onboarding e interrupção usam a Videochamada V3 (`ui/videochamada_trabalho.gd` sobre `ui/videochamada_v3/`, candidata): palco inteiro, sem os botões globais do expediente, relógio parado durante a reunião (motivos `daily` e `reuniao`). Daily e conversa são obrigatórias: Encerrar fica desligado e o rodapé diz o motivo. Onboarding e call do colega pedem confirmação; confirmar vale a resposta de saída que já existe. O quadro é um Kanban candidato: cabeçalho com o relógio oficial, indicadores da sprint, daily em faixa própria, três colunas e as mesmas ações do expediente. O desafio continua no desktop. Distribuição inicial pendente impede abrir o expediente.

Não há hora extra. O expediente encerra no horário. Bloco novo precisa de 90 minutos livres. Retorno tardio termina no máximo às 23:00.

Colegas e chefes do catálogo de reunião declaram combinação com Paper Doll. Quem não tem paper doll completo, como o cabelo `baguncado` ou `cavanhaque` sem arquivo, continua no `BonecoDev`.

A pose padrão na sala é a frontal em pé do paper doll, com respiração. Se `PostoV1.preset_de` reconhecer a aparência, e a fase não for trajeto nem conversa, a sala mostra a estação no lugar da figura em pé. Isso inclui os 10 defaults legados e as geometrias V2 com cabelo e acessórios que têm arquivo. O proprietário aprovou o Posto de Trabalho V2 em 2026-12-19. Daily, justificativa, onboarding e interrupção continuam com o rosto frontal. Não há sprite de andar ou de café. A digitação existe só na estação.
