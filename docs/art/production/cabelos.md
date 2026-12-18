> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — expansão piloto de cabelos

Descompacte na raiz do projeto. Nenhum sprite anterior é substituído. O manifesto adicional é `assets/art/personagem/paper/colecao_aprovada/expansao_cabelos.json` e seus caminhos são relativos à coleção aprovada.

Inclui oito PNGs de cabelo e oito mapas, em 128×256 RGBA. Cada sexo tem cabelo longo e cacheado com frente e trás. Careca e curto continuam como antes. Renderize a camada traseira antes do corpo e a frontal após barba/bigode e antes dos óculos. Aplique a mesma translação vertical inteira de cabeça e acessórios às duas camadas: baixo +14, médio 0, alto −14. Não escale. Preserve a cor pintada se não houver override; quando houver, aplique os mapas irmãos conforme a fórmula existente, mantendo G 0 fixo. A cor escolhida deve ser a mesma nas duas partes.

As peças são variações piloto desenhadas na grade nativa, aproveitando a coroa curta aprovada nos cabelos longos e criando novas mechas/cachos. Não são novos rostos nem alterações nos conjuntos corporais. A prévia externa usa corpos médios com camiseta. É necessário validar os outros físicos, alturas, roupas, óculos, barbas e recoloração no Godot. Não declare a qualidade artística aprovada antes de avaliar as composições. A camada traseira pode ficar parcialmente oculta atrás de corpos largos, o que é esperado, mas verifique o resultado visual.

Validação: as funções validar e validar_mapa do validador V2 original aceitaram os oito sprites e seus mapas sem erros. Não foram executados testes no Godot nesta etapa.
