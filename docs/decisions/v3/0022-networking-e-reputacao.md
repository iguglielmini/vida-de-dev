# ADR 0022 — Networking, indicações e reputação

| Campo | Valor |
|---|---|
| Identificador | ADR-0022 |
| Versão de destino | V3 |
| Status da decisão | Direção futura CONFIRMADA. Regras PROPOSTAS. Não iniciar. |
| Status de execução | PLANEJADA para depois da V2 |
| Aceite visual | Não se aplica |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0021 |
| Relacionados | [0011](../0011-cuidados-pets-v2.md), [0014](../0014-escopo-e-evolucao-do-jogo.md), [0015](../v1/0015-progressao-origens-e-atributos.md), [0017](../v1/0017-recrutamento-entrevista-e-estagio.md), [0021](../v2/0021-linkadao-rede-social.md) |

## Contexto

Hoje a confiança pertence à jornada de trabalho e não é reputação pública. Carisma ([0015](../v1/0015-progressao-origens-e-atributos.md)) é atributo de build, não medidor de rede.

## Problema

Networking mexe em recrutamento, save e balanceamento. Sem registro, aparece como atalho para contratação ou como campo antecipado.

## Decisão

Na V3:

- Conexões profissionais com NPCs fictícios.
- Relacionamento com NPCs e recrutadores.
- Indicações para vagas.
- Reputação profissional.
- Oportunidades exclusivas.

A rede complementa o mérito técnico. Não substitui candidatura nem garante vaga. Curtir um meme da V2 não dá reputação.

Não criar antes da V3: serviços, tabelas, campos de save, interfaces, ranking ou seguidores. O bônus "Networking" de pet citado no ADR 0011 não é liberado por este ADR.

## Proposta aguardando aprovação (só na V3)

Tipos de vínculo, eventos que contam, fórmula, limites, repetição, impacto na seleção e se deriva de dados existentes ou precisa de persistência nova.

## Alternativas consideradas

- **Networking garante vaga.** Rejeitada.
- **Usuários reais online.** Fora do plano.

## Consequências

Mais rejogabilidade. Exige regras anti-exploração e equilíbrio entre habilidade e contatos.

## Dependências

V2 aprovada; [0015](../v1/0015-progressao-origens-e-atributos.md) e [0017](../v1/0017-recrutamento-entrevista-e-estagio.md) estáveis.

## Compatibilidade

Nenhuma estrutura antes da V3.

## Critérios de aceite (futuros)

Idempotência, jogador sem conexões não é prejudicado sem motivo, saves e candidaturas intactos.

## Pendências

Todas as regras. Freela, startup e convites que precisem de sistema novo ganham ADR próprio com versão aprovada.

## Status

PLANEJADO para V3. Não iniciar.
