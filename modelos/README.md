# Modelo de treino para o app Training

Este arquivo é para qualquer IA (ChatGPT, Claude ou outra) montar um plano de treino que o app Training entende. Leia tudo antes de montar.

## Arquivos desta pasta

| Arquivo | Para que serve |
|---|---|
| [`treino.modelo.json`](treino.modelo.json) | Um plano completo de exemplo. Copie a estrutura. |
| [`treino.schema.json`](treino.schema.json) | As regras do arquivo em JSON Schema. Um plano válido passa nele. |
| [`exercicios.json`](exercicios.json) | O catálogo: todos os códigos de exercício que existem, com nome, tipo, grupo, equipamento e dica. |

Endereços públicos, para quem lê pela internet:

- https://paulosince.github.io/training/modelos/treino.modelo.json
- https://paulosince.github.io/training/modelos/treino.schema.json
- https://paulosince.github.io/training/modelos/exercicios.json

## Como o app usa o plano

- Plano → fases → treinos → exercícios, tudo em ordem.
- Cada treino é um dia de treino. O app coloca os treinos nos dias que não são de descanso da pessoa, um depois do outro. Dia perdido empurra o treino para o dia seguinte; nenhum é pulado.
- Cada fase ganha uma cor no calendário. Uma fase dura tantos dias de treino quantos forem os treinos dela. Para uma fase de 4 semanas com 3 treinos por semana, escreva 12 treinos.
- No treino, o app mostra o nome, as imagens e a dica de cada exercício. Exercício por repetições tem um botão por série; exercício por tempo tem cronômetro.

## Regras

1. `formato` é sempre `1`. `nome` é o nome do plano. `fases` tem pelo menos uma fase, cada uma com `nome` e pelo menos um treino.
2. Cada treino tem `exercicios` (pelo menos um) e pode ter `nome`, `voltas` e `descanso_entre_voltas_s`.
3. Use só códigos que estão em `exercicios.json`, exatamente como escritos. Não invente código. Se faltar um exercício, proponha código, nome, tipo, grupo e equipamento, e espere aprovação.
4. O tipo do exercício decide o campo:
   - tipo `repeticoes`: informe `repeticoes` e nunca `duracao_s`;
   - tipo `tempo`: informe `duracao_s` (em segundos) e nunca `repeticoes`.
5. `series` é opcional (padrão 1) e, se vier, é 1 ou mais. `descanso_s` é o descanso depois de cada série, em segundos.
6. `voltas` repete a lista de exercícios do treino em circuito. No app, cada volta vira uma série a mais de cada exercício.
7. Todos os números são inteiros. Não há outros campos além dos listados no schema.
8. Respeite o equipamento que a pessoa tem. Sem equipamento, use só exercícios com `"equipamento": "nenhum"`.

Valores de `grupo`: `pernas`, `gluteos`, `peito`, `costas`, `ombros`, `bracos`, `abdomen`, `cardio`, `mobilidade`, `alongamento`, `equilibrio`.

Valores de `equipamento`: `nenhum`, `halteres`, `elastico`, `kettlebell`, `cadeira` (cadeira, banco ou degrau firme), `barra` (barra fixa), `corda` (de pular), `bastao` (cabo de vassoura), `polia` (estação de cabos), `maquina` (aparelho de musculação).

## Como gravar

O plano é gravado no banco do Neon (projeto "training", banco "neondb"). O banco confere as mesmas regras e recusa, com uma mensagem clara, o plano que não passar.

```sql
insert into treino.planos (pessoa_id, conteudo, inicio)
values ((select id from treino.pessoas where nome = '<nome da pessoa>'), '<plano em JSON>'::jsonb, current_date);
```

`inicio` é o dia a partir do qual o plano vale. Cada plano gravado é uma versão nova para a pessoa; o histórico e a sequência de dias continuam.

Mostre o plano para a pessoa aprovar antes de gravar. O plano é uma sugestão de treino, não orientação médica: quem tem dor, lesão ou condição de saúde deve falar com um profissional antes.
