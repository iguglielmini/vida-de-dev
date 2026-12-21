# Pets V2 completo — comportamento e contrato

Status: **candidato isolado**. O jogo original não está nesta árvore. Inclui coleção estática e animações V2 anteriores, sono para os oito pets terrestres e motor GDScript de comportamento autônomo.

## Comportamentos
| Estado | Cães | Gatos | Peixe | Gatilho |
|---|---|---|---|---|
| parado | sim | sim | arte de seleção | repouso terrestre |
| andar | sim | sim | não | passeio ou rota até destino seguro |
| latir | sim | não | não | necessidade não atendida, one-shot + cooldown |
| miar | não | sim | não | necessidade não atendida, one-shot + cooldown |
| comer | sim | sim | sim | consumo confirmado pelo jogo |
| beber | sim | sim | não | consumo confirmado pelo jogo |
| carinho | sim | sim | não | interação do jogador; reação visual |
| dormir | sim | sim | não | cansaço alto ou solicitação, respiração em loop |
| nadar | não | não | sim | estado base do peixe |
| observar | não | não | sim | interação com aquário |

Variantes sem pote disponíveis quando houver objetos independentes. Peixe não tem sede/carinho físico/sono terrestre. Nenhuma morte, doença, penalidade, bônus em humor, custo, áudio ou novo tipo de pet foi introduzido.

## Necessidades propostas, configuráveis
Déficits 0–100: quanto maior, maior necessidade. Crescem **apenas em minutos do relógio do jogo**, inclusive fora de casa quando avançar o relógio. Não derivar de delta de render.

| Déficit terrestre | Inicial | Aumento por minuto de jogo | Limite de autonomia | Alívio |
|---|---:|---:|---:|---:|
| Fome | 20 | 0,10 | 62 | 50 |
| Sede | 18 | 0,13 | 60 | 55 |
| Atenção | 15 | 0,08 | 70 | 45 |
| Cansaço | 10 | 0,10 | 72 | 45 |

Peixe: só fome, inicial 20, +0,055/min, limite 62, alívio 50. Durante sono não aumenta cansaço. Alívio de sono ocorre uma vez ao completar (7 s de ação visual de referência); sono interrompido não concede alívio. Comida e água reduzem déficit uma vez após confirmação; carinho reduz atenção uma vez na interação aceita. Não muda humor do jogador ou dinheiro. Valores de demonstração precisam de balanceamento.

## Prioridade
1. Sede alta + água disponível → rota até pote ou ação local com pote incorporado; confirmar recurso → beber.
2. Fome alta + comida disponível → rota/consumo → comer (peixe sem rota).
3. Necessidade não atendida (sede, fome, atenção) → latir/miar, no máximo a cada 12 s de cena; peixe emite pedido de atenção sem vocalização.
4. Cansaço alto → local de sono autorizado ou dormir no ponto atual permitido; alivia ao completar.
5. Sem prioridade → explorar em intervalos aleatórios 3–6 s, somente se houver rota segura.
6. Carinho/observação, alimentar, dar água ou descansar podem ser expostos pela lógica real mesmo sem ultrapassar limite. Carinho pode acordar/interromper passeio/vocalização, não interrompe refeição confirmada.
7. Após ação, volta a parado/nadar; intervalo 2 s antes da próxima decisão autônoma. Não cria comida/água grátis. Fora de casa ou pausado, sem ações novas.

## API do módulo
Arquivo core/pets_v2/comportamento_pet_v2.gd (RefCounted, sem AutoLoad). Uma instância junto ao dono do domínio do pet. Se o jogo já dispõe de necessidades, adaptar aos dados/rules existentes e manter uma fonte de verdade.
- configurar(id_real, dados_salvos_opcionais, seed, ajustes): aceita IDs de arte declarados e save peixe; mapear IDs diferentes antes de chamar.
- avancar_tempo_jogo(minutos): disparado pelo relógio autoritativo, não por frame.
- atualizar(delta_s, contexto): timers visuais, prioridades e intents na cena ativa; delta limitado a 0,5 s por chamada para evitar catch-up após travamento.
- pausar(bool), definir_ativo(bool): pausa congela relógios; saída cancela transientes, retorna estado base.
- solicitar_comida(ctx), solicitar_agua(ctx), solicitar_carinho(), solicitar_dormir(ctx), solicitar_observar().
- Sinais estado_mudou(estado), destino_solicitado(destino,token), consumo_solicitado(recurso,token), pedido_cancelado(token), pedido_atencao(necessidade), necessidades_mudaram(valores), acao_finalizada(acao).
- chegou_destino(token,contexto_atual), rota_falhou(token): tokens antigos/repetidos não mudam estado; timeout 8 s, ajustar a distâncias reais.
- confirmar_consumo(token,aceito): adaptador de inventário deve verificar token atual/disponibilidade e confirmar **sincronamente**; débito autoritativo uma vez, com rollback caso confirmação falhe. Se já existe operação atômica de alimentar/cuidar, chamar uma vez e ligar resultado. Negado/timeout/saída não recuperam déficit. Não vincular débito a AnimationFinished nem quadro.
- serializar(): versão 1 + déficits, não persiste estado visual/token/posição da rota. configurar aceita save antigo sem campos e aplica defaults/clamp. Usar namespace/versionamento do save real após inspeção. Não criar novos IDs.
- aplicar_necessidades(valores): adaptar fonte autoritativa existente, restaurar ou testar; não chamar constantemente para reintroduzir déficits aliviados.

Contexto:
```gdscript
{
    "comida_disponivel": estoque_real_tem_comida,
    "agua_disponivel": estoque_real_tem_agua,
    "pode_andar": existem_pontos_seguros,
    "pote_embutido": nao_existe_pote_separado,
    "rota_comida": existe_rota_validada_para_comida,
    "rota_agua": existe_rota_validada_para_agua,
    "rota_sono": existe_rota_validada_para_sono,
    "pode_dormir": existe_local_de_descanso_permitido,
}
```
Comida/água false por default; pote_embutido true por compatibilidade da quitinete, declarar explicitamente noutras cenas. Sem rota válida para objeto separado, não comer à distância. MotorRotaPetV2 é helper opcional de interpolação em pontos já aprovados (não calcula colisão/pathfinding). O projeto real define zonas, obstáculos, velocidade e navegação; mantenha navegação existente, conecte aos tokens e cancele quando estado deixar de ser andar. Laboratório tem faixa horizontal sem obstáculos e estoque fictício, não é a quitinete.

## Visual e acessibilidade
- 18 PNGs estáticos e 167 animados anteriores preservados. Sono novo: 16 PNGs, dois quadros 1.050 ms cada por pet terrestre. Total 201 PNGs, 9 SpriteFrames, 76 estados (inclui estáticos e variantes), 195 entradas.
- Manifesto e SpriteFrames ganhos de dormir; save real peixe mapeia arte peixinho. Nenhuma animação anterior apagada.
- Canvas 128×112, chão (64,104), Nearest. Centro do AnimatedSprite2D no pivô de chão com offset (0,-48), ou manter implementação correta existente; flip_h sem deslocar.
- Ação lógica não depende de cadência visual. Comer/beber/dormir/andar são loops, latir/miar/carinho/observar e peixe-comer são one-shots. Ao fim volta base; não reiniciar a animação por frame. Reduzir movimento fixa quadro 0 sem bloquear gameplay; pause congela apresentação/domínio.
- Carinho é reação sem mão humana desenhada; vocalizações visuais sem novo áudio.
