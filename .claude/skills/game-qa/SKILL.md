---
name: game-qa
description: Use quando uma tarefa do Vida de Dev precisa provar que funciona, antes de dizer "pronto", ao adicionar teste, ao investigar falha da suíte ou regressão, ao gerar capturas e GIFs de validação, ou ao escolher qual verificador e validador rodar para a área alterada.
---

# QA do Vida de Dev

## Princípio

Sem comando executado nesta tarefa, sem afirmação de sucesso. Teste automático, captura e aceite humano são três coisas diferentes; o agente entrega as duas primeiras e registra a terceira como PENDENTE.

## Responsabilidades

- Escolher e rodar os comandos certos para a área alterada.
- Escrever teste novo no formato da suíte.
- Registrar resultados reais (contagem, falhas) na documentação.
- Reportar falha com a saída, sem maquiar.

Não é desta skill: técnicas gerais de teste e debug no Godot (`godot-agent-skills:godot-testing-debug`), processo de depuração (`superpowers:systematic-debugging`), disciplina de evidência (`superpowers:verification-before-completion`), TDD (`superpowers:test-driven-development`).

## Quando acionar

- Antes de encerrar qualquer tarefa que mexeu em `core/`, save, personagem, cena, asset ou dado.
- Falha em `rodar_testes.gd` ou `verificar_*.gd`.
- Pedido de captura, GIF ou relatório.

## Tipos de teste

| Tipo | Onde | Conta na suíte | Forma |
|---|---|---|---|
| Regra | `tests/test_*.gd` | Sim | Estende `tests/caso_de_teste.gd`; helpers `igual`, `verdadeiro`; falha não aborta o arquivo |
| Integração de cena | `tests/verificar_*.gd` | Não | Estende `SceneTree`, save isolado, entrada real |
| Captura | `tests/capturar_*.gd`, `verificar_* -- --capturas` | Não | Precisa de janela; saída em `/tmp/` ou `_arquivo_local/relatorios_validacao/` |
| Asset | `tools/validar_*.py`, `tools/verificar_assets_*.gd` | Não | Manifesto, dimensões, hashes |

## Mapa área → comandos

Sempre: `godot --headless --import`, `godot --headless -s tests/rodar_testes.gd`, `godot --headless -s tests/verificar_regressoes.gd`.

| Área | Acrescente |
|---|---|
| Paper doll / PNG de personagem | `python3 tools/validar_paper.py` |
| Celular V4 / Linkadão | `verificar_celular_v4_interacao.gd`, `verificar_linkadao.gd`, `validar_celular_v4.py`, `validar_linkadao.py` |
| Entrevista | `verificar_entrevista_v2.gd` |
| HUD / relógio | `verificar_hud_relogio.gd` |
| Progressão | `verificar_evolucao.gd`, `validar_evolucao_v1.py` (cenas da casa usam `tests/apoio_progressao.gd`) |
| Introdução | `verificar_introducao.gd` |
| Pets | `verificar_pets_v2*.gd`, `verificar_comportamentos_pets_v2.gd`, `validar_pets_v2*.py` |
| Moradias / caminhada | `verificar_moradias_v1*.gd`, `verificar_moradia_v3b.gd`, `verificar_caminhada_v3a.gd`, validadores homônimos |
| Áudio | `verificar_som_digitacao.gd`, `validar_audio.py`, `validar_digitacao.py` |

A lista completa está em `CLAUDE.md` › Comandos e `docs/technical/testing.md`. Se um script não existir mais, diga isso; não invente.

## Fluxo

1. Rode a suíte antes de mudar e anote o baseline.
2. Teste novo falha primeiro, depois passa.
3. Rode a suíte e os verificadores da área. Leia a saída inteira; avisos de parser contam.
4. Precisa de evidência visual: capture em 1× e 2×, com reduzir movimento ligado e desligado quando houver animação.
5. Registre em `docs/technical/testing.md`: data, contagem nova, baseline anterior, verificadores com 0 falhas. Não reuse contagens antigas.
6. Aceite visual e de gameplay: escreva PENDENTE.

## Erros comuns

| Erro | Correção |
|---|---|
| "Deve passar" sem rodar | Rodar e colar o resultado |
| Repetir a contagem do doc | Contagem desta execução |
| Teste de UI chamando método direto | Evento de entrada real |
| Captura headless | Headless não gera imagem; use janela |
| Captura na raiz do projeto | `/tmp/` ou `_arquivo_local/relatorios_validacao/` |
| Vídeo grande do Movie Maker versionado | Fica em `_arquivo_local/` (ignorado), nunca no commit |
| `Figura` de teste sem `free()` | Liberar no fim do teste |
