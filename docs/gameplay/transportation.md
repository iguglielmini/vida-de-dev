# Transporte

`core/transporte.gd` e o app Garagem.

Tempos e custos base de um trecho, em centavos, antes do ajuste regional:

| Modo | Minutos | Custo base | Energia | Compra |
|---|---|---|---|---|
| Ônibus | 120 | 500 | 5 | — |
| Carro por app | 60 | 3000 | 2 | — |
| Carro próprio | 45 | 1500 | 3 | 3500000 |
| Moto | 35 | 700 | 7 | 1200000 |
| Bicicleta | 90 | 0 | 25 | 90000 |
| Volta a pé | 180 | 0 | 35 | — |

O app cancela 25% na primeira tentativa de cada trecho, perde 20 minutos e não cobra. A segunda tentativa daquele trecho é garantida. O resultado é determinístico por save, dia e trecho.

Bicicleta, moto e carro são comprados à vista, com confirmação e extrato. O combustível da ida e da volta é reservado na saída. Bicicleta tira 25 de energia por trecho. A volta a pé tira 35 e existe para quem veio de ônibus ou app e não tem saldo. Os preços variam com a região e são balanceamento do jogo.

Veículos permanecem no save quando o emprego muda. Sem saldo para o retorno, a caminhada resolve o bloqueio. Não há sprite de veículo nem animação de caminhada. O deslocamento é tempo, texto e custo.
