# Recoloração

Cada PNG pode ter um irmão `{nome}_mapa.png`. No mapa, R = 0 e B = 0. O verde decide:

- G 0 copia o pixel pintado.
- G 64, 96, 128 e 144 são degraus de sombra.
- A cor resultante é a cor escolhida multiplicada por G/128.

Se a cor está vazia, ou se `cores_personalizadas` existe e não tem aquela chave, o mapa é ignorado e o PNG original permanece. Save antigo, sem a lista `cores_personalizadas`, ainda recolore a partir do hexadecimal gravado. "Pintada" limpa a chave e volta à arte original.

A máscara da respiração acompanha o corpo e a roupa do quadro inspirar. A máscara do quadro de fala e de piscar acompanha aquela cabeça. O cache inclui a cor, então trocar a pele não reutiliza a montagem anterior.

Não pinte por código em cima do pixel aprovado quando existe máscara. Não gere um corpo geométrico para cobrir uma máscara ausente.
