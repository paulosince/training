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


## Terceira rodada · elásticos · 01/01/2027

- agachamento_elastico
- extensao_joelho_elastico
- caminhada_lateral_elastico
- abducao_elastico
- ponte_elastico
- supino_elastico
- crucifixo_elastico
- remada_elastico
- abertura_elastico
- elevacao_lateral_elastico
- rosca_elastico
- triceps_elastico
- rotacao_externa_elastico
- pallof_elastico
- puxada_elastico
- coice_elastico
- desenvolvimento_elastico

Referências técnicas consultadas (diagramas originais, sem copiar imagens): [Mayo Clinic agachamento](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/squat/vid-20084672), [rosca](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/biceps-curl/vid-20084666), [caminhada lateral](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/hip-abduction-walk/vid-20084671), [ACE treino com elástico](https://www.acefitness.org/continuing-education/certified/july-2025/8897/the-ace-workout-builder-for-resistance-band-workouts/), [ACE catálogo elásticos](https://www.acefitness.org/resources/everyone/exercise-library/equipment/resistance-bands-cables/), [ACE crucifixo](https://www.acefitness.org/resources/everyone/exercise-library/160/standing-chest-fly/), [ACE anti-rotação](https://www.acefitness.org/resources/everyone/exercise-library/332/standing-anti-rotation-press/), [ACE tríceps](https://www.acefitness.org/resources/everyone/exercise-library/3/triceps-pressdown/), [ACE ponte com faixa](https://www.acefitness.org/resources/pros/expert-articles/6471/recruit-the-glutes-6-exercises-to-improve-mobility-and-strength/), [ACE coice](https://www.acefitness.org/resources/pros/expert-articles/4977/6-moves-for-stronger-glutes/), [NHS extensão de joelho](https://www.opalreturntowork.nhs.uk/exercises/seated-knee-extension/). As linhas douradas representam a faixa; âncoras devem ser estáveis, técnica/amplitude/carga e variações confirmadas pelo instrutor. Não são prescrição nem avaliação biomecânica individual. Puxada para o rosto ainda sem guia próprio.

## Massinha 3D · 01/01/2027

Elevação lateral e remada curvada com halteres: duas posições estáticas do mesmo personagem, conferidas visualmente. Referências técnicas: [ACE elevação lateral](https://www.acefitness.org/resources/everyone/exercise-library/26/lateral-raise/) e [ACE remada com halteres](https://www.acefitness.org/resources/everyone/blog/5241/4-upper-body-movements-for-beginners/). Imagens educativas originais, sem prescrição individual.

## Massinha 3D · 02/01/2027 · máquinas de costas

Remada baixa com triângulo e puxada alta: duas posições estáticas do mesmo personagem, conferidas visualmente, aparelho genérico. Referências de técnica [ACE Remada sentada](https://www.acefitness.org/resources/everyone/exercise-library/48/seated-row/) e [ACE Puxada alta sentada](https://www.acefitness.org/resources/everyone/exercise-library/158/seated-lat-pulldown/). A orientação de carga, ajuste e amplitude é individualizada por profissional.

## Massinha 3D · 02/01/2027 · movimentos sem carga

Rotação dos ombros sentada (círculos pequenos nos dois sentidos), elevação lateral de perna e inseto morto (alternar braço e perna oposta). Ilustrações gerais, não prescrição individual. Referências: [Leeds NHS](https://www.learningdisabilityservice-leeds.nhs.uk/wp-content/uploads/2020/08/Upper-Body-Exercise.pdf), [Royal Berkshire NHS — quadril](https://www.royalberkshire.nhs.uk/media/qfljlxzd/physio-core-exercise-programme-matplusgynae.pdf), [Royal Berkshire NHS — inseto morto](https://www.royalberkshire.nhs.uk/media/grynpqee/strength-and-conditioning-exercise-class_jul23.pdf).

## Elíptico · 02/01/2027

Um quadro de postura e equipamento genérico Massinha 3D, com pés apoiados e mãos nos puxadores; as setas apenas ilustram o movimento contínuo. Sem animação nem carga prescrita. Referências [Mayo Clinic](https://www.mayoclinic.org/healthy-lifestyle/fitness/multimedia/elliptical-machine/img-20007790) e [ACE](https://www.acefitness.org/continuingeducation/courses/support_items/OLC-TCO-10/Session2.pdf#page=115). Descartadas poses duplicadas ou mecanicamente confusas.
