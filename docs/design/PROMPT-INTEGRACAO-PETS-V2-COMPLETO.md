# Prompt de integração — Pets V2 completo + comportamentos

Atue no projeto Vida de Dev Godot 4.8/GDScript. O usuário aprovou criar comportamentos autônomos: andar, latir/miar, comer, beber, receber carinho, dormir; peixe nadar, comer, reagir à observação. Use o lote único vida-de-dev-pets-v2-completo.zip. Arte de sono e parâmetros são candidatos; não declarar aceite visual automático.

## 1. Diagnóstico e staging
- Leia AGENTS.md, CLAUDE.md, README e docs. Inspecione CompositorPet, casa/quitinete, mudança, Novo Jogo/vitrine, reduzir movimento, relógio do jogo, save, necessidades, estatísticas e ações reais. Relatório anterior informou 233 testes sem falhas; confirme baseline da árvore atual.
- Localize ZIP em recebidos ou raiz, informe o local real. Extraia em _arquivo_local/temporarios/pets_v2_completo/. Não sobrescrever projeto, cena, save ou configuração. Demo isolado com project.godot.modelo não é projeto real.
- Verifique hashes V2 integrados: 18 estáticos e 167 animados originais, mais 16 de sono. Não sobrescrever assets alterados localmente sem investigar/reportar. Mescle apenas dormir e novos arquivos se houver diferenças no manifesto/SpriteFrames. Preserve V2/V2A, personagens, posto, cabelos, menu e IDs. Save usa peixe, não peixinho.
- Copie contrato, referências, ferramentas novas. Validadores antigos estão só em referência. Atualize checagens antigas de 68 estados para 76 preservando as 68 originais. Garanta rollback.

## 2. Domínio
Leia docs/design/pets-v2-comportamentos.md e core/pets_v2/comportamento_pet_v2.gd. Motor de referência testado isoladamente, não conhece schema/arquitetura real. Adapte sem segunda fonte de verdade de necessidades, relógio, economia, save ou cuidado. Se jogo já tem fome/sede/carinho/cansaço, use/evolua dados/regras existentes com compatibilidade de saves; não duplique.
- Crescimento dos déficits conectado a um único evento de avanço de minutos de jogo. Delta de segundos de cena apenas para decisão, duração, cooldown e locomoção.
- Prioridade: sede, fome, pedido de atenção por necessidade não atendida, sono, passeio. Parâmetros propostos configuráveis; documente balanceamento escolhido. Não adicionar morte, doença, penalidade, bônus, preço ou compra não autorizados. Não debitar dinheiro fora da lógica existente.
- Comida/água só se jogo autorizar recurso. Adaptador transacional síncrono: verificar token/estoque, confirmação uma vez, débito autoritativo/rollback se falhar. Sem alívio se negar, perder rota, faltar recurso, sair, confirmar token antigo. Se não existe inventário, integrar a ação real autorizada do jogador sem criar estoque paralelo fictício; se regra de disponibilidade/custo não estiver clara, registrar pendência e pedir decisão específica.
- Cuidar → carinho uma vez; se já altera humor, preservar efeito e não duplicá-lo. Observar aquário → observar. Habilitar alimentar/dar água/dormir onde coerente com UI e recursos existentes. Latir/miar autônomos com cooldown, sinal de atenção sem spam.
- Terrestres têm fome, sede, atenção, cansaço. Peixe só fome/nadar/comer/observar; sem vocalização ou estado terrestre. Sem pet não cria lógica/nós.
- Persistir apenas déficits novos necessários sob schema real versionado, defaults para save anterior; não persistir tokens/ação em voo. Preservar nome/espécie/ID/demais campos. Saída cancela transientes; tempo do jogo pode seguir, sem simular consumo autônomo fora da cena.
- Pause congela domínio/visual; reduzir movimento fixa quadro significativo, não bloqueia ação. Nenhum Timer por quadro, I/O por frame ou nó que sobreviva indevidamente à cena.

## 3. Movimento e animações
- Manter **CompositorPet** como único compositor; não copiar laboratório como cena real, não criar segundo AnimatedSprite2D. Cache SpriteFrames; âncora (64,104). Integrar dormir aos oito terrestres; preserve todos os estados anteriores.
- Navegação/colisões existentes ou waypoints validados. Motor propõe destino com token, não calcula mapa. motor_rota_pet_v2.gd helper opcional de pontos validados. Não atravessar paredes, móveis ou sair da área caminhável. Espelhar pelo centro sem salto de 128 px; posição real via motor de movimento, chegada real; não deslocar por animação.
- Quitinete atual sem pote separado: pote_embutido=true, comer/beber com pote incorporado; cena com potes usa variantes sem pote e rota de aproximação. Não duplicar objetos.
- Estado lógico leva ao nome da animação; loops andar/comer/beber/dormir; one-shot latir/miar/carinho/observar/peixe-comer. Ao concluir, volta parado/nadar. Nunca conectar cobrança/consumo a loop. Sono respira em 1.050/1.050 ms; despertar interrompido sem recuperação. Carinho é reação do pet; usar interação existente sem criar mão solta.
- Novo Jogo/vitrine continuam estáticos. Casa e mudança respeitam contexto/disponibilidade. Sem áudio novo.

## 4. Testes e aceite
- python3 tools/validar_pets_v2_completo.py (18 + 183 PNGs, 76 estados, 195 entradas, hashes/âncoras; manifesto anterior é referência).
- godot --headless --import; godot --headless -s tools/verificar_assets_pets_v2.gd; godot --headless -s tools/verificar_assets_pets_v2_completo.gd.
- godot --headless -s tests/verificar_comportamentos_pets_v2.gd; adapte verificações ao domínio final se nomes/decisões mudarem. Teste do laboratório é isolado, não adicionar segunda cena ao jogo. Rode suíte real e regressões anteriores. Novos testes: cada espécie, sem pet, clock único, limite/recuperação, falta de recursos, consumo idempotente, rota/chegada/colisão, cancelamento/timeout, pausa/reduzir movimento, save antigo/reload, sono/despertar, cuidar/observar e compositor.
- Capturas/GIFs do Godot REAL na quitinete: passeio/troca de direção, comer/beber, pedido de atenção, carinho, dormir/respirar, peixe nadando/alimentando/observando; conferir âncora, limites e escala. Prévias não provam jogo real.
- Documentar baseline/resultado, mudanças, balanceamento, pendências, falhas preexistentes, validação e limitações. Não aceitar arte em nome do usuário. Arquivar ZIP em importados e relatórios/capturas em _arquivo_local/relatorios_validacao/, raiz limpa.

Entregue relatório e aguarde aceite visual e de gameplay.
