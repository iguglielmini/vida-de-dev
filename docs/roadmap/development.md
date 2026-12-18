# Roadmap de software

Estados usados aqui e em [art-production.md](art-production.md): implementado e validado, implementado parcialmente, assets produzidos com integração pendente, aguardando aprovação artística, planejado, reprovado ou substituído, bloqueado.

## Implementado e validado

A suíte de 2026-12-18 passou 198 testes. A de 2026-12-17 tinha 191. Estes sistemas têm regra em `core/`, cena ou app, e teste automático:

- Criação: personagem, pet, origem, região, mudança e casa.
- Celular, Linkadão, mensagens, teste, entrevista, proposta e contratação.
- CLT, PJ, banco, contas manuais e calendário de pagamento.
- Transporte, garagem e expediente, inclusive onboarding, daily, sprint e minigames.
- Habilidades de 0 a 5, energia, humor, estresse, confiança, PIP e demissão.
- Saúde e fins: aposentadoria, burnout, AVC e falência.
- Paper doll, expressões, piscar, fala e respiração. O teste gráfico e os testes de pixel passaram. A aprovação visual de cada piloto é um passo à parte, descrito na produção artística.
- Posto V1 para dois presets, com teste de resolvedor, camadas, quadros, recoloração, ausência, pausa e reduzir movimento. A suíte de 2026-12-18 passou 198 testes.

## Implementado parcialmente

- Confiança altera a jornada e pode demitir. Não altera salário.
- Cliente existe como papel de aparência, sem cena.
- Zlack e o convite da daily são texto, sem boca.
- Demonstrativo PJ: a regra de data tem teste de `core/` passando. A verificação de interface ainda falha em "data PJ usa dia do mês".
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

Nada nesta lista está bloqueado por ferramenta ausente. A pose sentada dos outros 70 conjuntos espera arte, não uma decisão de código. O piloto dos dois presets está no roadmap artístico.
