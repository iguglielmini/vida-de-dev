> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — expansão de expressões faciais

16 novas cabeças (8 expressões por sexo) e 16 máscaras. A cabeça neutra não é substituída. Os PNGs foram editados na grade original, com o mesmo alpha e encaixe da coleção aprovada.

Manifesto: `assets/art/personagem/paper/colecao_aprovada/expansao_expressoes.json`. Caminhos relativos ao diretório `colecao_aprovada`.

A expressão substitui a camada de cabeça, nunca desenhe as duas juntas. Use a mesma cor de pele e offset vertical (+14/0/-14), sem escala. Preserve cabelo, barba, bigode e óculos. A barba pode cobrir a boca naturalmente; não remova o acessório. A expressão é estado temporário, não altera os dados permanentes do personagem. Volte a neutro ao encerrar o diálogo/evento.

As expressões são poses estáticas; não são animações de fala ou piscar. Integração e aprovação artística no Godot ainda pendentes.

Validação externa: funções validar e validar_mapa do kit V2, alpha idêntico ao rosto neutro, sem duplicatas entre as novas cabeças. Não foi executada a suíte do jogo.
