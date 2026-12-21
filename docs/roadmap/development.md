# Roadmap de software

Estados usados aqui e em [art-production.md](art-production.md): implementado e validado, implementado parcialmente, assets produzidos com integração pendente, aguardando aprovação artística, planejado, reprovado ou substituído, bloqueado.

## Prioridade atual

Em 2026-12-19 a prioridade do projeto passou a ser a evolução visual. A implementação das novas funcionalidades dos pets fica temporariamente adiada. O candidato já integrado permanece. O ADR [0011](../decisions/0011-cuidados-pets-v2.md) registra o sistema RPG de pets como PROPOSTO, sem aprovar regra nova.

A prioridade atual é:

- Refinamento da identidade visual.
- Redesign das interfaces.
- Melhoria dos cenários.
- Evolução da mobília e dos objetos interativos.
- Padronização dos assets em pixel art.
- Consistência entre personagens, pets e ambientes.
- Melhoria das animações e transições.
- Experiência visual em Android e iOS.

## Implementado e validado

A suíte de 2026-12-19, depois da integração candidata do Novo Jogo V2, passou 249 testes. O baseline imediatamente anterior era 243. Estes sistemas têm regra em `core/`, cena ou app, e teste automático:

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
- Animações de pets V2 integradas como candidato na casa, na mudança e na prévia do Novo Jogo V2. O aceite visual ainda não está registrado.
- Comportamentos autônomos dos pets V2 integrados como candidato. Déficits no schema 14. A casa ainda não autoriza comida nem água. O aceite de gameplay ainda não está registrado. Novas funcionalidades de cuidado, recurso, bônus e interação ficam adiadas. Ver ADR 0011, PROPOSTO.

## Implementado parcialmente

- Confiança altera a jornada e pode demitir. Não altera salário.
- Cliente existe como papel de aparência, sem cena.
- Zlack e o convite da daily são texto, sem boca.
- Apps Mochila, Imóveis, Casa e AbreFácil estão desenhados e desligados.
- Barramentos de áudio existem. O clique da digitação toca na abertura e na saída. Não há trilha.

## Planejado

- Linkadão V1 integrado como candidato: catálogo de 60 empresas fictícias (37 jogáveis), busca, filtros, detalhe, histórico, popups e animações. Falta rodar a suíte no Mac, registrar as capturas reais e a revisão visual e de nomes do proprietário. ADR 0013 PROPOSTO. Características de RPG das empresas continuam só propostas.

- Freela com contrato jogável.
- Startup e contratação de funcionários.
- Upgrade jogável de casa, móveis e setup. A estrutura visual candidata já existe. Compra e save ainda não entram.
- Finais além dos quatro atuais, se o projeto quiser outros.
- Exportação Android e iOS, com medição no aparelho. A experiência visual nesses aparelhos entra na prioridade atual.
- Negociação de proposta.
- Sistema RPG de pets, depois da prioridade visual e da revisão do ADR 0011. Continua proposta, não regra aprovada.
- Novo Jogo V2.1 integrado como candidato. Falta a revisão visual do proprietário. O contato experimental vale só para o piloto musculoso alto de moletom com Pug, Laranja e peixe.
- Popup de validação do Novo Jogo integrado como candidato. Falta a revisão visual do proprietário. As regras continuam em `ValidacaoNovoJogo`.
- Moradias V1 integradas como candidato. Quitinete jogável com janela regional. Apartamento e casa no laboratório. Sem compra e sem aceite visual.
- Moradias V1.1: correção candidata do passeio do pet, das caixas no piso e dos potes separados. Sem aceite visual.
- Caminhada V3A: piloto candidato no Character Lab. Dois presets. Casa jogável sem caminhada. Sem aceite visual.

## Fases propostas dos pets

A implementação das novas regras espera aprovação específica.

1. Refinamento visual das interfaces.
2. Produção dos assets e animações.
3. Balões de pensamento interativos.
4. Decisões contextuais.
5. Recursos e cuidados.
6. Bônus de RPG, depois de validar o catálogo real de habilidades.
7. Balanceamento e testes de gameplay.

As fases 1 e 2 cabem na prioridade visual. As fases 3 a 7 não começam sem aprovação.

## Adiado

- Novas funcionalidades dos pets: compra de ração, estoque, potes, alimentação e hidratação autônomas, passeio com cão, carinho além do cuidado atual, limpeza do aquário, cama, brinquedo, indicadores, balões, painel de decisão, bônus de RPG, integração nova com Saúde e economia, humor gradual e persistência de recursos. O candidato atual não é removido.

## Reprovado ou substituído

- Corpo procedural como renderizador principal.
- Paper doll v1 como renderizador atual.
- `BonecoDev` como renderizador das combinações completas.
- Pose frontal de programar.

## Bloqueado

Nada nesta lista está bloqueado por ferramenta ausente. O V2 e os cabelos frontais foram aprovados em 2026-12-19. Caminhada e café continuam sem pacote.
