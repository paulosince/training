# Training

O treino da família, um dia depois do outro. É um app web instalável (PWA): abre no navegador e, no iPhone, pode ir para a tela de início pelo botão Compartilhar › Adicionar à Tela de Início.

## O que o app faz

- **Perfis da família:** ao abrir, aparece uma fotinha para cada pessoa cadastrada, como no Windows. Dá para cadastrar mais pessoas, com nome, cor e foto.
- **Calendário:** rolagem vertical sem fim, para o passado e para o futuro. Mostra a sequência de dias (streak), os dias feitos, os congelados, os de descanso e o fundo colorido da fase em que cada dia cai.
- **Treino:** o treino do dia, com 1 a 3 imagens de como fazer cada exercício (pode ser GIF ou vídeo curto), um toque para cada série feita e cronômetro para os exercícios por tempo.
- **Perfil:** dias de descanso de cada pessoa, tema claro, escuro ou o do aparelho, pessoas da família, convite para outra pessoa e saída da conta.
- **Sem internet:** o app abre e funciona sem internet. O que for feito fica guardado no aparelho e sobe para o banco quando a conexão voltar.
- **Movimento:** nada surge nem some do nada. Telas deslizam, a pílula da barra de abas acompanha o dedo, séries se enchem de cor e cartões feitos se recolhem. Com "reduzir movimento" ligado no aparelho, as animações ficam curtas.

As regras de sequência, congelamento e recuperação estão em [`docs/PRODUCT.md`](docs/PRODUCT.md).

## Como subir um plano de treino

Os planos entram direto no banco do Neon, montados com o ChatGPT ou o Claude. O passo a passo, com o texto para colar na conversa, está em [`docs/COMO_SUBIR_UM_TREINO.md`](docs/COMO_SUBIR_UM_TREINO.md). O modelo para qualquer IA montar um plano, com exemplo, regras e o catálogo de exercícios, está em [`modelos/`](modelos/README.md). As imagens dos exercícios ficam em [`imagens/exercicios/`](imagens/exercicios/LEIA-ME.md) e podem ser trocadas por fotos, GIFs, WebP animados ou vídeos curtos.

## Como é feito

- **JavaScript puro, em módulos ES**, sem framework e sem etapa de build. Cada pasta tem uma responsabilidade:
  - `js/dominio/`: regras sem tela (datas, plano, sequência, desenhos dos exercícios). Tem testes.
  - `js/dados/`: login, chamadas ao banco, guardado no aparelho (IndexedDB) e fila do que falta subir.
  - `js/nucleo/`: peças gerais (criação de elementos, estado, movimento, tema, ícones).
  - `js/componentes/`: partes de tela reaproveitadas (avatar, folha que sobe, cronômetro, editor de pessoa).
  - `js/telas/`: cada tela e cada aba.
- **CSS** em `css/`: `temas.css` tem as cores dos dois temas; as telas só usam variáveis.
- **Banco:** Neon Postgres. O esquema e as funções estão em `banco/`. As tabelas ficam fora do alcance da internet; o app só chama funções que conferem o token do aparelho.
- **Login:** e-mail e senha, pelo Neon Auth. Quem cria a conta confirma o e-mail com um código de 6 dígitos, e também dá para trocar a senha com um código. Depois do login, o aparelho recebe um token próprio, guardado nele, e não depende de cookie de terceiros (o Safari do iPhone bloqueia esses cookies).
- **Fontes:** Bricolage Grotesque e Figtree, incluídas em `fontes/` (licença SIL Open Font License).

## Rodar no computador

```sh
python3 -m http.server 8080
```

Abra `http://localhost:8080`. O login só funciona nos endereços liberados no Neon Auth (o `localhost` está liberado).

## Testes

```sh
node --test testes/*.test.js
```

Criou, apagou ou renomeou algum arquivo em `css/`, `js/`, `fontes/` ou `icones/`? Rode `node ferramentas/atualizar-sw.mjs` para o app continuar abrindo sem internet. Um teste avisa se esquecer.

## Publicação

O workflow `.github/workflows/pages.yml` roda os testes e publica o app no GitHub Pages a cada mudança no `main`. O GitHub Pages precisa estar ligado no repositório, com a origem "GitHub Actions" (Settings › Pages).

## Privacidade

Este repositório é público. Nenhum nome, e-mail, foto ou treino da família entra aqui: esses dados ficam só no banco.
