> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — respiração piloto (frontal em pé)

Descompactar na raiz do projeto. Não sobrescreve a coleção existente. Manifesto: assets/art/personagem/paper/colecao_aprovada/expansao_respiracao.json.

Para cada um dos 72 conjuntos, o estado inspirar fornece corpo e roupa novos e as máscaras correspondentes. Calça e calçado continuam os do conjunto original. O estado base usa todos os sprites já instalados. Na inspiração, acrescentar -1 pixel ao deslocamento de altura das camadas cabeça (incluindo expressão e fala/piscar), cabelo traseiro e frontal, barba, bigode e óculos. Na base acrescentar 0. Não alterar a raiz, os pés, o scale, a colisão nem o save.

Sequência piloto: base 1400 ms, inspirar 1000 ms, base 1400 ms, repetir; variar discretamente a fase de cada figura. Em reduzir movimento, pausa ou quando uma pose corporal incompatível for ativa, usar base. Cachear os PNGs e máscaras. A animação é discreta e não simula expansão real do tórax; é uma microvariação vertical de um pixel produzida por remapeamento dos pixels aprovados.

Validar no Godot: junção pescoço/roupa, cabelo longo/cacheado, barba longa, todas as alturas, cores e interação com piscar/falar. Nenhum asset original foi modificado. Não há quadros de sentar, digitar ou caminhar neste pacote.
