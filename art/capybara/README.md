# Capivara — proposta 2

Segunda proposta da capivara treinadora (estética de massinha, corpo inteiro, braço flexionado com munhequeira, sorriso e faixa esportiva na cabeça), ainda **não aprovada** como referência canônica. Não produzir variações nem animações antes da aprovação.

A imagem é desenhada por código, sem imagens de terceiros: `render.py` modela a capivara com formas 3D simples (elipsoides e caixas arredondadas), aplica uma textura leve de massinha e ilumina a cena.

Gerar de novo (Python 3 com numpy e Pillow):

```
python3 render.py 1536 capy.png
```

Arquivos usados no app, derivados dessa renderização:
- `Training/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024 px, sem transparência).
- `Training/Resources/Assets.xcassets/Capybara.imageset/` (medalhão circular de 200 pt, usado na splash).
