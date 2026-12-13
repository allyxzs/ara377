#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) a partir da
saída REAL de `./bin/ara377 demo`, desenhada numa folha de origami:
papel creme, vincos diagonais, vinco de montanha tracejado vermelho,
vinco de vale traço-ponto azul e canto dobrado. Só PIL + DejaVu.
"""
import os
import subprocess

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
PAPEL = (246, 239, 221)
VINCO = (201, 184, 150)
TINTA = (51, 48, 43)
CINZA = (107, 95, 76)
VERMELHO = (179, 64, 46)
AZUL = (46, 90, 168)
DOBRA = (226, 211, 172)

FONTE_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
FONTE_SERIF_IT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Italic.ttf"


def tracejado(d, p0, p1, cor, traco=9, falha=7, largura=2):
    """Linha tracejada (vinco de montanha) entre dois pontos."""
    import math
    dist = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
    passos = int(dist // (traco + falha)) + 1
    for i in range(passos):
        a = i * (traco + falha) / dist
        b = min(1.0, (i * (traco + falha) + traco) / dist)
        d.line([(p0[0] + (p1[0] - p0[0]) * a, p0[1] + (p1[1] - p0[1]) * a),
                (p0[0] + (p1[0] - p0[0]) * b, p0[1] + (p1[1] - p0[1]) * b)],
               fill=cor, width=largura)


def traco_ponto(d, p0, p1, cor):
    """Linha traço-ponto (vinco de vale)."""
    import math
    dist = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
    pos = 0.0
    while pos < dist:
        for comp in (14, 5, 2, 5):
            a = pos / dist
            b = min(1.0, (pos + comp) / dist)
            if comp != 5:
                d.line([(p0[0] + (p1[0] - p0[0]) * a,
                         p0[1] + (p1[1] - p0[1]) * a),
                        (p0[0] + (p1[0] - p0[0]) * b,
                         p0[1] + (p1[1] - p0[1]) * b)], fill=cor, width=2)
            pos += comp


def folha():
    img = Image.new("RGB", (LARGURA, ALTURA), PAPEL)
    d = ImageDraw.Draw(img)
    # vincos diagonais de fundo (a base quadrada do origami)
    tracejado(d, (0, ALTURA), (ALTURA, 0), VINCO, traco=8, falha=6, largura=1)
    traco_ponto(d, (LARGURA, ALTURA), (LARGURA - ALTURA, 0), VINCO)
    # canto superior direito dobrado
    d.polygon([(LARGURA - 52, 0), (LARGURA, 52), (LARGURA - 52, 52)],
              fill=DOBRA, outline=VINCO)
    d.line([(LARGURA - 52, 0), (LARGURA - 52, 52)], fill=VINCO, width=1)
    d.line([(LARGURA - 52, 52), (LARGURA, 52)], fill=VINCO, width=1)
    return img


def cabecalho(d):
    fonte = ImageFont.truetype(FONTE_SERIF, 21)
    d.text((48, 16), "FOLHA DE ORIGAMI — diagrama de dobras",
           font=fonte, fill=TINTA)
    fonte2 = ImageFont.truetype(FONTE_MONO, 13)
    d.text((48, 46), "$ ./bin/ara377 demo", font=fonte2, fill=CINZA)
    tracejado(d, (48, 68), (LARGURA - 48, 68), VERMELHO)


def desenha_linhas(img, linhas, y0=82, passo=15, tamanho=14):
    d = ImageDraw.Draw(img)
    fonte = ImageFont.truetype(FONTE_MONO, tamanho)
    for i, linha in enumerate(linhas):
        d.text((48, y0 + i * passo), linha, font=fonte, fill=TINTA)


def carimbo_dobre(img):
    """Caixinha tracejada 'dobre aqui' no canto inferior direito."""
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = LARGURA - 196, ALTURA - 64, LARGURA - 36, ALTURA - 20
    tracejado(d, (x0, y0), (x1, y0), VERMELHO)
    tracejado(d, (x0, y1), (x1, y1), VERMELHO)
    tracejado(d, (x0, y0), (x0, y1), VERMELHO)
    tracejado(d, (x1, y0), (x1, y1), VERMELHO)
    fonte = ImageFont.truetype(FONTE_SERIF_IT, 19)
    texto = "dobre aqui"
    caixa = d.textbbox((0, 0), texto, font=fonte)
    d.text(((x0 + x1 - (caixa[2] - caixa[0])) / 2 - caixa[0],
            (y0 + y1 - (caixa[3] - caixa[1])) / 2 - caixa[1]),
           texto, font=fonte, fill=VERMELHO)


def main():
    demo = subprocess.run([os.path.join(RAIZ, "bin", "ara377"), "demo"],
                          capture_output=True, text=True,
                          encoding="utf-8", check=True).stdout
    linhas = demo.rstrip("\n").split("\n")

    # print.png: a demo inteira na folha
    img = folha()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas, y0=80, passo=13, tamanho=13)
    carimbo_dobre(img)
    img.save(os.path.join(RAIZ, "assets", "print.png"))

    # demo.gif: as linhas vão aparecendo na folha (janela rolante de
    # 23 linhas); ~15 s no total, com pausa final na folha completa.
    visiveis = 23
    quadros = []
    duracoes = []
    for n in range(1, len(linhas) + 1):
        img = folha()
        cabecalho(ImageDraw.Draw(img))
        janela = linhas[max(0, n - visiveis):n]
        desenha_linhas(img, janela, y0=84, passo=16, tamanho=14)
        quadros.append(img)
        duracoes.append(520)
    img = folha()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas[-visiveis:], y0=84, passo=16, tamanho=14)
    carimbo_dobre(img)
    quadros.append(img)
    duracoes.append(1600)
    quadros[0].save(os.path.join(RAIZ, "assets", "demo.gif"),
                    save_all=True, append_images=quadros[1:],
                    duration=duracoes, loop=0)
    print("demo.gif: %d quadros, %.1f s; print.png ok"
          % (len(quadros), sum(duracoes) / 1000.0))


if __name__ == "__main__":
    main()
