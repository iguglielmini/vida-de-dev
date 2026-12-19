# Roadmap de software

Estados usados aqui e em [art-production.md](art-production.md): implementado e validado, implementado parcialmente, assets produzidos com integração pendente, aguardando aprovação artística, planejado, reprovado ou substituído, bloqueado.

## Implementado e validado

A suíte de 2026-12-19, depois da integração candidata dos pets V2, passou 221 testes. O baseline anterior desta árvore era 215. Estes sistemas têm regra em `core/`, cena ou app, e teste automático:

- Criação: personagem, pet, origem, região, mudança e casa.
- Celular, Linkadão, mensagens, teste, entrevista, proposta e contratação.
- CLT, PJ, banco, contas manuais e calendário de pagamento.
- Transporte, garagem e expediente, inclusive onboarding, daily, sprint e minigames.
- Habilidades de 0 a 5, energia, humor, estresse, confiança, PIP e demissão.
- Saúde e fins: aposentadoria, burnout, AVC e falência.
- Paper doll, expressões, piscar, fala e respiração. O teste gráfico e os testes de pixel passaram. A aprovação visual de cada piloto é um passo à parte, descrito na produção artística.
- Posto de costas aprovado para as 72 geometrias, com os 10 defaults do V1 e do V2A preservados. Cabelos frontais longo e cacheado revisados e aprovados. Testes de resolvedor, camadas, quadros, recoloração, ausência, pausa e reduzir movimento.
- Menu inicial V2 integrado como candidato: terraço, três loops, save real e as quatro ações antigas. O aceite visual ainda não está registrado.
- Pets V2 integrados como candidato: sprite frontal e ícone das nove raças existentes. IDs e save intactos. O aceite visual ainda não está registrado.

## Implementado parcialmente

- Confiança altera a jornada e pode demitir. Não altera salário.
- Cliente existe como papel de aparência, sem cena.
- Zlack e o convite da daily são texto, sem boca.
- Apps Mochila, Imóveis, Casa e AbreFácil estão desenhados e desligados.
- Barramentos de áudio existem. Não há som.

## Planejado

- Freela com contrato jogável.
- Startup e contratação de funcionários.
- Upgrade de casa, móveis e setup.
- Finais além dos quatro atuais, se o projeto quiser outros.
- Exportação Android e iOS, com medição no aparelho.
- Negociação de proposta.

## Reprovado ou substituído

- Corpo procedural como renderizador principal.
- Paper doll v1 como renderizador atual.
- `BonecoDev` como renderizador das combinações completas.
- Pose frontal de programar.

## Bloqueado

Nada nesta lista está bloqueado por ferramenta ausente. O V2 e os cabelos frontais foram aprovados em 2026-12-19. Caminhada e café continuam sem pacote.
