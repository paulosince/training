# Training — Formato dos arquivos de treino e do catálogo

Registro de decisões de 25/12/2026. Como em `PRODUCT.md`, este documento distingue decisões aprovadas de propostas a validar. Os exemplos são ilustrativos: não são prescrição de exercícios nem orientação clínica.

## 1. Visão geral

Decisões aprovadas:
- Uma IA elabora o treino fora do aplicativo. O usuário envia o arquivo resultante ao app por upload.
- O formato é JSON.
- Há dois arquivos com papéis diferentes:
  - **Plano de treino**, enviado pelo usuário: diz o que fazer e em que ordem.
  - **Catálogo de exercícios**, mantido no repositório: diz como cada exercício é demonstrado.
- O plano não carrega demonstrações. Ele só cita o código de cada exercício, e o app busca a demonstração no catálogo.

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

Proposta a validar: os nomes dos campos abaixo, a língua das chaves (português sem acentos), as unidades e o campo de versão do formato.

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

### 3.1 Decisões

Decisões aprovadas:
- O catálogo é ele mesmo um arquivo JSON de configuração, fácil de estender.
- Ele cresce pelo repositório: exercícios novos entram na próxima versão do app.
- Cada entrada tem código, nome, tipo (tempo ou repetições) e o arquivo da demonstração.
- As demonstrações são arquivos `.riv` (Rive). O catálogo JSON referencia esses arquivos.
- O catálogo JSON e o conjunto de `.riv` são atualizados juntos. Adicionar um exercício é incluir a entrada no JSON e o `.riv` correspondente, já revisado.
- As demonstrações precisam de revisão técnica antes do uso real, como já diz `PRODUCT.md`.

### 3.2 Campos

Proposta a validar: os nomes dos campos e os valores de `tipo`.

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `formato` | número inteiro | sim | Versão do formato do catálogo. Começa em 1. |
| `exercicios` | lista de entradas | sim | Uma entrada por exercício. |

Entrada:

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `codigo` | texto | sim | Identificador estável, citado pelos planos. |
| `nome` | texto | sim | Nome exibido na tela de execução. |
| `tipo` | `"tempo"` ou `"repeticoes"` | sim | Define se o plano informa `duracao_s` ou `repeticoes`. |
| `demonstracao` | texto | sim | Nome do arquivo `.riv` (Rive) da demonstração, incluído no app. |

Proposta a validar: códigos em minúsculas, sem acentos, com `_` entre palavras. Um código, uma vez publicado, não muda de significado nem é reaproveitado para outro exercício, para que planos antigos continuem válidos.

### 3.3 Exemplo ilustrativo

```json
{
  "formato": 1,
  "exercicios": [
    {
      "codigo": "elevacao_bracos",
      "nome": "Elevação dos braços",
      "tipo": "repeticoes",
      "demonstracao": "elevacao_bracos.riv"
    },
    {
      "codigo": "rotacao_ombros",
      "nome": "Rotação dos ombros",
      "tipo": "tempo",
      "demonstracao": "rotacao_ombros.riv"
    },
    {
      "codigo": "marcha_no_lugar",
      "nome": "Marcha no lugar",
      "tipo": "tempo",
      "demonstracao": "marcha_no_lugar.riv"
    }
  ]
}
```

## 4. Upload de um plano novo

Decisões aprovadas:
- Cada upload é adicionado e guardado como uma versão do plano.
- O app usa a versão mais recente.
- Nada se perde: o histórico de treinos feitos e o streak são preservados.

Propostas a validar:
- O app valida o arquivo antes de guardar. Se faltar campo obrigatório, se um código não existir no catálogo ou se `repeticoes`/`duracao_s` não combinar com o tipo do exercício, o upload é recusado com uma mensagem clara e nada é alterado.
- A versão nova começa pelo primeiro treino da primeira fase, no próximo dia que não for de descanso.

## 5. Implementação

- O catálogo fica em `Training/Resources/Catalog/exercises.json`. Os `.riv` entram ao lado, no app, com o nome indicado em `demonstracao`.
- A validação do upload segue a proposta da seção 4: campos obrigatórios, códigos do catálogo, `repeticoes` ou `duracao_s` conforme o tipo, e números positivos. Qualquer problema recusa o arquivo e nada muda.
- O plano novo começa no dia do envio, se for dia de treino, ou no próximo dia de treino.
- O app traz um plano de exemplo (`SamplePlan.json`) com os treinos A e B da seção 2.3, só para experimentar.

## 6. Questões abertas

- Se uma fase pode repetir uma sequência curta de treinos várias vezes, em vez de listar cada treino.
- Como registrar no catálogo que uma demonstração passou pela revisão técnica.
- Como o usuário consulta ou volta a uma versão anterior do plano.

Não registrar neste repositório público planos individualizados, dados pessoais de saúde ou informações que identifiquem o usuário.
