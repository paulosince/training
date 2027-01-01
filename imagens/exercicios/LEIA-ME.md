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

## Guias originais de academia · 01/01/2027

- rosca_direta_halteres
- rosca_martelo_halteres
- rosca_concentrada
- elevacao_lateral_halteres
- elevacao_frontal_halteres
- desenvolvimento_halteres
- triceps_coice_halteres
- triceps_frances_halteres
- triceps_testa_halteres
- supino_halteres_chao
- remada_curvada_halteres
- remada_unilateral_halteres
- agachamento_goblet
- agachamento_halteres
- elevacao_panturrilha_halteres

Referências de técnica, sem cópia de imagens: [Mayo Clinic](https://www.mayoclinic.org/healthy-lifestyle/fitness/in-depth/strength-training/art-20046031), [rosca com halteres](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/biceps-curl/vid-20084675), [supino](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/chest-press/vid-20084677), [remada](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/bent-over-row/vid-20084680), [ACE](https://www.acefitness.org/resources/everyone/exercise-library/). Diagramas originais esquemáticos, não prescrição clínica. O instrutor deve orientar carga, amplitude e ajuste de aparelhos. Outros exercícios continuam com guias provisórios ou indisponíveis, identificados na biblioteca.

## Segunda rodada de guias · 01/01/2027

- afundo_halteres
- subida_na_cadeira_halteres
- levantamento_terra_romeno_halteres
- elevacao_quadril_halteres
- levantamento_terra_kettlebell
- swing_kettlebell
- crucifixo_halteres_chao
- pullover_halteres
- crucifixo_invertido_halteres
- giro_russo_halter
- flexao_lateral_halter
- barra_fixa
- barra_negativa
- pendurado_na_barra

Referências técnicas: [ACE exercícios com halteres](https://www.acefitness.org/resources/everyone/exercise-library/equipment/dumbbells/), [ACE kettlebell](https://www.acefitness.org/resources/pros/expert-articles/5269/how-to-get-started-with-kettlebells/), [ACE biblioteca](https://www.acefitness.org/resources/everyone/exercise-library/). Diagramas educativos originais. Movimentos avançados, como swing e barra fixa, exigem orientação do instrutor, especialmente com limitações físicas; não são recomendação individual.
