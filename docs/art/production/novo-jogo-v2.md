# Novo Jogo V2

Estado: layout aprovado pelo proprietário. Integração candidata V2.1. Aceite visual ainda não registrado.

Assets: `assets/art/ui/novo_jogo_v2/`. Piloto de contato: `assets/art/ui/novo_jogo_v21b/`. Referências: `referencia/novo_jogo/v2/` e `referencia/novo_jogo/v21b/`. Contrato do piloto: [novo-jogo-v21b-piloto.md](novo-jogo-v21b-piloto.md). Validadores: `python3 tools/validar_novo_jogo_v2.py` e `python3 tools/validar_v21b_piloto.py`.

O fluxo continua em cinco etapas. O tema V2 vale só nessa cena. `FiguraPersonagem` desenha o dev. `CompositorPet` anima o pet na prévia. Bônus e ônus aparecem como proposta do ADR 0011 e não alteram `s.stacks`.

A vitrine separa cabeçalho, apresentação e rodapé. Na etapa de personagem, o nome do dev fica no cabeçalho. Na etapa de pet, o palco fica só com a apresentação e o nome do animal fica no painel, abaixo da descrição da raça. Sortear e Resetar alteram só a aparência. A aba Rosto amplia o recorte da cabeça. A aba Corpo mostra miniaturas de físico e altura e os tons de pele. A aba Roupa mostra as três peças e as paletas.

As âncoras `centro_palco`, `chao_palco`, `centro_holofote`, `posicao_personagem`, `posicao_pet` e `origem_fumaca_cafe` saem da arte do estúdio e da transformação da vitrine. Sem pet, o personagem ocupa o centro. Com pet terrestre, o par ocupa o centro. Os pés e as patas usam as âncoras do paper doll e do pet, sem redimensionar sprite. A fumaça nasce na abertura da caneca, atrás da figura.

O contato experimental entra só na geometria `m_musculoso_alto_moletom`, Pintada, cabelo curto, barba longa, com Pug, Laranja ou peixe. A cabeça cola com compensação do deslocamento de altura. O aquário usa um único `CompositorPet`, entre o corpo e as palmas. Sem combinação exata, a figura frontal permanece. No fallback, o aquário não aparece no chão do palco.

A validação usa `PopupNotificacao`. O erro aparece no centro, com fundo escurecido. O campo inválido fica destacado depois que o popup fecha. Sem pet não pede nome do animal. O popup e a composição do palco são candidatos e ainda não têm aceite visual.

Limitações desta integração:

- O ZIP `vida-de-dev-novo-jogo-v21-correcao-visual.zip` não estava no repositório. Ícones novos desse pacote não foram importados.
- Uma geometria piloto. Duas poses legadas V2 continuam no disco e não entram no palco.
- 69 geometrias sem pose de contato.
- Golden e as demais raças fora do piloto ficam no fallback e registram incompatibilidade.
- Máscaras de recoloração do piloto continuam pendentes.
- Transições de aproximação e retorno continuam pendentes.
- Ilustrações fora do Brasil são genéricas.
- Não há bônus real, penalidade, balão, estoque nem mudança de schema.
