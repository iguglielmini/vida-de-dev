# Expediente

Cena `scenes/trabalho/trabalho.tscn`, também aberta pelo app Expediente. `core/trabalho.gd` guarda a jornada.

Escalas explícitas 7h–16h, 8h–17h e 9h–18h são respeitadas. Texto flexível usa 9h–18h. Híbrido: escritório segunda, quarta e sexta; remoto terça e quinta. O despertar pode antecipar até 2 horas a entrada presencial.

Fases incluem pronto, trajeto, aguardando, justificativa, onboarding, daily, quadro, desafio, interrupção, retorno e concluído. Em trânsito ou no escritório não dá para dormir nem aceitar outro emprego. Fechar e continuar retoma local e etapa.

Onboarding pode ser pulado, com efeito na confiança. Daily, justificativa, onboarding e interrupção usam a videochamada (`ui/videochamada_trabalho.gd`). Quadro e desafio usam o desktop. Distribuição inicial pendente impede abrir o expediente.

Não há hora extra. O expediente encerra no horário. Bloco novo precisa de 90 minutos livres. Retorno tardio termina no máximo às 23:00.

Colegas vêm de uma lista com aparência, fala e ajuda diferentes. Quem não tem paper doll completo, como o cabelo `baguncado`, continua no `BonecoDev`.

A pose padrão na sala é a frontal em pé do paper doll, com respiração. Se `PostoV1.preset_de` reconhecer a aparência, e a fase não for trajeto nem conversa, a sala mostra a estação no lugar da figura em pé. Isso inclui os 10 defaults legados e as geometrias V2 com cabelo e acessórios que têm arquivo. O proprietário aprovou o Posto de Trabalho V2 em 2026-12-19. Daily, justificativa, onboarding e interrupção continuam com o rosto frontal. Não há sprite de andar ou de café. A digitação existe só na estação.
