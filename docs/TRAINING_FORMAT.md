# Training — Formato dos arquivos de treino e do catálogo

Registro de decisões de 25/12/2026, atualizado em 01/01/2027 para a PWA. Os exemplos são ilustrativos: não são prescrição de exercícios nem orientação clínica.

## 1. Visão geral

Decisões aprovadas:
- Uma IA (ChatGPT ou Claude) elabora o treino fora do aplicativo e grava o plano direto no banco do Neon, na tabela `treino.planos`. O passo a passo está em [`COMO_SUBIR_UM_TREINO.md`](COMO_SUBIR_UM_TREINO.md).
- O plano é um JSON, guardado na coluna `conteudo`.
- O plano só cita o código de cada exercício. Nome, tipo (tempo ou repetições), grupo, equipamento e dica vêm do catálogo, na tabela `treino.exercicios`. As imagens de cada código ficam em `imagens/exercicios/`.
- O modelo para as IAs, com exemplo, JSON Schema e catálogo, está em [`modelos/`](../modelos/README.md).

## 2. Plano de treino

### 2.1 Estrutura

Decisões aprovadas:
- Hierarquia: plano → fases → treinos → exercícios.
- Os treinos de uma fase seguem uma sequência (treino 1, 2, 3…), sem dia da semana.
- O app encaixa os treinos nos dias que não são de descanso. Os dias de descanso são definidos pelo usuário no Perfil.
- A fase é contada em número de treinos. O calendário da Jornada projeta as datas a partir dos dias de descanso.
- Dia perdido empurra a fase; nenhum treino é pulado.
- Nomes, quantidade e duração das fases vêm do próprio plano, como já registrado em `PRODUCT.md`.
- Cada exercício é por tempo ou por repetições, com séries, voltas e descanso quando aplicável, como na tela de execução descrita em `PRODUCT.md`.

### 2.2 Campos

As regras exatas estão em [`modelos/treino.schema.json`](../modelos/treino.schema.json), gerado a partir do catálogo, e o banco confere as mesmas.

Plano:

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `formato` | número inteiro | sim | Versão do formato do arquivo. Começa em 1. |
| `nome` | texto | sim | Nome do plano, exibido no app. |
| `fases` | lista de fases | sim | Em ordem de execução. |

Fase:

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `nome` | texto | sim | Nome da fase, exibido no bloco cromático da Jornada. |
| `treinos` | lista de treinos | sim | Em ordem. O tamanho da fase é a quantidade de treinos desta lista. |

Treino:

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `nome` | texto | não | Nome curto do treino. Sem nome, o app mostra a posição na fase. |
| `voltas` | número inteiro | não | Quantas vezes a lista de exercícios é repetida em circuito. Padrão: 1. |
| `descanso_entre_voltas_s` | número inteiro | não | Descanso, em segundos, entre uma volta e outra. |
| `exercicios` | lista de exercícios | sim | Em ordem de execução. |

Exercício dentro de um treino:

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `codigo` | texto | sim | Código de um exercício do catálogo. |
| `series` | número inteiro | não | Padrão: 1. |
| `repeticoes` | número inteiro | se o exercício for por repetições | Repetições por série. |
| `duracao_s` | número inteiro | se o exercício for por tempo | Duração de cada série, em segundos. |
| `descanso_s` | número inteiro | não | Descanso, em segundos, depois de cada série. |

Proposta a validar: o tipo (tempo ou repetições) vem do catálogo. O plano informa `repeticoes` ou `duracao_s` conforme esse tipo, nunca os dois.

### 2.3 Exemplo ilustrativo

Uma fase com dois treinos curtos. Os valores servem só para mostrar o formato.

```json
{
  "formato": 1,
  "nome": "Plano de exemplo",
  "fases": [
    {
      "nome": "Fase de exemplo",
      "treinos": [
        {
          "nome": "Treino A",
          "exercicios": [
            { "codigo": "rotacao_ombros", "series": 2, "duracao_s": 30, "descanso_s": 20 },
            { "codigo": "elevacao_bracos", "series": 2, "repeticoes": 8, "descanso_s": 30 }
          ]
        },
        {
          "nome": "Treino B",
          "voltas": 2,
          "descanso_entre_voltas_s": 45,
          "exercicios": [
            { "codigo": "marcha_no_lugar", "duracao_s": 40 },
            { "codigo": "elevacao_bracos", "repeticoes": 8 }
          ]
        }
      ]
    }
  ]
}
```

## 3. Catálogo de exercícios

- O catálogo se edita num só lugar: `banco/catalogo.json` (código, nome, tipo, grupo, equipamento e dica). Depois, `node ferramentas/gerar-catalogo.mjs` gera a carga do banco (`banco/002_exercicios.sql`), o catálogo e o schema em `modelos/` e as imagens provisórias que faltarem.
- Códigos em minúsculas, sem acentos, com `_` entre palavras. Um código publicado não muda de significado nem é reaproveitado, para planos antigos continuarem válidos.
- Cada código tem de 1 a 3 imagens, listadas em `imagens/exercicios/lista.json`. Como trocar está em [`imagens/exercicios/LEIA-ME.md`](../imagens/exercicios/LEIA-ME.md). Um exercício novo pode entrar direto no banco; enquanto não tiver imagem, o app mostra um boneco genérico.
- As demonstrações precisam de revisão técnica antes do uso real.

## 4. Plano novo

- Cada plano gravado é uma versão nova para a pessoa. O app usa a mais recente.
- O histórico de treinos feitos e a sequência são preservados.
- A coluna `inicio` diz a partir de que dia o plano vale. O primeiro treino cai no primeiro dia que não é de descanso, a partir dessa data.
- O banco confere o plano antes de guardar. Se faltar campo obrigatório, se um código não existir no catálogo ou se `repeticoes`/`duracao_s` não combinar com o tipo do exercício, ele recusa com uma mensagem clara e nada é alterado.
- Voltas de circuito (`voltas`) viram séries a mais de cada exercício na tela.

## 5. Questões abertas

- Se uma fase pode repetir uma sequência curta de treinos várias vezes, em vez de listar cada treino.
- Como consultar ou voltar a uma versão anterior do plano pelo app.

Não registrar neste repositório público planos individualizados, dados pessoais de saúde ou informações que identifiquem alguém.
