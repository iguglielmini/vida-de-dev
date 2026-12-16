# Fins de jogo

`core/consequencias.gd` preenche `s.fim_de_jogo` e a cena `scenes/fim_de_jogo` mostra o personagem.

| Tipo | Condição confirmada no código |
|---|---|
| `aposentadoria` | Saldo cobre `meta_aposentadoria` (120 aluguéis), sem dívidas e sem contas vencidas, pela ação de aposentar |
| `burnout` | 3 dias em burnout: estresse ≥ 85 e humor ≤ 20, ou humor ≤ 5 |
| `avc` | 3 dias com estresse ≥ 95 |
| `falencia` | Conta ou aluguel fora do prazo de falência |

Avisos de saúde e de falência acontecem antes do fim. A migração v12 não pune o passado: os contadores começam no dia seguinte à migração.

O rosto do fim usa `Expressoes.do_fim`: aposentadoria feliz, burnout cansado, falência e AVC desesperados. A figura respira se o movimento reduzido estiver desligado. Não há fala nessa cena.

Não há outros finais implementados.
