# Dívida técnica

- `Aparencia.CAMADAS` e `Aparencia.ANCORA_PE` (64, 120) descrevem o boneco antigo. O paper doll usa `prova.json`, pés em (64, 244). Os dois contratos convivem de propósito enquanto o `BonecoDev` existir.
- `Catalogo.personagem_padrao()` ainda é cabelo `baguncado` e moletom, para saves e testes do boneco. O novo jogo grava cabelo `curto` e camiseta. Quem lê o padrão e quem lê a criação não vê o mesmo personagem.
- `Catalogo.CABELOS` lista cortes antigos. A coleção jogável é outra. A normalização faz alias de `careca` para `raspado`.
- `prova.json` ainda nomeia `andar` e `sentar` e caminhos de olhos, sobrancelhas e bocas que não entram na montagem.
- `paper/v1/` e PNG soltos anteriores à coleção continuam no repositório. Não são o renderizador.
- `BonecoDev` e `RetratoDev` continuam necessários. Removê-los agora quebra combinação incompleta.
- Não há enum de eventos. O nome é uma string solta.
- `class_name` não pode citar o autoload `Settings` direto. A figura procura `/root/Settings`.
- Importação padrão do Godot liga `fix_alpha_border` e compressão. Cada pacote novo precisa corrigir os `.import`.
- O histórico de commits não descreve os pacotes de personagem. O estado jogável está na árvore de trabalho, não só nos commits antigos.
- Não há medição de memória da coleção no celular.

Nada disso foi refatorado na auditoria.
