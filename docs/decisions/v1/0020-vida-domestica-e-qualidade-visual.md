# ADR 0020 — Vida doméstica: moradias, mobília, pets e qualidade visual

| Campo | Valor |
|---|---|
| Identificador | ADR-0020 |
| Versão de destino | V1 |
| Status da decisão | Três moradias, melhorias de mobília, janela por região e horário e pets: CONFIRMADOS como direção. Compras, preços, efeitos e corte mínimo: PROPOSTOS. |
| Status de execução | PARCIAL. Quitinete jogável com mobília V1.2, iluminação por período e janela regional. Apartamento e casa só no laboratório. Sem compra. |
| Aceite visual | PENDENTE para moradias V1 a V1.2 e V3B.1. Caminhada gordo/alto aprovada em 2026-12-21. |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0019 |
| Relacionados | [0005](../0005-paper-doll.md), [0007](../0007-animacao-e-acessibilidade.md), [0009](../0009-posto-tres-quartos.md), [0011](../0011-cuidados-pets-v2.md), [0012](../0012-melhorias-e-debito-tecnico.md), [0018](0018-remoto-e-minigames.md) |

## Contexto

Conferido em 2026-12-21:

- `CatalogoMoradiasV1` define `quitinete`, `apartamento` e `casa`, com níveis visuais de cama, computador, geladeira, cadeira, mesa e sofá. O jogo usa só a quitinete. Os outros níveis e moradias estão no laboratório.
- A iluminação segue manhã, dia, tarde e noite pelo relógio. A janela mostra a paisagem da região quando há arte e vista neutra quando não há.
- Caminhada V3B.1 na casa: presets V3A, masculino médio/médio e gordo/alto com barba longa e óculos. A porta recusa altura alta.
- Pets V2 integrados como candidato. `NecessidadesPet`, `ComportamentoPetV2` e `CompositorPet` são as fontes. O ADR [0011](../0011-cuidados-pets-v2.md) registra o sistema RPG de pets como PROPOSTO.
- Os apps Imóveis e Casa estão desligados.

## Problema

O MVP inclui melhorar a vida. Hoje a melhoria existe só como arte. Falta decidir o menor corte jogável sem duplicar compositor, economia ou regras de pet.

## Decisão

### Confirmado pelo proprietário

- Quitinete inicial, apartamento e casa como evolução.
- Melhorias de móveis e equipamentos.
- Pets fazem parte do MVP.
- Personagem e pet animados, com perspectiva e profundidade corretas e janela por região e horário.
- Celular, popups e HUD nunca ficam atrás do mundo.

### Proposta aguardando aprovação

- Corte mínimo: 3 moradias e poucos upgrades com efeito (por exemplo cama, computador e geladeira), em vez de um catálogo grande.
- Se a compra for aprovada: item com id, slot, preço na moeda atual e efeito validado; transação única; migração de save. Nenhum preço ou efeito é definido aqui.
- Cobertura de caminhada, porta e poses por geometria é pendência de arte. Não resolver escalando sprite nem trocando de preset.

### Pets

O ADR [0011](../0011-cuidados-pets-v2.md) continua sendo a única decisão sobre bônus e ônus por raça, necessidades, balões, interações, alimentação, hidratação, carinho, passeio e limpeza do aquário. Este ADR não repete nem aprova nada disso. Quando o 0015 for aprovado, os bônus propostos no 0011 precisam ser revistos contra os oito atributos novos (o 0011 cita atributos como Networking que não existem).

## Evolução documentada

| Tema | Estado | Próximo passo |
|---|---|---|
| Moradias | Quitinete jogável; apartamento e casa no laboratório | Aceite visual, depois corte de mudança |
| Mobília | Níveis visuais no catálogo; V1.2 só na quitinete | Aceite visual, depois decisão de compra |
| Animações | Caminhada V3A e V3B.1, porta, pets | Cobertura de geometrias e porta para alto |
| Perspectiva e profundidade | Ordenação por âncora na quitinete | Validar em apartamento e casa |
| Janela | Região e período do relógio | Paisagens das regiões que faltam |

## Alternativas consideradas

- **Sprite único por moradia.** Rejeitada: impede upgrades e janela independentes.
- **Implementar as regras do 0011 junto.** Rejeitada: o 0011 está PROPOSTO.
- **Segundo compositor.** Rejeitada.

## Consequências

Mais produção de poses por geometria e verificação de desempenho no aparelho. A compra só entra quando economia e save forem aprovados.

## Dependências

[0011](../0011-cuidados-pets-v2.md), [0012](../0012-melhorias-e-debito-tecnico.md) (fila de aceite e exportação), [0015](0015-progressao-origens-e-atributos.md), [0016](0016-financiamento-e-economia.md) (economia), [0018](0018-remoto-e-minigames.md) (posto remoto).

## Compatibilidade

Saves atuais continuam na quitinete. Compra e moradia nova exigem schema novo pelo ADR 0003 e preservam aparência e pet.

## Critérios de aceite

- Revisão visual das três moradias, nos quatro períodos, com e sem pet, cada espécie, porta, cadeira, cama, mesa, HUD, celular e popups, com reduzir movimento.
- Capturas e GIFs reais do Godot.
- Compra, rollback e âncoras testados só no lote funcional aprovado.

## Pendências

Corte mínimo de upgrades, preços, efeitos, mudança de moradia, poses faltantes, porta para alto, aprovação do ADR 0011.

## Status

Direção CONFIRMADA; regras PROPOSTAS. Execução PARCIAL. Aceite visual PENDENTE.
