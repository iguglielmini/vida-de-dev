# Pets

Escolhidos na criação e guardados em `s.pet` como tipo, raça, nome e necessidades. Vazio significa sem pet. O id do peixe no save continua `peixe`. A arte usa `peixinho`.

Na casa e na mudança, `Moradores` mostra o pet com `CompositorPet` e decide com `ComportamentoPetV2`. Sem pet não há compositor nem motor. A prévia de Novo Jogo continua estática.

## Necessidades

Os valores são déficits de 0 a 100. Crescem só pelo relógio do jogo, em `Simulation.avancar_tempo` e em `Simulation.dormir`. O quadro da cena não aumenta déficit.

| Necessidade | Espécie | Inicial | Por minuto | Gatilho | Alívio |
|---|---|---|---|---|---|
| Fome | cão e gato | 20 | 0,10 | 62 | 50 |
| Fome | peixe | 20 | 0,055 | 62 | 50 |
| Sede | cão e gato | 18 | 0,13 | 60 | 55 |
| Atenção | cão e gato | 15 | 0,08 | 70 | 45 |
| Cansaço | cão e gato | 10 | 0,10 | 72 | 45 |

O peixe só tem fome. Os números ficam em `ComportamentoPetV2.PARAMETROS` e podem ser ajustados. Save antigo recebe os valores iniciais, sem punição retroativa. Schema atual: 14.

Durante o sono visual na casa, o cansaço não cresce. Sono interrompido não aplica o alívio. A noite do jogador avança os déficits pelo mesmo relógio.

## Comportamento

Prioridade: beber, comer, pedir atenção com latido ou miado, dormir, passear, descansar. Latido e miado têm intervalo de 12 s. O peixe permanece nadando e interrompe para comer ou observar.

Cães e gatos passeiam na faixa já usada pela casa, `area_passeio`. O deslocamento é contínuo. O espelho não muda a posição. Não há NavigationAgent nesta cena. A faixa é o limite caminhável atual. Caixas e móveis ainda pedem revisão visual.

Com reduzir movimento, o pet não passeia e a animação congela num quadro significativo. A pausa congela decisão e animação. Sair da cena cancela rota, consumo e ação transitória.

## Cuidado e recursos

`Consequencias.EFEITOS_PET` aplica humor, estresse e energia ao acordar, por raça. O app Saúde oferece uma ação diária com relato. Cuidar do pet dispara carinho e reduz atenção. No peixe, dispara observar e depois volta a nadar. O efeito de humor do cuidado não foi duplicado.

A quitinete não tem inventário de ração nem de água. `NecessidadesPet.RECURSOS_CASA_DISPONIVEIS` fica falso. Sem estoque, o pet pede atenção em vez de comer ou beber de graça. A API de alimentar e dar água existe e só alivia quando o adaptador autoriza. A captura de validação autoriza esse consumo. Falta a decisão do proprietário: recurso livre da casa, item com custo, ou outra regra. Não há cobrança nova.

Comer e beber usam o pote incorporado, porque a cena não tem pote separado.

## Arte

A arte em uso é o candidato Pets V2. Sprite 128×112, âncora (64, 104). As animações ficam em `assets/art/pets/v2_anim/`: 183 PNGs, inclusive `dormir` nos oito pets terrestres. Os PNG antigos 44×34 ficam em `assets/art/pets/` para rollback. O V2 estático fica em `assets/art/pets/v2/`.

O aceite visual e de gameplay desta coleção ainda não foi registrado.

## Proposta futura

O ADR [0011](../decisions/0011-cuidados-pets-v2.md) está PROPOSTO. Ele descreve um sistema futuro de cuidados, recursos e comportamentos. Não altera o candidato atual.

Continuam proposta, sem implementação nesta data: compra de ração, estoque doméstico, potes, alimentação e hidratação autônomas, passeio com cão, carinho além do cuidado diário, limpeza do aquário, cama, brinquedo, indicadores, integração nova com Saúde e economia, humor gradual, persistência de recursos, balanceamento novo e comportamentos extras por espécie.

A implementação dessas funcionalidades está temporariamente adiada. A prioridade do projeto passou a ser visual. Qualquer volta a esse sistema deve manter `NecessidadesPet` como fonte única, reutilizar `CompositorPet` e não duplicar economia, inventário, relógio ou save.
