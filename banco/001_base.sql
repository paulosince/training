-- Training: banco de dados da PWA da família.
--
-- Repositório público: este arquivo não leva nome, e-mail, foto nem treino
-- de ninguém. Os dados da família entram direto no banco.
--
-- Desenho:
-- - As tabelas ficam no esquema `treino`, que a Data API não expõe.
-- - O app só chama as funções do esquema `public` (via /rpc), todas
--   SECURITY DEFINER, e cada uma confere o token do aparelho.
-- - O token do aparelho nasce no login por e-mail e senha (abrir_sessao) e
--   dura até alguém sair. Assim o app não depende de cookie de terceiros, que o
--   Safari do iPhone bloqueia.

create extension if not exists pgcrypto;

create schema if not exists treino;

-- Famílias e contas -------------------------------------------------------

create table treino.familias (
  id uuid primary key default gen_random_uuid(),
  criada_em timestamptz not null default now()
);

-- E-mails liberados para uma família (preenchida direto no banco). Só valem
-- depois que a pessoa confirma o e-mail com o código.
create table treino.emails_autorizados (
  email text primary key check (email = lower(email)),
  familia_id uuid not null references treino.familias(id) on delete cascade
);

create table treino.contas (
  usuario_id text primary key,              -- sub do login (neon_auth.user.id)
  email text,
  familia_id uuid references treino.familias(id) on delete set null,
  criada_em timestamptz not null default now()
);

create table treino.sessoes (
  token_hash bytea primary key,
  usuario_id text not null references treino.contas(usuario_id) on delete cascade,
  aparelho text,
  criada_em timestamptz not null default now(),
  usada_em timestamptz not null default now()
);

create table treino.convites (
  codigo_hash bytea primary key,
  familia_id uuid not null references treino.familias(id) on delete cascade,
  criado_por text references treino.contas(usuario_id) on delete set null,
  expira_em timestamptz not null default now() + interval '7 days',
  usado_em timestamptz
);

-- Pessoas, exercícios, planos e treinos feitos ---------------------------

create table treino.pessoas (
  id uuid primary key default gen_random_uuid(),
  familia_id uuid not null references treino.familias(id) on delete cascade,
  nome text not null check (char_length(nome) between 1 and 40),
  cor smallint not null default 0 check (cor between 0 and 7),
  foto text check (foto is null or (foto like 'data:image/%' and octet_length(foto) < 400000)),
  -- 0 = domingo ... 6 = sábado
  dias_descanso smallint[] not null default '{0}' check (dias_descanso <@ '{0,1,2,3,4,5,6}'),
  ordem int not null default 0,
  criada_em timestamptz not null default now(),
  atualizada_em timestamptz not null default now()
);

create table treino.exercicios (
  codigo text primary key check (codigo ~ '^[a-z0-9]+(_[a-z0-9]+)*$'),
  nome text not null,
  tipo text not null check (tipo in ('tempo', 'repeticoes')),
  dica text
);

-- Cada plano enviado é uma versão nova; vale o mais recente de cada pessoa.
create table treino.planos (
  id uuid primary key default gen_random_uuid(),
  pessoa_id uuid not null references treino.pessoas(id) on delete cascade,
  conteudo jsonb not null,
  inicio date not null default current_date,
  criado_em timestamptz not null default now()
);
create index on treino.planos (pessoa_id, criado_em desc);

create table treino.treinos_feitos (
  id uuid primary key,                      -- gerado no aparelho: reenviar não duplica
  pessoa_id uuid not null references treino.pessoas(id) on delete cascade,
  plano_id uuid not null references treino.planos(id) on delete cascade,
  fase int not null check (fase >= 0),
  posicao int not null check (posicao >= 0),
  dia date not null,                        -- dia local do aparelho
  feito_em timestamptz not null,
  series jsonb not null default '[]'
);
create index on treino.treinos_feitos (pessoa_id, dia);

-- Ninguém acessa as tabelas direto pela Data API.
alter table treino.familias enable row level security;
alter table treino.emails_autorizados enable row level security;
alter table treino.contas enable row level security;
alter table treino.sessoes enable row level security;
alter table treino.convites enable row level security;
alter table treino.pessoas enable row level security;
alter table treino.exercicios enable row level security;
alter table treino.planos enable row level security;
alter table treino.treinos_feitos enable row level security;
revoke all on schema treino from public;

-- Validação do plano (formato descrito em docs/TRAINING_FORMAT.md) --------

create function treino.validar_plano() returns trigger
language plpgsql as $$
declare
  c jsonb := new.conteudo;
  fase jsonb;
  t jsonb;
  ex jsonb;
  tipo_ex text;
  nf int := 0;
  nt int;
  ne int;
begin
  if jsonb_typeof(c) <> 'object' then
    raise exception 'O plano precisa ser um objeto JSON.';
  end if;
  if coalesce(c->>'formato', '') <> '1' then
    raise exception 'O campo "formato" precisa ser 1.';
  end if;
  if coalesce(c->>'nome', '') = '' then
    raise exception 'O plano precisa de "nome".';
  end if;
  if coalesce(jsonb_typeof(c->'fases'), '') <> 'array' or jsonb_array_length(c->'fases') = 0 then
    raise exception 'O plano precisa de pelo menos uma fase em "fases".';
  end if;
  for fase in select value from jsonb_array_elements(c->'fases') loop
    nf := nf + 1;
    if coalesce(fase->>'nome', '') = '' then
      raise exception 'A fase % precisa de "nome".', nf;
    end if;
    if coalesce(jsonb_typeof(fase->'treinos'), '') <> 'array' or jsonb_array_length(fase->'treinos') = 0 then
      raise exception 'A fase % precisa de pelo menos um treino.', nf;
    end if;
    nt := 0;
    for t in select value from jsonb_array_elements(fase->'treinos') loop
      nt := nt + 1;
      if coalesce(jsonb_typeof(t->'exercicios'), '') <> 'array' or jsonb_array_length(t->'exercicios') = 0 then
        raise exception 'O treino % da fase % precisa de exercícios.', nt, nf;
      end if;
      ne := 0;
      for ex in select value from jsonb_array_elements(t->'exercicios') loop
        ne := ne + 1;
        select e.tipo into tipo_ex from treino.exercicios e where e.codigo = ex->>'codigo';
        if tipo_ex is null then
          raise exception 'Fase %, treino %, exercício %: o código "%" não existe em treino.exercicios.',
            nf, nt, ne, ex->>'codigo';
        end if;
        if tipo_ex = 'repeticoes' and (ex ? 'duracao_s' or coalesce((ex->>'repeticoes')::int, 0) < 1) then
          raise exception 'Fase %, treino %, exercício "%": é por repetições, informe só "repeticoes".',
            nf, nt, ex->>'codigo';
        end if;
        if tipo_ex = 'tempo' and (ex ? 'repeticoes' or coalesce((ex->>'duracao_s')::int, 0) < 1) then
          raise exception 'Fase %, treino %, exercício "%": é por tempo, informe só "duracao_s".',
            nf, nt, ex->>'codigo';
        end if;
        if coalesce((ex->>'series')::int, 1) < 1 then
          raise exception 'Fase %, treino %, exercício "%": "series" precisa ser 1 ou mais.',
            nf, nt, ex->>'codigo';
        end if;
      end loop;
    end loop;
  end loop;
  return new;
end $$;

create trigger validar_plano before insert or update on treino.planos
  for each row execute function treino.validar_plano();

-- Funções internas ---------------------------------------------------------

create function treino.hash(texto text) returns bytea
language sql immutable as $$ select sha256(convert_to(texto, 'UTF8')) $$;

create function treino.conta_do_token(p_token text) returns treino.contas
language plpgsql as $$
declare
  uid text;
  conta treino.contas;
begin
  update treino.sessoes set usada_em = now()
   where token_hash = treino.hash(p_token)
  returning usuario_id into uid;
  select * into conta from treino.contas where usuario_id = uid;
  if conta.usuario_id is null then
    raise exception 'sessao_invalida' using errcode = '28000';
  end if;
  return conta;
end $$;

create function treino.familia_do_token(p_token text) returns uuid
language plpgsql as $$
declare
  conta treino.contas := treino.conta_do_token(p_token);
begin
  if conta.familia_id is null then
    raise exception 'sem_familia' using errcode = '28000';
  end if;
  return conta.familia_id;
end $$;

create function treino.pessoa_da_familia(p_pessoa uuid, p_familia uuid) returns void
language plpgsql as $$
begin
  if not exists (select 1 from treino.pessoas where id = p_pessoa and familia_id = p_familia) then
    raise exception 'pessoa_nao_encontrada' using errcode = '42501';
  end if;
end $$;

-- API do app (Data API: POST /rpc/<nome>) ----------------------------------

-- Chamada logo depois do login, com o JWT do usuário.
create function public.abrir_sessao(p_aparelho text default null) returns jsonb
language plpgsql security definer set search_path = treino, public as $$
declare
  uid text := auth.user_id();
  mail text := lower(auth.jwt() ->> 'email');
  token text := encode(gen_random_bytes(32), 'base64');
  fam uuid;
begin
  if uid is null then
    raise exception 'login_necessario' using errcode = '28000';
  end if;
  -- O e-mail só libera a família depois de confirmado com o código enviado a ele.
  if coalesce((auth.jwt() ->> 'emailVerified')::boolean, false) then
    select familia_id into fam from emails_autorizados where email = mail;
  end if;
  insert into contas (usuario_id, email, familia_id) values (uid, mail, fam)
  on conflict (usuario_id) do update
    set email = excluded.email,
        familia_id = coalesce(contas.familia_id, excluded.familia_id)
  returning familia_id into fam;
  insert into sessoes (token_hash, usuario_id, aparelho) values (hash(token), uid, left(p_aparelho, 80));
  return jsonb_build_object('token', token, 'tem_familia', fam is not null);
end $$;

create function public.usar_convite(p_token text, p_codigo text) returns boolean
language plpgsql security definer set search_path = treino, public as $$
declare
  conta contas := conta_do_token(p_token);
  fam uuid;
begin
  update convites set usado_em = now()
   where codigo_hash = hash(upper(regexp_replace(p_codigo, '[^A-Za-z0-9]', '', 'g')))
     and usado_em is null and expira_em > now()
  returning familia_id into fam;
  if fam is null then
    return false;
  end if;
  update contas set familia_id = fam where usuario_id = conta.usuario_id;
  return true;
end $$;

create function public.criar_convite(p_token text) returns text
language plpgsql security definer set search_path = treino, public as $$
declare
  conta contas := conta_do_token(p_token);
  alfabeto text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  codigo text := '';
  b bytea := gen_random_bytes(8);
begin
  if conta.familia_id is null then
    raise exception 'sem_familia' using errcode = '28000';
  end if;
  for i in 0..7 loop
    codigo := codigo || substr(alfabeto, (get_byte(b, i) % 32) + 1, 1);
  end loop;
  insert into convites (codigo_hash, familia_id, criado_por) values (hash(codigo), conta.familia_id, conta.usuario_id);
  return codigo;
end $$;

create function public.encerrar_sessao(p_token text) returns void
language sql security definer set search_path = treino, public as $$
  delete from sessoes where token_hash = hash(p_token);
$$;

-- Tudo o que o app precisa para funcionar off-line, numa chamada só.
create function public.estado(p_token text) returns jsonb
language plpgsql security definer set search_path = treino, public as $$
declare
  fam uuid := familia_do_token(p_token);
begin
  return jsonb_build_object(
    'pessoas', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'nome', p.nome, 'cor', p.cor, 'foto', p.foto,
        'dias_descanso', to_jsonb(p.dias_descanso), 'ordem', p.ordem,
        'atualizada_em', p.atualizada_em) order by p.ordem, p.criada_em)
      from pessoas p where p.familia_id = fam), '[]'),
    'exercicios', coalesce((
      select jsonb_agg(jsonb_build_object('codigo', e.codigo, 'nome', e.nome, 'tipo', e.tipo, 'dica', e.dica) order by e.nome)
      from exercicios e), '[]'),
    'planos', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', pl.id, 'pessoa_id', pl.pessoa_id, 'conteudo', pl.conteudo,
        'inicio', pl.inicio, 'criado_em', pl.criado_em) order by pl.criado_em)
      from planos pl join pessoas p on p.id = pl.pessoa_id
      where p.familia_id = fam), '[]'),
    'treinos_feitos', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', f.id, 'pessoa_id', f.pessoa_id, 'plano_id', f.plano_id, 'fase', f.fase,
        'posicao', f.posicao, 'dia', f.dia, 'feito_em', f.feito_em, 'series', f.series) order by f.feito_em)
      from treinos_feitos f join pessoas p on p.id = f.pessoa_id
      where p.familia_id = fam), '[]')
  );
end $$;

create function public.registrar_treino(
  p_token text, p_id uuid, p_pessoa uuid, p_plano uuid, p_fase int, p_posicao int,
  p_dia date, p_feito_em timestamptz, p_series jsonb
) returns void
language plpgsql security definer set search_path = treino, public as $$
declare
  fam uuid := familia_do_token(p_token);
begin
  perform pessoa_da_familia(p_pessoa, fam);
  if not exists (select 1 from planos where id = p_plano and pessoa_id = p_pessoa) then
    raise exception 'plano_nao_encontrado' using errcode = '42501';
  end if;
  insert into treinos_feitos (id, pessoa_id, plano_id, fase, posicao, dia, feito_em, series)
  values (p_id, p_pessoa, p_plano, p_fase, p_posicao, p_dia, p_feito_em, coalesce(p_series, '[]'))
  on conflict (id) do nothing;
end $$;

create function public.salvar_pessoa(
  p_token text, p_id uuid, p_nome text, p_cor smallint, p_foto text,
  p_dias_descanso smallint[], p_ordem int
) returns void
language plpgsql security definer set search_path = treino, public as $$
declare
  fam uuid := familia_do_token(p_token);
begin
  if exists (select 1 from pessoas where id = p_id and familia_id <> fam) then
    raise exception 'pessoa_nao_encontrada' using errcode = '42501';
  end if;
  insert into pessoas (id, familia_id, nome, cor, foto, dias_descanso, ordem)
  values (p_id, fam, p_nome, p_cor, p_foto, coalesce(p_dias_descanso, '{0}'), coalesce(p_ordem, 0))
  on conflict (id) do update
    set nome = excluded.nome, cor = excluded.cor, foto = excluded.foto,
        dias_descanso = excluded.dias_descanso, ordem = excluded.ordem, atualizada_em = now();
end $$;

-- Só as funções públicas ficam ao alcance da Data API.
revoke all on all functions in schema public from public;
grant usage on schema public to anonymous, authenticated;
grant execute on function public.abrir_sessao(text) to authenticated;
grant execute on function
  public.usar_convite(text, text),
  public.criar_convite(text),
  public.encerrar_sessao(text),
  public.estado(text),
  public.registrar_treino(text, uuid, uuid, uuid, int, int, date, timestamptz, jsonb),
  public.salvar_pessoa(text, uuid, text, smallint, text, smallint[], int)
to anonymous, authenticated;
