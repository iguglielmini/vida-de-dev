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
- `validar_paper.py` imprime caminhos obrigatórios ausentes de `prova.json`, inclusive cabelos longos e cacheados no caminho antigo. Esses avisos não entram na lista de erro e o processo sai 0 se os PNG existentes passarem no contrato. A contagem que vale para a coleção é "coleção aprovada".
- O commit `be545a4` guardou a documentação de 2026-12-16. O histórico anterior não descreve os pacotes de personagem. A correção do controlador e os renomes de parâmetro ainda estão sem commit nesta auditoria.
- Não há medição de memória da coleção no celular.

Nada disso foi refatorado na auditoria.
