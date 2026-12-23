# Entrevista

Estado: Entrevista V2 CANDIDATA A ACEITE VISUAL/FUNCIONAL desde 2026-12-22 ([ADR 0023](../decisions/v1/0023-entrevista-v2-dialogos.md)). O aceite humano ainda não foi dado.

Cena `scenes/entrevista/entrevista.tscn`: videochamada num notebook, 844×390. A versão antiga (chamada sobre `chamada.png`, 5 perguntas) fica em `referencia/entrevista_v2/rollback_v1/`.

## Fluxo

1. **Conectando**: overlay de cerca de 1 segundo. Com reduzir movimento, entra direto.
2. **Apresentação**: quem entrevista (câmera grande) e você (câmera menor), empresa e cargo da candidatura real, barras de impressão e nervoso, meta do nível. Botão "Começar entrevista".
3. **Conversa**: 7 respostas. Cada alternativa é um botão de verdade (clique, toque, Enter ou teclas 1–9), com texto quebrável e altura mínima de 42 px. O impacto fica oculto até a escolha. Depois aparecem a sua resposta, a reação, "Impressão ±d · Nervoso ±n" e as barras animadas. "Continuar" leva à próxima pergunta.
4. **Encerramento**: status vindo do domínio, fala de quem entrevista, tradução satírica e "Voltar ao Linkadão", que reabre o celular na aba Candidaturas.

"Encerrar" pede confirmação. Desligar no meio registra com a impressão atual. Esc fecha a confirmação ou pede para desligar.

Fim da entrevista não é contratação. Aprovado vira etapa `proposta` com a proposta nas Mensagens; o contrato só existe se você aceitar. Reprovado vira `reprovada` com o retorno do RH. A linha "Tradução: …" é humor, escolhida por semente estável, e não muda o estado.

Microfone e câmera são só simulados na tela. Não pedem permissão, não transmitem nada e não mudam a nota.

## Regras

Impressão inicial 50, mais 5 se a origem é faculdade, menos 10 se remarcou. Nervoso inicial 25, ou 50 se a energia está abaixo de 30, mais o efeito do entrevistador. Nervoso a partir de 80 tira 10 no fim. Mínimos: júnior 55, pleno 65, sênior 75.

- Conversa: comportamental (2) + técnica da vaga (2) + segunda árvore (2) + fechamento (1).
- Cada alternativa soma de −3 a +5 na impressão, 1:1.
- Nervoso derivado do delta: ≤ 0 soma 8; 1 a 3 soma 2; 4 ou 5 tira 4.
- Alternativas embaralhadas por nó com semente fixa (id da candidatura + horário). Reabrir a mesma chamada repete a ordem; remarcar muda.
- A escolha usa o id da alternativa, nunca a posição do botão. Toque duplo ou tecla repetida não pontuam duas vezes.
- A chamada gasta 60 minutos do relógio.

Dados em `data/entrevista_v2/dialogos.json` (17 árvores, 188 alternativas). Motor em `core/dialogo_entrevista.gd`. `data/entrevista.json` ficou para rollback.

## Rostos

Quem entrevista e o jogador são `FiguraPersonagem` em busto, com escala inteira e posição pelas âncoras do rosto. Os rostos vêm de `Expressoes`, sem atributo novo. Recrutadores saem de `Catalogo.RECRUTADORES`; Davi e Caio usam cabelo curto para ter arte Paper Doll.

Não existe uma cena separada de atendimento a cliente. O papel `cliente` existe nos ids de aparência, sem diálogo próprio.

O convite, o horário e o prazo do link estão em [recruitment.md](recruitment.md).

Planejado para a V1, não implementado: atributos e ajuste de origem na impressão, conforme [ADR 0017](../decisions/v1/0017-recrutamento-entrevista-e-estagio.md). Quando existirem, entram pelo campo `requer` das alternativas.
