# Vida de Dev — Celular V3 | candidato visual

Pacote de arte e contrato de interface para a branch feat/layout-melhorias. Não é uma cópia do jogo nem substitui o projeto Godot.

## Conteúdo

- 2 carcaças RGBA: smartphone vertical 190×354 e paisagem 720×320.
- 15 ícones RGBA de 44×44; 12 reaproveitados do pacote anterior e 3 novos (Estudos, Evolução e AbreFácil).
- 4 poses candidatas, reaproveitadas do Celular V2, com canvas 128×256 e pé em (64,244).
- Manifesto de assets, hashes, posições, rotas, estados e dimensões seguras.
- Prova Godot isolada, interativa, sem dados reais, e validador Python.
- Referência artística anterior, GIF piloto e fontes das duas artes novas. A imagem de conceito anterior tem rótulos históricos: o manifesto V3 prevalece no mapeamento de rotas.

## Instalação

Extraia em diretório temporário. Importe seletivamente assets/art/ui/celular_v3 e confira os arquivos já existentes do piloto celular_v2 (não sobrescreva sem comparar hashes). A pasta prova_godot é um laboratório independente: não copie seu project.godot para a raiz do jogo.

O prompt de integração acompanha esta entrega em um arquivo separado.

## Direção

Home em smartphone vertical com personagem personalizado visível à esquerda, moradia escurecida, grade 3×3, navegação por páginas. Apps reais abrem no aparelho em paisagem, com área 548×204 preservada. Essa solução é uma proposta para manter a tela vertical na home sem fazer o app existente ficar ilegível.

IDs reais: vagas (Linkadão), empregos (Contratos), trabalho (Expediente), transporte (Garagem), banco, mensagens, agenda e saude. Imóveis, Casa, Mochila e AbreFácil continuam indisponíveis onde já eram. Estudos e Evolução: somente arte para futuras entregas da V1. Sem feed social, networking, gameplay, schema ou nova economia.

## Validação realizada

Na raiz do pacote:
- python3 tools/validar_celular_v3.py (requer Pillow): 170 verificações OK, 21 PNGs.
- godot --headless --path prova_godot -s verificar.gd: sucesso, oito rotas de prova, tamanho do conteúdo e retorno, verificação de bloqueios.

Para revisar com janela: godot --path prova_godot. A prova usa fonte padrão do Godot e fundo neutro; é um laboratório de interação, NÃO captura do jogo e NÃO faz integração real. Use a fonte e a moradia já aprovadas na implementação real.

## Limitações

A pose de contato é uma arte aproximada e cobre apenas o preset masculino médio/médio camiseta curto Pintada sem barba, bigode ou óculos. Não generalizar, nem substituir personalização. Até aceite visual e cobertura modular, manter FiguraPersonagem com idle aprovado nas demais aparências. Não fingir que existem poses completas para os 72 corpos. O conteúdo de cada aplicativo permanece implementado pelo jogo. Compatibilidade da branch, visual e captura em janela ainda precisam ser verificados pelo integrador.
