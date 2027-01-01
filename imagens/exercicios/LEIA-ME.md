# Imagens dos exercícios

Cada exercício mostra de 1 a 3 imagens, na ordem. Quais arquivos cada exercício mostra está em [`lista.json`](lista.json), pelo código do exercício.

As imagens de agora são provisórias: bonecos de traço para os exercícios que já tinham desenho, e um cartão com o nome para os outros.

## Trocar uma imagem

- **Mesmo nome:** substitua o arquivo, por exemplo `agachamento-1.svg`, por outro com o mesmo nome e a mesma extensão. Não precisa mexer na lista.
- **Outro formato:** ponha o arquivo novo aqui, por exemplo `agachamento.gif`, e troque a linha do exercício em `lista.json`: `"agachamento": ["agachamento.gif"]`. Apague os arquivos antigos que sobrarem.

Formatos aceitos: SVG, PNG, JPG, GIF e WebP (animados também), e vídeo curto MP4 ou WebM, que toca sem som e em repetição. Para animação, WebP animado ou MP4 costumam ficar bem mais leves que GIF, com a mesma aparência.

Dicas:

- Proporção perto de 16:11 (por exemplo 480×330), fundo claro ou transparente. O app mostra as imagens numa moldura clara nos dois temas.
- Tente manter cada arquivo abaixo de 1 MB. O app guarda no aparelho as imagens dos exercícios que estão nos planos, para abrir sem internet.
- Use imagens que você fez ou com licença livre.

Depois de trocar, rode `node ferramentas/gerar-catalogo.mjs`, que atualiza `modelos/exercicios.json`, e publique. Ele não sobrescreve o que você trocou.
