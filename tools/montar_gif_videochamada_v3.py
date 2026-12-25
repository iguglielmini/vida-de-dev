#!/usr/bin/env python3
"""Monta os GIFs da Videochamada V3 a partir das capturas reais do verificador.

Antes: godot --resolution 844x390 -s tests/verificar_videochamada_v3.gd -- --capturas --gif
       (e o mesmo em 1688x780).
Saída em _arquivo_local/relatorios_validacao/videochamada_v3/.
"""
from pathlib import Path
from PIL import Image

PASTA = Path("_arquivo_local/relatorios_validacao/videochamada_v3")
FLUXO = [
    "01-onboarding", "02-retorno-ao-quadro", "03-daily", "04-foco-teclado", "05-microfone-camera",
    "06-encerrar-daily", "07-daily-retorno-ao-quadro", "08-desafio-antes", "09-retorno-ao-desafio",
    "10-conversa-1a1", "11a-call-do-colega", "11-call-confirmar-saida", "12-call-encerrada-quadro",
    "13-texto-longo-inicio", "14-texto-longo-fim",
]


def paleta(caminho: Path) -> Image.Image:
    return Image.open(caminho).convert("RGB").convert("P", palette=Image.ADAPTIVE, colors=255)


def fluxo(resolucao: str) -> Path | None:
    pasta = PASTA / resolucao
    quadros = [pasta / (nome + ".png") for nome in FLUXO]
    faltam = [q.name for q in quadros if not q.exists()]
    if faltam:
        print("%s: faltam %s" % (resolucao, ", ".join(faltam)))
        return None
    imagens = [paleta(q) for q in quadros]
    saida = PASTA / ("fluxo-%s.gif" % resolucao)
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=1400, loop=0)
    return saida


def animacao(resolucao: str) -> Path | None:
    quadros = sorted((PASTA / resolucao / "quadros").glob("quadro_*.png"))
    if not quadros:
        return None
    imagens = [paleta(q) for q in quadros]
    saida = PASTA / ("foco-e-fala-%s.gif" % resolucao)
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=80, loop=0)
    return saida


def main() -> None:
    for resolucao in ["844x390", "1688x780"]:
        for gerado in (fluxo(resolucao), animacao(resolucao)):
            if gerado:
                print(gerado)


if __name__ == "__main__":
    main()
