---
name: game-narrative
description: Use quando uma tarefa do Vida de Dev escreve ou revisa texto que quem joga lê: diálogo de entrevista, vaga do Linkadão, frase de candidatura, mensagem, desafio do expediente, popup, fala de NPC, final de jogo, ou quando aparece nome de empresa, personagem fixo ou piada nova.
---

# Narrativa do Vida de Dev

## Princípio

O jogo é sátira da carreira dev, em português do Brasil, com textos curtos. Texto mora em dados, não em cena. Nada é inventado sem pedido: nem diálogo, nem NPC fixo, nem app, nem final.

## Responsabilidades

- Tom: sátira do processo seletivo e do dia de trabalho, sem humilhar quem joga.
- Formato: frases curtas que cabem no app do celular (largura útil 536) e no palco 844×390.
- Origem dos textos: JSON em `data/`, lidos pelo motor do domínio.
- Revisão de coerência com a regra: o texto não promete o que o domínio não faz.

Não é desta skill: estrutura de árvore de diálogo e quests em geral (`godot-agent-skills:godot-narrative`), números do resultado de uma resposta (`gameplay-design`), quebra de linha e layout (`game-ui-ux`).

## Quando acionar

- Arquivos em `data/entrevista_v2/`, `data/linkadao/`, `data/expediente_v2/`, `data/perguntas.json`, `data/entrevista.json`.
- Qualquer string visível nova em cena ou popup.
- Revisão de tom ou de gramática.

## Regras

- Empresas são inventadas. Nenhuma empresa, produto ou pessoa real.
- Vagas: descrição e requisitos neutros; a linha "Na prática" carrega a sátira.
- NPC vem de lista e de `Aparencia.gerar_npc` (ADR 0008). Não crie entrevistador, chefe ou cliente fixo. Não existe cena de cliente.
- Entrevista V2: diálogos em `data/entrevista_v2/dialogos.json`, motor `DialogoEntrevista`, 7 respostas, delta de −3 a +5. Fim de entrevista não é contratação: o status vem do domínio.
- Linkadão: textos em `data/linkadao/textos_v1.json`, frases em `frases_candidaturas_v4.json`. `StatusCandidaturaV4` só apresenta estado real.
- V2 (feed da rede social) e V3 (networking) não ganham texto agora.
- Perguntas geradas por `tools/gerar_perguntas.py` e `tools/gerar_entrevista.py`: edite a fonte do gerador, não só o JSON gerado.

## Fluxo

1. Confirme que o texto foi pedido e que o domínio sustenta o que ele diz.
2. Ache o JSON existente da área. Mantenha o esquema (chaves, ids). Não crie arquivo paralelo.
3. Escreva curto, pt-BR, sem gíria regional forçada, sem palavrão gratuito, sem referência real.
4. Caso haja motor (`DialogoEntrevista`), rode o teste do motor e o verificador da cena para pegar quebra de esquema e corte de texto.
5. Veja a captura: texto não pode estourar o cartão nem o balão.
6. Atualize o doc de integração da área e, se o conteúdo cobre caso novo, `known-issues.md`.

## Validação

```bash
godot --headless -s tests/rodar_testes.gd
godot --headless -s tests/verificar_entrevista_v2.gd
godot --headless -s tests/verificar_linkadao.gd
python3 tools/validar_linkadao.py
```

JSON precisa parsear (`python3 -m json.tool data/<arquivo>.json`).

## Erros comuns

| Erro | Correção |
|---|---|
| Nome de big tech real | Nome inventado |
| Texto no `.gd` da cena | JSON em `data/` |
| Fala que promete contratação | O domínio decide; o texto não antecipa |
| Parágrafo longo no app | Frase curta ou `ScrollContainer` |
| Personagem recorrente novo | Precisa de pedido e de ADR (NPC por dados) |
