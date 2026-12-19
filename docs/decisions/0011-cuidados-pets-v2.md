# ADR 0011 — Sistema de cuidados, recursos e comportamentos autônomos dos Pets V2

## Contexto

Os pets V2 estão no jogo como candidato. Há nove variantes: peixe, quatro gatos e quatro cães. O save guarda tipo, raça, nome e necessidades. O id do peixe continua `peixe`. A arte usa `peixinho`.

A integração candidata de 2026-12-19 deixou a suíte em 243 testes, 0 falhas. As animações cobrem, conforme a espécie, caminhada, descanso, alimentação, hidratação, carinho, latido, miado, sono e natação. `CompositorPet` é o único responsável pela apresentação visual. `NecessidadesPet` é a fonte única das necessidades em `s.pet.necessidades`. O schema do save é 14. Saves anteriores sobem degrau a degrau e recebem os déficits iniciais, sem punição retroativa.

O motor `ComportamentoPetV2` já avalia o candidato autônomo na casa e na mudança. Cães e gatos passeiam na faixa atual. O peixe nada no aquário. Cuidar do pet no app Saúde dispara carinho ou observar. A alimentação e a hidratação autônomas dependem de uma definição futura de disponibilidade de recursos. Hoje a casa não autoriza comida nem água. O aceite visual e o aceite de gameplay ainda estão pendentes.

A prioridade do projeto, nesta data, passa a ser a direção artística, o design das interfaces, os cenários e a experiência visual. A implementação das novas funcionalidades dos pets fica adiada.

## Problema

O candidato atual já tem necessidades, animações e um motor de decisão. Ainda não há sistema de cuidados completo: compra, estoque, potes, passeio com o cão, limpeza do aquário, cama, brinquedo, indicadores e efeito gradual no humor. Sem um registro, a próxima entrega pode criar uma segunda fonte de verdade, duplicar economia, inventário, relógio ou save, ou tratar proposta como regra aprovada.

## Decisão

Este ADR fica **PROPOSTO**. Ele não aprova regra nova, preço, penalidade, inventário nem mudança de save.

O estado atual permanece o candidato já integrado. Nenhuma funcionalidade nova de pet entra enquanto a prioridade visual estiver vigente, salvo tarefa explícita do proprietário.

Quando a implementação voltar, o sistema de cuidados deverá seguir estas diretrizes:

- Não criar uma segunda fonte de verdade. Necessidades continuam em `NecessidadesPet` e no save. Comportamento continua no motor. Apresentação continua em `CompositorPet`.
- Não duplicar economia, inventário, relógio ou save. Compra e custo, se existirem, passam pelo banco e pelo schema versionado já usados.
- Reutilizar `CompositorPet`. Não criar segundo compositor.
- Separar regra de negócio, comportamento e apresentação visual. `core/` não desenha. A cena não recalcula déficit.
- Preservar os IDs existentes, inclusive `peixe` no save.
- Garantir compatibilidade com saves anteriores. Campo novo sobe `SCHEMA_VERSION`, com `to_dict`, `from_dict` e passo em `migrar`.
- Respeitar pausa e redução de movimento.
- Evitar penalidade excessiva ao jogador. Falta de recurso não pode virar punição escondida.
- Registrar decisão ainda não definida como pendência. Não tratar proposta como regra aprovada.

## Propostas futuras

Os itens abaixo são propostas. Não estão implementados e não estão aprovados.

- Compra de ração para cães, gatos e peixes.
- Estoque doméstico de ração.
- Abastecimento de potes de comida e água.
- Alimentação e hidratação autônomas, depois da regra de disponibilidade.
- Passeios com cães.
- Interações de carinho além do cuidado diário já existente.
- Limpeza e manutenção do aquário.
- Camas e espaços de descanso.
- Brinquedos e enriquecimento ambiental.
- Indicadores de fome, sede, atenção e cansaço.
- Integração com o aplicativo Saúde do celular.
- Integração com a economia existente.
- Consequências graduais no humor do personagem.
- Persistência dos recursos e das necessidades.
- Balanceamento configurável.
- Comportamentos específicos por espécie.

## Alternativas

Implementar agora o estoque, a compra e os cuidados novos. Fica de fora enquanto a prioridade for visual.

Liberar comida e água de graça na casa, sem decisão do proprietário. Fica de fora: inventaria recurso sem regra.

Criar inventário, relógio ou compositor paralelos. Fica de fora: duplica fonte de verdade.

## Consequências

O candidato atual continua jogável como está, sem aceite visual nem de gameplay. A casa continua sem autorizar consumo autônomo. O app Saúde continua com a ação diária já existente.

Pendências que este ADR não fecha:

- Aceite visual dos pets V2, das animações e do candidato de comportamento.
- Aceite de gameplay do motor autônomo.
- Disponibilidade de comida e água: recurso livre da casa, item com custo, ou outra regra.
- Preço, estoque, pote, passeio, aquário, cama, brinquedo e indicadores.
- Se a falta de cuidado altera humor, e com que intensidade.
- Se o schema 14 basta ou se recurso novo exige schema 15.

A prioridade atual do projeto está no roadmap: identidade visual, interfaces, cenários, mobília, padronização de pixel art, consistência entre personagem, pet e ambiente, animações, transições e experiência em Android e iOS.

## Status

PROPOSTO. Não está em uso como regra nova. O candidato já integrado permanece o comportamento atual até revisão do proprietário.
