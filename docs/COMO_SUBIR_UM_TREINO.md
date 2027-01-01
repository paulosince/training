# Como subir um plano de treino

O plano é montado numa conversa com o ChatGPT ou o Claude e gravado direto no banco do Neon (projeto **training**, banco **neondb**). O app mostra o plano novo na próxima vez que abrir com internet.

## 1. Texto para colar na conversa

Troque o que está entre `<>` antes de enviar.

> Quero montar um plano de treino sem equipamento para `<nome da pessoa, como está no app>`, com `<objetivo, nível, tempo por treino, restrições>`.
>
> Use o banco do Neon, projeto "training", banco "neondb". Antes de montar:
> 1. Rode `select codigo, nome, tipo, dica from treino.exercicios order by nome;` e use só esses códigos. Se precisar de um exercício que não está lá, proponha o código, o nome e o tipo, e espere eu aprovar antes de inserir em `treino.exercicios`.
> 2. Siga o formato descrito em https://github.com/paulosince/training/blob/main/docs/TRAINING_FORMAT.md: `formato` 1, `nome`, `fases` (cada uma com `nome` e `treinos`), e em cada exercício `codigo`, `series` e `repeticoes` (se o tipo for repeticoes) ou `duracao_s` (se for tempo), com `descanso_s` quando fizer sentido.
>
> Me mostre o plano antes de gravar. Depois do meu sim, grave assim:
>
> ```sql
> insert into treino.planos (pessoa_id, conteudo, inicio)
> values ((select id from treino.pessoas where nome = '<nome>'), '<plano em JSON>'::jsonb, current_date);
> ```
>
> Se o banco recusar, leia a mensagem de erro, corrija o plano e me mostre de novo.

## 2. O que o banco confere

O banco recusa o plano, sem gravar nada, quando:

- falta `formato` 1, `nome` ou pelo menos uma fase com treinos;
- um código não existe em `treino.exercicios`;
- um exercício por repetições vem sem `repeticoes`, ou com `duracao_s`;
- um exercício por tempo vem sem `duracao_s`, ou com `repeticoes`;
- `series` é menor que 1.

## 3. Outras consultas úteis

Pessoas da família:

```sql
select id, nome, dias_descanso from treino.pessoas order by ordem;
```

Plano em uso de cada pessoa:

```sql
select distinct on (p.id) p.nome, pl.conteudo->>'nome' as plano, pl.inicio
from treino.pessoas p join treino.planos pl on pl.pessoa_id = p.id
order by p.id, pl.criado_em desc;
```

Treinos feitos nos últimos 14 dias:

```sql
select p.nome, f.dia, f.fase, f.posicao
from treino.treinos_feitos f join treino.pessoas p on p.id = f.pessoa_id
where f.dia > current_date - 14 order by f.dia desc;
```
