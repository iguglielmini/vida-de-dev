# Pets

Escolhidos na criação e guardados em `s.pet` como tipo, raça e nome. Vazio significa sem pet.

Na casa, `Moradores` mostra o pet e o faz andar, com versão parada se reduzir movimento estiver ligado ou se o pet for peixe.

`Consequencias.EFEITOS_PET` aplica humor, estresse e energia ao acordar, por raça. O app Saúde oferece uma ação diária com relato. O efeito não se acumula várias vezes no mesmo dia além do que a regra de ações diárias permite.

A arte em uso é o candidato Pets V2. `CatalogoPets` mapeia o id real da raça para a chave artística. O peixe continua `peixe` no save e usa `peixinho` no arquivo. Sprite 128×112 na vitrine, na confirmação, na mudança e na casa. Ícone 80×80 no cartão da etapa Pet. A âncora (64, 104) assenta no chão. Sem pet não há textura.

Os PNG antigos 44×34 ficam em `assets/art/pets/` para rollback. Se o V2 faltar, o resolvedor usa o arquivo antigo e registra o aviso. Não há animação própria de pet além do deslocamento na quitinete. O aceite visual desta coleção ainda não foi registrado.
