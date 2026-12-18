> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — microanimações faciais

72 variantes de cabeça (2 sexos × 9 expressões × 4 quadros novos), 72 máscaras. Não substitui nenhum asset existente. O manifesto `assets/art/personagem/paper/colecao_aprovada/expansao_animacoes_rosto.json` usa caminhos relativos à coleção aprovada. `base` é a cabeça da expressão corrente, não um arquivo novo.

Reutilizar FiguraPersonagem e seu controlador de expressão. Resolver sexo e expressão atual, escolher quadro e substituir somente a cabeça e sua máscara. Nunca desenhar duas cabeças. Preservar recoloração, alpha, acessórios e offset inteiro de altura. Piscar de forma independente por personagem: meio (55 ms), fechado (95 ms), meio (55 ms), base; intervalo aleatório 2,5–5,5 s. Fala: sequência de A/O/base de 110/90/65/100/75 ms enquanto personagem possui a vez de fala; interromper ao encerrar, não sincronizar à força com fonemas. Piscar tem prioridade durante conflito e fala retoma depois. Se expressão mudar, resolver a cabeça nova com o quadro transitório compatível; não restaurar a expressão anterior por erro de timer. Não alterar save, atributos ou regras. Parar timers ao destruir a figura; não avançar animações em pausa.

A barba pode cobrir boca; acessórios permanecem. Não é lip sync real e não inclui animações corporais. Não há alteração de respiração, caminhada ou digitação neste pacote.

Validação externa: funções validar e validar_mapa originais, alpha igual à respectiva cabeça base, todos os quadros diferentes da base. Não foi executado Godot nem testes do jogo. A qualidade artística é piloto e deve ser conferida no CharacterLab com todas as expressões e tons de pele.
