# ADR 0014 — Escopo e evolução do produto: V1, V2 e V3

| Campo | Valor |
|---|---|
| Identificador | ADR-0014 |
| Versão de destino | Transversal (V1, V2 e V3) |
| Status da decisão | CONFIRMADA (direção de produto do proprietário). Parâmetros ficam nos ADRs de domínio. |
| Status de execução | Não se aplica. Este ADR organiza o escopo e não implementa nada. |
| Aceite visual | Não se aplica |
| Data | 2026-12-21 |
| Origem | Pacote `vida-de-dev-adr-roadmap-v1-v2-v3.zip`, onde era o ADR 0013. Renumerado porque 0013 já era o Linkadão V1. |
| Relacionados | Todos os ADRs, em especial [0003](0003-persistencia-versionada.md), [0011](0011-cuidados-pets-v2.md), [0012](0012-melhorias-e-debito-tecnico.md) e [0013](0013-linkadao-v1.md) |

## Contexto

Vida de Dev é um simulador satírico de carreira em pixel art para Android e iOS, em paisagem. A branch `feat/layout-melhorias` já tem criação de personagem, pet, origem e região, quitinete jogável, celular, Linkadão, teste técnico, entrevista, contratação CLT e PJ, expediente com onboarding, daily, sprint e minigames, banco com contas manuais, transporte, garagem, saúde e quatro finais. O save está no schema 14.

O proprietário definiu em 2026-12-21 o que entra na primeira versão publicável e o que fica para depois. Até então o roadmap misturava ideias sem versão (freela, startup, rede social, networking) com o que já estava integrado.

## Problema

Sem um corte de versões, cada agente decide sozinho o que é MVP. Isso gera três riscos. O primeiro é crescer o escopo sem aprovação. O segundo é criar estruturas de save para funções futuras que nunca chegam. O terceiro é confundir as versões internas de assets (Pets V2, Novo Jogo V2.1, Caminhada V3B.1) com versões do produto.

## Decisão

1. `docs/decisions/` é a única pasta de decisões. Os novos ADRs ficam em subpastas por versão de destino (`v1/`, `v2/`, `v3/`), com numeração global única. Nenhum ADR antigo é movido ou renumerado. A referência de um ADR é o número, não a pasta.
2. Escopo por versão:
   - **[V1 — MVP](v1/README.md)**: personalização, formação, atributos, XP e níveis, Linkadão de vagas, empresas fictícias, teste técnico, entrevista, contratação, trabalho remoto, minigames profissionais, área de estudos, economia, financiamento estudantil, três moradias, melhorias de mobília e equipamento, pets, energia, humor, estresse e qualidade de vida. Os sistemas presenciais, híbridos e os demais já integrados continuam.
   - **[V2 — rede social satírica](v2/README.md)**: feed fictício no Linkadão, publicações de NPCs, coaches, gurus, pérolas de recrutadores, memes, curtidas, comentários e reações. Sem efeito mecânico na carreira.
   - **[V3 — networking](v3/README.md)**: conexões, relacionamento com NPCs e recrutadores, indicações, reputação profissional e oportunidades exclusivas.
3. Freela, startup, contratar pessoas, múltiplos empregos e regiões novas ficam no backlog, sem versão. O que já existe não é removido.
4. "V1", "V2" e "V3" neste documento são versões do produto. Sufixos de sistema ou asset (Paper Doll V2, Pets V2, Novo Jogo V2.1, Moradias V1.2, Caminhada V3B.1) são revisões internas e podem fazer parte do MVP.
5. Nada de V2 ou V3 entra no código, nos dados ou no save antes da aprovação dessas versões. Isso inclui campos vazios "para o futuro".
6. A prioridade visual de 2026-12-19 continua valendo. Aprovar o escopo não autoriza começar nenhum lote funcional.

## Governança

Cada ADR tem três estados independentes:

| Eixo | Valores |
|---|---|
| Decisão | CONFIRMADA (pedido explícito do proprietário), PROPOSTA (aguarda aprovação), EM USO (decisão antiga vigente no código), SUPERADA (aponta a sucessora) |
| Execução | PLANEJADA, PARCIAL, IMPLEMENTADA. "IMPLEMENTADA" exige código e teste na branch. |
| Aceite | NÃO SE APLICA, PENDENTE (candidato integrado), APROVADO, REPROVADO. Só o proprietário registra. |

Uma decisão confirmada não é uma implementação concluída. Um parâmetro de balanceamento só vale depois de aprovado no ADR do domínio. A ordem é planejar, aprovar e só então implementar, em lotes pequenos.

O modelo de campos e a tabela de equivalência com os sete estados pedidos estão em [README.md](README.md#governança).

## Alternativas consideradas

- **Implementar tudo de uma vez.** Rejeitada: impede balancear e publicar.
- **Criar `docs/adr/` separado.** Rejeitada: duplica a governança e quebra os links atuais.
- **Um ADR por asset ou pacote.** Rejeitada: confunde decisão de arquitetura com produção de arte.
- **Preparar o save para V2 e V3 desde já.** Rejeitada: complexidade sem uso e migração sem dono.

## Consequências

- Todo agente consulta a versão de destino antes de implementar.
- O MVP fica com um ciclo fechado: estudar, procurar vaga, entrevistar, trabalhar, ganhar XP e salário, melhorar a vida.
- Custo imediato: aprovar parâmetros de vários ADRs de V1 antes do primeiro lote funcional.
- Não há data de lançamento aprovada.

## Dependências

Nenhuma. Os ADRs 0015 a 0022 dependem deste.

## Compatibilidade

Não altera código, save nem assets. Os ADRs 0001 a 0013 mantêm conteúdo e status. Receberam só um bloco de governança (versão de destino e estados), sem mudar as decisões.

## Critérios de aceite

- O proprietário revisa os índices de V1, V2 e V3.
- Os links internos funcionam e os IDs são únicos.
- Nenhuma função futura aparece como implementada em README, AGENTS, CLAUDE ou roadmap.

## Pendências

- Aprovação deste mapa pelo proprietário.
- Corte final do MVP: plataformas-alvo, preset de exportação e data.
- Decidir se freela ou startup entram em alguma versão.

## Status

Direção CONFIRMADA. Documento candidato à revisão do proprietário.
