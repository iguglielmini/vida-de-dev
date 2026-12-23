# Roadmap de software

Estados usados aqui e em [art-production.md](art-production.md): implementado e validado, implementado parcialmente, assets produzidos com integração pendente, aguardando aprovação artística, planejado, reprovado ou substituído, bloqueado.

## Versões do produto

Escopo definido no [ADR 0014](../decisions/0014-escopo-e-evolucao-do-jogo.md). Mapa e situação por versão em [README-RELEASES.md](../decisions/README-RELEASES.md).

- **V1 — MVP**: o que já existe mais atributos, XP e níveis ([0015](../decisions/v1/0015-progressao-origens-e-atributos.md)), financiamento ([0016](../decisions/v1/0016-financiamento-e-economia.md)), entrevista com atributos e estágio ([0017](../decisions/v1/0017-recrutamento-entrevista-e-estagio.md)), minigames de IA e QA ([0018](../decisions/v1/0018-remoto-e-minigames.md)), área de estudos ([0019](../decisions/v1/0019-estudo-e-banco-de-questoes.md)), moradias e mobília jogáveis ([0020](../decisions/v1/0020-vida-domestica-e-qualidade-visual.md)). Tudo PLANEJADO ou PARCIAL. Ordem dos lotes em [v1/README.md](../decisions/v1/README.md).
- **V2 — rede social**: [0021](../decisions/v2/0021-linkadao-rede-social.md). Não iniciar.
- **V3 — networking**: [0022](../decisions/v3/0022-networking-e-reputacao.md). Não iniciar.
- **Backlog sem versão**: freela, startup, contratar pessoas, múltiplos empregos, regiões novas.

Nenhum lote funcional começa sem aprovação dos parâmetros do ADR correspondente.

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

- Criação: personagem, pet, origem, região e casa. A introdução roda na quitinete (candidata).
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

- Introdução de partida nova integrada como candidato (2026-12-21): Novo Jogo abre direto a quitinete jogável, chegada pela porta com a aparência real, pet, aviso do Linkadão com valores reais, relógio parado até Continuar. `scenes/mudanca` virou rollback. Sem aceite visual. ADR 0020 (V1).
- Celular V4 integrado como candidato a aceite em janela real (2026-12-21): telefone retrato fixo, painel único à esquerda, Linkadão V4 (Vagas, Detalhe, Candidaturas e detalhe da candidatura) com confirmação e status apresentados a partir do estado real. O V3 paisagem foi reprovado e ficou para rollback. Os demais apps só se adaptaram à área segura do painel. Sem aceite visual. ADR 0004 e 0013.

## Implementado parcialmente

- Confiança altera a jornada e pode demitir. Não altera salário.
- Cliente existe como papel de aparência, sem cena.
- Zlack e o convite da daily são texto, sem boca.
- Apps Mochila, Imóveis, Casa e AbreFácil estão desenhados e desligados. Estudos continua planejado.
- Progressão Evolução V1 (ADR 0015) candidata: nível, XP, oito atributos 1–100, distribuição inicial obrigatória depois da chegada e app Evolução. Schema 15. Sem fonte de XP ligada e sem efeito de atributo em gameplay; esses vêm em lote próprio.
- Áudio autorizado integrado: trilha do título, digitação, clique, erro, vibração, bug e ambiente do expediente.

## Planejado

- Linkadão V1 integrado como candidato: catálogo de 60 empresas fictícias (37 jogáveis), busca, filtros, detalhe, histórico, popups e animações. Falta rodar a suíte no Mac, registrar as capturas reais e a revisão visual e de nomes do proprietário. ADR 0013 PROPOSTO. Características de RPG das empresas continuam só propostas.

- Freela com contrato jogável. Backlog sem versão (ADR 0014).
- Startup e contratação de funcionários. Backlog sem versão (ADR 0014).
- Upgrade jogável de casa, móveis e setup. V1, ADR 0020. A estrutura visual candidata já existe. Compra e save ainda não entram.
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
