# ADR 0001 — Godot 4.8 e GDScript

## Contexto

O jogo é um simulador 2D de pixel art para celular na horizontal, mantido por uma pessoa e por agentes de código.

## Problema

A stack precisa abrir no macOS e no Windows, exportar para Android e iOS no futuro e ser legível por agentes sem um runtime extra.

## Decisão

Godot 4.8 estável, só GDScript, renderer `gl_compatibility`, viewport 844×390, filtro Nearest.

## Alternativas

C# foi descartado: o projeto não tem solução .NET. Um canvas web sairia do editor que já produz a arte de interface.

## Consequências

Autoloads e `class_name` têm regras de compilação próprias. Exportação mobile ainda não tem preset. A versão do projeto em `project.godot` é 0.1.0.

## Status

Em uso.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0001 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | Não se aplica |
| Dependências | Nenhuma |
| Critérios de aceite | Projeto abre e roda no Godot 4.8 com a suíte de testes |
| Pendências | Preset de exportação Android e iOS (ADR 0012) |
| Compatibilidade | Troca de versão do Godot exige ADR novo |
