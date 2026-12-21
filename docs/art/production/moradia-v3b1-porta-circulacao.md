# Vida de Dev — Moradia V3B1
**Candidato a aceite visual. Não substitui o projeto do jogo.**

Correção prioritária da porta e prova de circulação real do personagem e do Pug, com uma aparência adicional da geometria média masculina de camiseta. O preset foi inferido da captura; se o save tiver outra aparência, o resolvedor deve recusá-lo. Não há coleção modular de 72 geometrias neste lote.

## Conteúdo
- `assets/art/personagem/paper/caminhada_v3b/`: 16 quadros de caminhada, 4 repousos e 3 poses de alcance; manifesto e cobertura.
- `assets/art/moradias/v1/porta_v3b/`: 7 quadros da folha e novo batente; manifesto de encaixe.
- `core/prova_v3b/navegacao_piso_moradia.gd`: prova de planejamento por piso livre.
- `demo/moradia_v3b/`: projeto Godot isolado e dependências de demonstração. Não importar o seu project.godot nem os seus duplicados de assets no jogo.
- `referencia/`: pranchas, GIFs de entrada/circulação e de contato com porta, relatório headless.
- `PROMPT-GROK.md`: instrução para integração no checkout local atualizado.

## Abrir e validar
Na raiz extraída:
```sh
python3 tools/validar_moradia_v3b.py
godot --headless --path demo/moradia_v3b -s verificar.gd
godot --path demo/moradia_v3b
```
No demo: clique no piso, A alterna a rotina, P pausa, R reduz movimento, D mostra colisões/rota, E aproxima da porta e, uma vez no marcador, E novamente demonstra alcance e abertura; F5 reinicia. O demo usa coordenadas de prova, não os dados de save, HUD ou relógio do jogo. O GIF foi renderizado no Godot usando Image, não é captura da casa integrada.

## Estado e limites
171 verificações do pacote e 13.422 verificações da prova isolada passaram. No projeto principal, `python3 tools/validar_moradia_v3b.py` conferiu 168 verificações. A suíte passou a 294 testes, 0 falharam. A casa jogável é candidata; o aceite visual não foi registrado.
Os 2 presets V3A antigos ficam intactos; acrescenta-se 1 aparência exata, na mesma geometria masculina média. Há 70 geometrias sem caminhada artística e zero geometrias com todas as aparências modulares prontas. Sem recoloração dos novos quadros. O piloto não deve substituir a aparência de um save não compatível. 
A quitinete de demonstração foi montada a partir da referência anterior (não inclui a cadeira desenhada, mas reserva sua zona de colisão). O encaixe final depende do compositor local, incluindo o HUD, a cadeira e a iluminação por período. Altura alta ainda exige verificação. A aproximação da mão à maçaneta é candidata; validar visualmente. A pose de repouso do demo é estática; no jogo piscar e respirar aprovados devem continuar no Paper Doll. Nenhum save, economia, inventário ou funcionalidade de RPG foi alterado.
