# Progressão

Stacks do jogador: front, back, mobile, devops e dados, de 0 a 5. Três entregas revisadas sobem um ponto na especialidade do emprego, até 5. O poder de cada nível está em [minigames.md](minigames.md). O pet não altera stack. Os bônus de RPG propostos no ADR 0011 não existem neste catálogo.

Confiança começa na jornada e muda com atraso, falta, saída, daily, onboarding e entregas. Ela não muda o salário. PIP e demissão usam os limiares de `Consequencias`.

Energia, humor e estresse são os atributos emocionais. Energia abaixo de 30 escolhe rosto cansado e encurta o teste. Estresse ≥ 80 irrita. Estresse ≥ 85, no rosto, parece desespero. Humor ≥ 85, sem contexto de trabalho mais forte, parece felicidade. O contexto da fase pode escolher concentrado, entediado ou confuso antes do humor.

Origem e região alteram o começo da partida: dívida, saldo e custo. Faculdade soma 5 de impressão na entrevista.

Não há nível de cargo jogável além do que a vaga contratada já diz. Promoção como sistema próprio não existe. Trocar de emprego aceitando outra proposta substitui o vínculo e reinicia onboarding, preservando veículos e saldo.

## Nível, XP e atributos (Evolução V1, candidato)

Regras em [ADR 0015](../decisions/v1/0015-progressao-origens-e-atributos.md). Ficam em `GameState.progressao` (schema 15), separados das stacks acima e dos medidores.

- Nível de 1 a 100. Próximo nível custa nível atual × 100 XP; o 100 fica em 495.000 acumulados. Vários níveis podem subir de uma vez. Nível não é senioridade nem cargo.
- Oito atributos de 1 a 100: Front-end, Back-end, DevOps, IA, QA, Carisma, Humor, Energia. Humor e Energia daqui não mexem nos medidores.
- Cada nível novo dá 1 ponto técnico (só as cinco hard skills) e 1 livre (qualquer atributo). Até o nível 100 o orçamento é 200 a 202 pontos para 792 possíveis: especializar é obrigatório.
- Ponto atribuído é permanente, com confirmação a cada um. Sem "−", restaurar ou respec.
- Distribuição inicial: depois da chegada na quitinete (concluída ou pulada), "Defina suas habilidades" pede os pontos livres da origem (Faculdade 10 no nível 5, Bootcamp 4 no nível 2, Autodidata 4 no nível 1). O relógio e a casa ficam parados até "Começar carreira".
- Durante o jogo, o app Evolução (celular, página 2) mostra nível, XP da faixa e saldos e distribui os pontos novos.
- **Ainda sem efeito:** nenhuma atividade concede XP e os atributos novos não mudam entrevista, teste técnico, desafios nem medidores. As stacks legadas acima continuam valendo como antes. Save antigo entra no nível da origem, com 0 pontos e sem a distribuição inicial.
