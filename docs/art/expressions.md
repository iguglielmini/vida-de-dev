# Expressões

Nove rostos com PNG: neutro, feliz, cansado, irritado, confuso, entediado, sarcástico, desesperado e concentrado. Neutro é a cabeça aprovada original. As outras substituem só a camada `cabeca`. Continua uma cabeça. Barba e óculos permanecem e podem cobrir a boca.

`core/expressoes.gd` escolhe o id visual. Não cria atributo de jogo.

Prioridade de `do_estado`: energia abaixo de 30 vira cansado. Estresse ≥ 85 vira desesperado. Estresse ≥ 80 vira irritado. Sem isso, o contexto manda: programando é concentrado, reunião é entediado, cobrança ou imprevisto é confuso. Humor ≥ 85, fora desses contextos, é feliz. O resto é neutro.

Personalidades sem arte (`motivado`, `falsa_felicidade`, `estressado`, `triste`, `sonolento`, `surpreso`, `constrangido`, `frustrado`) passam por `Expressoes.ALIAS` até um rosto que existe. `Aparencia.EXPRESSOES` e `EXPRESSAO_DO_PAPEL` continuam com os ids antigos, porque testes e saves os usam.

Na daily e na reunião, o jogador fica entediado e o gestor feliz. Na justificativa, o jogador fica confuso e o gestor irritado. Na interrupção e no onboarding, o jogador fica confuso e o gestor sarcástico. Eventos de contratação, aprovação e salário deixam feliz. Demissão, aviso, reprovação e falência deixam desesperado. Acordar cansado deixa cansado.

`ControladorExpressao` guarda a base e uma reação temporária. `tocar_expressao` não é apagado por um `definir_base` posterior. Não troque a expressão a cada quadro. O estado temporário não entra no save.
