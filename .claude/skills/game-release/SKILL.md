---
name: game-release
description: Use quando uma tarefa do Vida de Dev fala em build, export, preset, APK, AAB, IPA, versão, changelog, loja, assinatura, publicação, ou em preparar um marco (fechar V1, candidato para revisão) e conferir se o que está no repositório pode ser entregue.
---

# Release do Vida de Dev

## Princípio

Nada é exportado, versionado, commitado, enviado ou publicado sem autorização explícita do proprietário. A skill prepara, confere e relata; quem aperta o botão é o proprietário.

## Responsabilidades

- Checklist de prontidão: escopo, testes, documentação, aceites, licenças, tamanho do repositório.
- Versão em `project.godot` (`config/version`, hoje 0.1.0) e `docs/CHANGELOG.md`, quando pedido.
- Orientação de preset Android/iOS sem criar credencial nem assinar.
- Separar candidato de aceito em tudo que for listado.

Não é desta skill: detalhes de export por plataforma (`godot-agent-skills:godot-export-platforms`), encerrar branch e PR (`superpowers:finishing-a-development-branch`), desempenho (`mobile-optimization`).

## Quando acionar

- "Gera um build", "exporta para Android", "sobe a versão", "prepara a release".
- Push recusado por arquivo grande, ou dúvida sobre o que pode entrar no Git.

## Estado atual

- Não há `export_presets.cfg`. Criar preset é pedido explícito, feito no editor, com keystore e certificados fora do repositório.
- Renderer `gl_compatibility`, paisagem, Godot 4.8. Não mude.
- `addons/beckett` é ferramenta de desenvolvimento com autoload `BeckettRuntime`. Antes de um build de loja, pergunte ao proprietário se ele entra; não remova por conta própria.
- Muitas áreas são candidatas sem aceite (menu V2, pets V2, moradias, Celular V4, Entrevista V2, HUD, Evolução). Release notes não as chamam de aprovadas.
- Áudio: só arquivos autorizados em `assets/audio/`. O clique Mellau (CC BY-NC) não entra.
- `_arquivo_local/` é ignorado pelo Git. Vídeo, ZIP e relatório ficam lá. GitHub recusa arquivo acima de 100 MB.

## Fluxo

1. Confirme o escopo do marco com `docs/decisions/README-RELEASES.md`. Nada de V2/V3.
2. Rode toda a verificação (`game-qa`): import, suíte, regressões, validadores de asset.
3. Confira documentação: `README.md`, `AGENTS.md`, `CLAUDE.md`, `docs/roadmap/`, `docs/CHANGELOG.md` batem com o código (schema real em `core/game_state.gd`).
4. Confira o Git: `git status`, arquivos grandes no histórico ainda não enviado (`git rev-list --objects <remoto>..HEAD | git cat-file --batch-check`), nada de segredo, ZIP ou captura versionados.
5. Monte o relatório: o que está pronto, o que é candidato, o que falta, riscos.
6. Pare e peça autorização para cada ação externa: subir versão, commit, push, tag, export, upload.
7. Com autorização, export headless: `godot --headless --export-release "<preset>" <saida>`; o artefato fica fora do repositório.

## Validação

- Todos os comandos de `CLAUDE.md` › Comandos rodados nesta tarefa, com resultado registrado.
- Nenhuma afirmação de "publicado" sem confirmação do proprietário.
- Changelog distingue integrado, testado e aprovado.

## Erros comuns

| Erro | Correção |
|---|---|
| Criar preset com credencial no repo | Credencial fora do Git; preset só com pedido |
| Commitar ou fazer push para "adiantar" | Pedir autorização |
| Release notes chamando candidato de pronto | "Candidato, aceite pendente" |
| Mudar renderer para o export funcionar | Exige aprovação |
| Remover addon sem perguntar | Perguntar |
