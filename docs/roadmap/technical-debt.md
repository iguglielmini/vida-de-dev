# Dívida técnica

- `Aparencia.CAMADAS` e `Aparencia.ANCORA_PE` (64, 120) descrevem o boneco antigo. O paper doll usa `prova.json`, pés em (64, 244). Os dois contratos convivem de propósito enquanto o `BonecoDev` existir.
- `Catalogo.personagem_padrao()` ainda é cabelo `baguncado` e moletom, para saves e testes do boneco. O novo jogo grava cabelo `curto` e camiseta. Quem lê o padrão e quem lê a criação não vê o mesmo personagem.
- `Catalogo.CABELOS` lista cortes antigos. A coleção jogável é outra. A normalização faz alias de `careca` para `raspado`.
- `prova.json` ainda nomeia `andar` e `sentar` e caminhos de olhos, sobrancelhas e bocas que não entram na montagem.
- `paper/v1/` e PNG soltos anteriores à coleção continuam no repositório. Não são o renderizador.
- `BonecoDev` e `RetratoDev` continuam necessários. Removê-los agora quebra combinação incompleta.
- Não há enum de eventos. O nome é uma string solta.
- `class_name` não pode citar o autoload `Settings` direto. A figura procura `/root/Settings`.
- No reload do editor, chamar `CatalogoPaper.intervalo_piscar` pelo nome global falhou com "Nonexistent function in base GDScript". O controlador passou a carregar o script. Outros scripts ainda chamam `CatalogoPaper` pelo nome global.
- Importação padrão do Godot liga `fix_alpha_border` e compressão. Cada pacote novo precisa corrigir os `.import`.
- `paper/v1/prova.json` e `catalogo_assets.json` ainda citam os caminhos antigos `cabelos/frente/` e `cabelos/tras/` para longo e cacheado. O contrato vivo é `prova.json`, que aponta para `cabelos_frontais_v2/`. O rollback continua em `colecao_aprovada/cabelos/`.
- O commit `be545a4` guardou a documentação de 2026-12-16. O histórico anterior não descreve os pacotes de personagem. A correção do controlador e os renomes de parâmetro ainda estão sem commit nesta auditoria.
- Não há medição de memória da coleção no celular.
- A arte antiga do menu, em `assets/art/abertura/`, e `CamadaRolante` ficaram no disco para rollback. A tela inicial candidata não as usa.
- A casa candidata reusa `MotorRotaPetV2`, cujo nome continua o do pet. `repouso_frontal.png` do V3A não entra no descanso; o Paper Doll aprovado permanece. Atividades futuras da rotina ainda não têm pose.
- A revisão V1.2 cobre só os cinco IDs iniciais da quitinete. O catálogo ainda lista os níveis V1 de cama, mesa, cadeira e computador para upgrade e para as outras moradias.

Nada disso foi refatorado na auditoria.

## Melhorias registradas em 2026-12-21

O ADR [0012](../decisions/0012-melhorias-e-debito-tecnico.md) reúne os pontos de estrutura para atuar mais à frente: tirar `.godot/` do Git, reduzir o peso do repositório, fechar a fila de aceite visual, limpar versões superadas, cobrir caminhada e poses para todas as geometrias, preparar áudio e exportação, e pequenos ajustes de robustez. Status PROPOSTO. O clique de digitação da abertura e da saída entrou depois; trilha e o restante do áudio continuam pendentes.
