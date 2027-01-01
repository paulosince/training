"""Desenha os ícones do app: três bolinhas de fase e um anel (o dia de hoje).

Uso: python3 ferramentas/desenhar-icones.py  (precisa do Pillow)
A largura do desenho é uma fração do ícone, para sobrar respiro nas laterais.
"""
from pathlib import Path
from PIL import Image, ImageDraw

FUNDO = (15, 17, 21, 255)
CORES = [(255, 138, 101), (61, 214, 195), (167, 139, 250)]
ANEL = (244, 241, 234)
ESCALA = 4  # desenha maior e reduz, para bordas lisas
PASTA = Path(__file__).resolve().parent.parent / 'icones'


def desenhar(lado, largura_util, cantos):
    """largura_util: fração do lado ocupada pelas quatro bolinhas."""
    L = lado * ESCALA
    img = Image.new('RGBA', (L, L), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if cantos:
        d.rounded_rectangle([0, 0, L - 1, L - 1], radius=int(L * 0.22), fill=FUNDO)
    else:
        d.rectangle([0, 0, L, L], fill=FUNDO)
    # Proporções: bolinha = 1, espaço = 0.2, anel = 0.82 (traço 0.125)
    unidades = 3 * 1 + 3 * 0.2 + 0.82
    u = L * largura_util / unidades
    x = (L - L * largura_util) / 2
    cy = L / 2
    for cor in CORES:
        d.ellipse([x, cy - u / 2, x + u, cy + u / 2], fill=cor)
        x += u * 1.2
    r = u * 0.82 / 2
    d.ellipse([x, cy - r, x + 2 * r, cy + r], outline=ANEL, width=round(u * 0.125))
    return img.resize((lado, lado), Image.LANCZOS)


desenhar(512, 0.72, True).save(PASTA / 'icone-512.png')
desenhar(192, 0.72, True).save(PASTA / 'icone-192.png')
desenhar(180, 0.72, False).save(PASTA / 'apple-touch-icon.png')
# Máscara: o sistema corta até um círculo de 80% do lado, então o desenho fica menor.
desenhar(512, 0.62, False).save(PASTA / 'icone-mascaravel-512.png')
print('ícones desenhados em', PASTA)
