# Pets

Escolhidos na criação e guardados em `s.pet` como tipo, raça, nome e necessidades. Vazio significa sem pet. O id do peixe no save continua `peixe`. A arte usa `peixinho`.

Na casa e na mudança, `Moradores` mostra o pet com `CompositorPet` e decide com `ComportamentoPetV2`. Sem pet não há compositor nem motor. A prévia de Novo Jogo V2 anima o pet com `CompositorPet`. Com reduzir movimento, fica o sprite estático. No piloto de contato, o mesmo compositor anima o carinho ou o nado do aquário. Sem pose compatível, cães e gatos continuam no chão do palco e o aquário fica só no cartão.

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

Cães e gatos passeiam na faixa já usada pela casa, `area_passeio`. `Moradores` guarda o pé em ponto flutuante e arredonda só o sprite. O passo é velocidade vezes delta, inclusive em 30, 60, 120 e 144 fps. A passada acompanha o deslocamento. O espelho segue a direção e não muda a âncora. Chegada, cancelamento, pausa e reduzir movimento voltam ao descanso. Não há NavigationAgent nesta cena. A faixa é o limite caminhável atual. A rota continua em `MotorRotaPetV2`.

Com reduzir movimento, o pet não passeia e a animação congela num quadro significativo. A pausa congela decisão e animação. Sair da cena cancela rota, consumo e ação transitória.

## Cuidado e recursos

`Consequencias.EFEITOS_PET` aplica humor, estresse e energia ao acordar, por raça. O app Saúde oferece uma ação diária com relato. Cuidar do pet dispara carinho e reduz atenção. No peixe, dispara observar e depois volta a nadar. O efeito de humor do cuidado não foi duplicado.

A quitinete não tem inventário de ração nem de água. `NecessidadesPet.RECURSOS_CASA_DISPONIVEIS` fica falso. Sem estoque, o pet pede atenção em vez de comer ou beber de graça. A API de alimentar e dar água existe e só alivia quando o adaptador autoriza. A captura de validação autoriza esse consumo. Falta a decisão do proprietário: recurso livre da casa, item com custo, ou outra regra. Não há cobrança nova.

Comer e beber usam o pote incorporado, porque a cena não tem pote separado.

## Arte

A arte em uso é o candidato Pets V2. Sprite 128×112, âncora (64, 104). As animações ficam em `assets/art/pets/v2_anim/`: 183 PNGs, inclusive `dormir` nos oito pets terrestres. Os PNG antigos 44×34 ficam em `assets/art/pets/` para rollback. O V2 estático fica em `assets/art/pets/v2/`.

O aceite visual e de gameplay desta coleção ainda não foi registrado.

## Efeito atual

`Consequencias.EFEITOS_PET` aplica humor, estresse e energia ao acordar. Os textos de raça em `Catalogo.RACAS` já descrevem traço e cuidado. Isso é o comportamento vigente. Não há bônus de stack por pet.

## Proposta futura

O ADR [0011](../decisions/0011-cuidados-pets-v2.md) está PROPOSTO. O título atual é Sistema RPG de Pets: Atributos, Responsabilidades, Necessidades e Interações Contextuais. Não altera o candidato atual.

Os bônus +2 propostos — Networking, Resiliência, Comunicação, Foco, Criatividade, Lógica, Negociação, Organização e Paciência — não existem no catálogo real. As habilidades do jogador são `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5. Qualquer implementação futura mapeia para o catálogo existente ou espera aprovação de atributo novo. Não se cria sistema paralelo.

Necessidades já persistidas: fome, sede, atenção e cansaço, conforme a espécie. Passeio, brincadeira, higiene, escovação e manutenção do aquário continuam proposta. Falta decidir o que persiste e o que deriva de `NecessidadesPet`.

Também continuam proposta: balão de pensamento, painel "atender agora / agora não", cuidados com recurso, poses novas do Paper Doll, prévia animada e nome obrigatório no Novo Jogo.

A implementação dessas funcionalidades está temporariamente adiada. A prioridade do projeto passou a ser visual. Qualquer volta a esse sistema deve manter `NecessidadesPet` como fonte única, reutilizar `CompositorPet` e `FiguraPersonagem`, aplicar bônus de forma idempotente e não duplicar economia, inventário, relógio, save ou atributos.

Os pets fazem parte da V1 ([ADR 0014](../decisions/0014-escopo-e-evolucao-do-jogo.md)). As regras novas continuam no [ADR 0011](../decisions/0011-cuidados-pets-v2.md), PROPOSTO.
