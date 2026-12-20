# Novo Jogo V2

Estado: layout aprovado pelo proprietário. Integração candidata. Aceite visual ainda não registrado.

Assets: `assets/art/ui/novo_jogo_v2/`. Referências: `referencia/novo_jogo/v2/`. Contrato de produção: [novo-jogo-v2-producao.md](novo-jogo-v2-producao.md). Validador: `python3 tools/validar_novo_jogo_v2.py`.

O fluxo continua em cinco etapas. O tema V2 vale só nessa cena. `FiguraPersonagem` desenha o dev. `CompositorPet` anima o pet na prévia. Bônus e ônus aparecem como proposta do ADR 0011 e não alteram `s.stacks`.

Limitações desta integração:

- Poses de contato de 2 geometrias, só Pintada, estão no disco e não entram no palco. O alinhamento cabeça/mão/pet ainda não foi aprovado. A figura frontal permanece e o pet anima sozinho.
- As outras 70 geometrias não têm pose de contato.
- Máscaras de recoloração das poses continuam candidatas e não são aplicadas.
- Ilustrações fora do Brasil são genéricas.
- Não há bônus real, penalidade, balão, estoque nem mudança de schema.
