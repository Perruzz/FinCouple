-- =============================================================================
--  FinCouple — Schema Supabase (PostgreSQL 15+)
-- =============================================================================
--  Incolla l'intero file nello SQL Editor di Supabase ed esegui ("Run").
--  Lo script è idempotente: può essere rieseguito senza perdere dati.
--
--  Contenuto:
--    1. Estensioni e funzioni di utilità
--    2. Tabelle (couples, partners, incomes, accounts, goals, recurring_rules,
--       scheduled_expenses, transactions, receipts, wishlist_items)
--    3. Indici
--    4. Trigger (updated_at, saldo cache dei conti)
--    5. Funzioni di appartenenza / privacy (SECURITY DEFINER)
--    6. Row-Level Security ("Mio, Tuo, Nostro")
--    7. RPC di pairing (create_couple, join_couple, regenerate_invite_code)
--    8. Storage bucket "receipts" + policy
--    9. Pubblicazione Realtime
--
--  Convenzioni:
--    * Importi in centesimi di euro (bigint) per evitare errori di arrotondamento.
--    * Cancellazioni "soft" tramite deleted_at, così si propagano via sync.
--    * updated_at è sempre impostato dal server (orologio unico per il sync LWW).
--    * Gli UUID sono generati dal client (offline-first) ma hanno un default.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Estensioni e utilità
-- -----------------------------------------------------------------------------
create extension if not exists "pgcrypto";

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Codice invito leggibile: 6 caratteri senza ambiguità (niente 0/O, 1/I).
create or replace function public.generate_invite_code()
returns text
language plpgsql
volatile
set search_path = public
as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  candidate text;
  i int;
begin
  loop
    candidate := '';
    for i in 1..6 loop
      candidate := candidate || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    exit when not exists (select 1 from public.couples c where c.invite_code = candidate);
  end loop;
  return candidate;
end;
$$;

-- -----------------------------------------------------------------------------
-- 2. Tabelle
-- -----------------------------------------------------------------------------

-- Spazio di coppia ------------------------------------------------------------
create table if not exists public.couples (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (char_length(name) between 1 and 80),
  invite_code       text unique,
  split_mode        text not null default 'proportional'
                    check (split_mode in ('equal', 'proportional', 'custom')),
  split_ratio_a_bp  integer not null default 5000 check (split_ratio_a_bp between 0 and 10000),
  safety_buffer_bp  integer not null default 1000 check (safety_buffer_bp between 0 and 5000),
  created_by        uuid references auth.users (id) on delete set null,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  deleted_at        timestamptz
);
comment on table public.couples is 'Spazio condiviso della coppia con le regole di ripartizione predefinite.';
comment on column public.couples.split_ratio_a_bp is 'Quota del partner A in basis point (6000 = 60%) usata con split_mode = custom.';
comment on column public.couples.safety_buffer_bp is 'Cuscinetto di sicurezza applicato al calcolo della capacità PAC (1000 = 10%).';

-- Partner (profili) -----------------------------------------------------------
create table if not exists public.partners (
  id            uuid primary key default gen_random_uuid(),
  couple_id     uuid not null references public.couples (id) on delete cascade,
  user_id       uuid references auth.users (id) on delete set null,
  display_name  text not null check (char_length(display_name) between 1 and 40),
  emoji         text not null default '🙂',
  color_index   integer not null default 0,
  role          text not null check (role in ('a', 'b')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  unique (couple_id, role)
);
comment on table public.partners is 'I due membri della coppia. role a = chi ha creato lo spazio, b = chi si è unito.';

-- Conti ("Mio, Tuo, Nostro") ----------------------------------------------------
create table if not exists public.accounts (
  id                     uuid primary key default gen_random_uuid(),
  couple_id              uuid not null references public.couples (id) on delete cascade,
  owner_id               uuid references public.partners (id) on delete set null,
  is_joint               boolean not null default false,
  name                   text not null check (char_length(name) between 1 and 60),
  type                   text not null check (type in ('checking', 'prepaid', 'cash', 'savings', 'investment', 'credit_card', 'loan')),
  visibility             text not null default 'transparent'
                         check (visibility in ('private', 'balance_only', 'transparent')),
  opening_balance_cents  bigint not null default 0,
  opening_date           date not null default current_date,
  color_index            integer not null default 0,
  archived_at            timestamptz,
  sort_order             integer not null default 0,
  balance_cache_cents    bigint,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  deleted_at             timestamptz,
  constraint accounts_owner_consistency check (
    (is_joint and owner_id is null and visibility = 'transparent')
    or (not is_joint and owner_id is not null)
  )
);
comment on column public.accounts.visibility is 'private = invisibile al partner, balance_only = solo saldo, transparent = visibilità completa.';
comment on column public.accounts.balance_cache_cents is 'Saldo calcolato lato server: permette al partner di vedere il totale dei conti "Solo Saldo" senza i movimenti.';

-- Entrate (versionate per non corrompere lo storico) -----------------------------
create table if not exists public.incomes (
  id                uuid primary key default gen_random_uuid(),
  couple_id         uuid not null references public.couples (id) on delete cascade,
  partner_id        uuid not null references public.partners (id) on delete cascade,
  series_id         uuid not null,
  label             text not null check (char_length(label) between 1 and 60),
  kind              text not null default 'salary' check (kind in ('salary', 'variable', 'other')),
  amount_cents      bigint not null check (amount_cents >= 0),
  pay_day           smallint not null default 27 check (pay_day between 1 and 31),
  account_id        uuid references public.accounts (id) on delete set null,
  has_thirteenth    boolean not null default false,
  thirteenth_month  smallint not null default 12 check (thirteenth_month between 1 and 12),
  has_fourteenth    boolean not null default false,
  fourteenth_month  smallint not null default 7 check (fourteenth_month between 1 and 12),
  amortize_extras   boolean not null default true,
  auto_post         boolean not null default true,
  valid_from        date not null default current_date,
  valid_to          date,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  deleted_at        timestamptz,
  constraint incomes_valid_range check (valid_to is null or valid_to >= valid_from)
);
comment on column public.incomes.series_id is 'Raggruppa le versioni della stessa entrata: un aumento chiude la versione precedente (valid_to) e ne apre una nuova.';

-- Obiettivi / salvadanai -------------------------------------------------------
create table if not exists public.goals (
  id                   uuid primary key default gen_random_uuid(),
  couple_id            uuid not null references public.couples (id) on delete cascade,
  owner_id             uuid references public.partners (id) on delete set null,
  name                 text not null check (char_length(name) between 1 and 80),
  emoji                text not null default '🎯',
  color_index          integer not null default 0,
  kind                 text not null default 'other'
                       check (kind in ('emergency', 'car', 'house', 'travel', 'tech', 'education', 'wedding', 'other')),
  target_cents         bigint not null check (target_cents > 0),
  target_date          date not null,
  initial_saved_cents  bigint not null default 0 check (initial_saved_cents >= 0),
  monthly_plan_cents   bigint check (monthly_plan_cents is null or monthly_plan_cents >= 0),
  priority             smallint not null default 2 check (priority between 1 and 3),
  is_private           boolean not null default false,
  completed_at         timestamptz,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  deleted_at           timestamptz
);
comment on column public.goals.owner_id is 'NULL = obiettivo di coppia, altrimenti obiettivo individuale.';

-- Spese fisse e ricorrenti -----------------------------------------------------
create table if not exists public.recurring_rules (
  id                    uuid primary key default gen_random_uuid(),
  couple_id             uuid not null references public.couples (id) on delete cascade,
  owner_id              uuid references public.partners (id) on delete set null,
  account_id            uuid not null references public.accounts (id) on delete cascade,
  to_account_id         uuid references public.accounts (id) on delete set null,
  kind                  text not null default 'expense' check (kind in ('expense', 'transfer')),
  title                 text not null check (char_length(title) between 1 and 80),
  amount_cents          bigint not null check (amount_cents > 0),
  category              text,
  subcategory           text,
  frequency             text not null default 'monthly'
                        check (frequency in ('weekly', 'monthly', 'bimonthly', 'quarterly', 'semiannual', 'yearly')),
  day_of_month          smallint not null default 1 check (day_of_month between 1 and 31),
  start_date            date not null default current_date,
  end_date              date,
  is_shared             boolean not null default false,
  split_mode            text check (split_mode in ('equal', 'proportional', 'custom', 'exact', 'full_a', 'full_b')),
  split_ratio_a_bp      integer check (split_ratio_a_bp between 0 and 10000),
  is_fixed              boolean not null default true,
  auto_post             boolean not null default true,
  is_paused             boolean not null default false,
  reminder_days_before  smallint not null default 2 check (reminder_days_before between 0 and 60),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz,
  constraint recurring_transfer_target check (kind = 'expense' or to_account_id is not null)
);

-- Spese programmate (anche "Da Definire" con range min–max) ----------------------
create table if not exists public.scheduled_expenses (
  id                        uuid primary key default gen_random_uuid(),
  couple_id                 uuid not null references public.couples (id) on delete cascade,
  owner_id                  uuid references public.partners (id) on delete set null,
  account_id                uuid references public.accounts (id) on delete set null,
  title                     text not null check (char_length(title) between 1 and 80),
  category                  text,
  note                      text,
  due_date                  date not null,
  period_end                date,
  is_uncertain              boolean not null default false,
  amount_cents              bigint not null check (amount_cents >= 0),
  min_amount_cents          bigint check (min_amount_cents is null or min_amount_cents >= 0),
  max_amount_cents          bigint check (max_amount_cents is null or max_amount_cents >= 0),
  status                    text not null default 'planned' check (status in ('planned', 'converted', 'cancelled')),
  converted_transaction_id  uuid,
  reminder_days_before      smallint not null default 14 check (reminder_days_before between 0 and 120),
  is_shared                 boolean not null default false,
  split_mode                text check (split_mode in ('equal', 'proportional', 'custom', 'exact', 'full_a', 'full_b')),
  split_ratio_a_bp          integer check (split_ratio_a_bp between 0 and 10000),
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now(),
  deleted_at                timestamptz,
  constraint scheduled_range check (
    not is_uncertain
    or (min_amount_cents is not null and max_amount_cents is not null and min_amount_cents <= max_amount_cents)
  ),
  constraint scheduled_period check (period_end is null or period_end >= due_date)
);
comment on column public.scheduled_expenses.amount_cents is 'Importo certo oppure stima prudenziale (= massimo del range) per le spese "Da Definire".';

-- Movimenti -------------------------------------------------------------------
create table if not exists public.transactions (
  id             uuid primary key default gen_random_uuid(),
  couple_id      uuid not null references public.couples (id) on delete cascade,
  kind           text not null check (kind in ('expense', 'income', 'transfer', 'settlement', 'adjustment', 'goal_deposit', 'goal_withdrawal')),
  amount_cents   bigint not null,
  account_id     uuid not null references public.accounts (id) on delete cascade,
  to_account_id  uuid references public.accounts (id) on delete set null,
  partner_id     uuid not null references public.partners (id) on delete cascade,
  occurred_on    date not null default current_date,
  category       text,
  subcategory    text,
  merchant       text,
  note           text,
  is_shared      boolean not null default false,
  split_mode     text check (split_mode in ('equal', 'proportional', 'custom', 'exact', 'full_a', 'full_b')),
  share_a_cents  bigint not null default 0,
  share_b_cents  bigint not null default 0,
  is_fixed       boolean not null default false,
  receipt_id     uuid,
  recurring_id   uuid references public.recurring_rules (id) on delete set null,
  scheduled_id   uuid references public.scheduled_expenses (id) on delete set null,
  goal_id        uuid references public.goals (id) on delete set null,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  deleted_at     timestamptz,
  constraint transactions_amount_sign check (
    (kind = 'adjustment' and amount_cents <> 0) or (kind <> 'adjustment' and amount_cents > 0)
  ),
  constraint transactions_transfer_target check (
    (kind = 'transfer' and to_account_id is not null and to_account_id <> account_id)
    or (kind = 'settlement' and (to_account_id is null or to_account_id <> account_id))
    or (kind not in ('transfer', 'settlement'))
  ),
  constraint transactions_goal_link check (
    (kind in ('goal_deposit', 'goal_withdrawal') and goal_id is not null)
    or (kind not in ('goal_deposit', 'goal_withdrawal'))
  ),
  constraint transactions_shares check (
    not is_shared or share_a_cents + share_b_cents = amount_cents
  )
);
comment on column public.transactions.share_a_cents is 'Quota congelata al momento della spesa: cambiare le percentuali in futuro non altera lo storico.';

-- Scontrini & garanzie --------------------------------------------------------
create table if not exists public.receipts (
  id                   uuid primary key default gen_random_uuid(),
  couple_id            uuid not null references public.couples (id) on delete cascade,
  owner_id             uuid not null references public.partners (id) on delete cascade,
  transaction_id       uuid references public.transactions (id) on delete set null,
  merchant             text,
  total_cents          bigint,
  purchase_date        date,
  category             text,
  raw_text             text,
  local_path           text,
  storage_path         text,
  warranty_months      smallint check (warranty_months is null or warranty_months between 1 and 120),
  warranty_expires_on  date,
  note                 text,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  deleted_at           timestamptz
);

-- Wishlist & lista della spesa condivisa ---------------------------------------
create table if not exists public.wishlist_items (
  id                        uuid primary key default gen_random_uuid(),
  couple_id                 uuid not null references public.couples (id) on delete cascade,
  added_by                  uuid not null references public.partners (id) on delete cascade,
  list_type                 text not null default 'wishlist' check (list_type in ('wishlist', 'shopping', 'gift')),
  title                     text not null check (char_length(title) between 1 and 120),
  note                      text,
  url                       text,
  estimated_cents           bigint check (estimated_cents is null or estimated_cents >= 0),
  priority                  smallint not null default 2 check (priority between 1 and 3),
  for_partner_id            uuid references public.partners (id) on delete set null,
  is_done                   boolean not null default false,
  converted_goal_id         uuid,
  converted_transaction_id  uuid,
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now(),
  deleted_at                timestamptz
);
comment on column public.wishlist_items.for_partner_id is 'Idea regalo: l''elemento è nascosto al partner destinatario.';

-- -----------------------------------------------------------------------------
-- 3. Indici
-- -----------------------------------------------------------------------------
create unique index if not exists partners_user_unique on public.partners (user_id) where user_id is not null and deleted_at is null;
create index if not exists partners_couple_idx on public.partners (couple_id, updated_at);
create index if not exists accounts_couple_idx on public.accounts (couple_id, updated_at);
create index if not exists accounts_owner_idx on public.accounts (owner_id);
create index if not exists incomes_couple_idx on public.incomes (couple_id, updated_at);
create index if not exists incomes_series_idx on public.incomes (series_id, valid_from);
create index if not exists goals_couple_idx on public.goals (couple_id, updated_at);
create index if not exists recurring_couple_idx on public.recurring_rules (couple_id, updated_at);
create index if not exists scheduled_couple_idx on public.scheduled_expenses (couple_id, updated_at);
create index if not exists scheduled_due_idx on public.scheduled_expenses (couple_id, due_date) where status = 'planned';
create index if not exists transactions_couple_date_idx on public.transactions (couple_id, occurred_on desc);
create index if not exists transactions_couple_updated_idx on public.transactions (couple_id, updated_at);
create index if not exists transactions_account_idx on public.transactions (account_id);
create index if not exists transactions_to_account_idx on public.transactions (to_account_id) where to_account_id is not null;
create index if not exists transactions_goal_idx on public.transactions (goal_id) where goal_id is not null;
create index if not exists transactions_shared_idx on public.transactions (couple_id) where is_shared;
create index if not exists receipts_couple_idx on public.receipts (couple_id, updated_at);
create index if not exists receipts_warranty_idx on public.receipts (warranty_expires_on) where warranty_expires_on is not null;
create index if not exists wishlist_couple_idx on public.wishlist_items (couple_id, updated_at);

-- -----------------------------------------------------------------------------
-- 4. Trigger
-- -----------------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array[
    'couples', 'partners', 'accounts', 'incomes', 'goals', 'recurring_rules',
    'scheduled_expenses', 'transactions', 'receipts', 'wishlist_items'
  ]
  loop
    execute format('drop trigger if exists %I on public.%I', t || '_set_updated_at', t);
    execute format(
      'create trigger %I before insert or update on public.%I for each row execute function public.set_updated_at()',
      t || '_set_updated_at', t
    );
  end loop;
end;
$$;

-- Effetto netto dei movimenti su un conto (stessa logica del client Dart).
create or replace function public.account_tx_delta(p_account uuid)
returns bigint
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(sum(
    case
      when t.account_id = p_account and t.kind in ('income', 'adjustment', 'goal_withdrawal') then t.amount_cents
      when t.account_id = p_account and t.kind in ('expense', 'goal_deposit', 'transfer', 'settlement') then -t.amount_cents
      when t.to_account_id = p_account and t.kind in ('transfer', 'settlement') then t.amount_cents
      else 0
    end
  ), 0)::bigint
  from public.transactions t
  where t.deleted_at is null
    and (t.account_id = p_account or t.to_account_id = p_account);
$$;

-- Ogni scrittura su un conto ricalcola il saldo cache (il valore inviato dal client viene ignorato).
create or replace function public.tg_accounts_balance_cache()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.balance_cache_cents := new.opening_balance_cents + public.account_tx_delta(new.id);
  return new;
end;
$$;

drop trigger if exists accounts_balance_cache on public.accounts;
create trigger accounts_balance_cache
  before insert or update on public.accounts
  for each row execute function public.tg_accounts_balance_cache();

-- "Tocca" i conti coinvolti da un movimento: il trigger BEFORE UPDATE ricalcola il saldo
-- e aggiorna updated_at, così il partner riceve via Realtime il nuovo saldo aggregato.
create or replace function public.touch_account(p_account uuid)
returns void
language sql
security definer
set search_path = public
as $$
  update public.accounts set updated_at = now() where id = p_account;
$$;

create or replace function public.tg_transactions_refresh_balances()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op in ('UPDATE', 'DELETE') then
    perform public.touch_account(old.account_id);
    if old.to_account_id is not null then
      perform public.touch_account(old.to_account_id);
    end if;
  end if;
  if tg_op in ('INSERT', 'UPDATE') then
    if tg_op = 'INSERT' or new.account_id is distinct from old.account_id then
      perform public.touch_account(new.account_id);
    end if;
    if new.to_account_id is not null
       and (tg_op = 'INSERT' or new.to_account_id is distinct from old.to_account_id) then
      perform public.touch_account(new.to_account_id);
    end if;
  end if;
  return null;
end;
$$;

drop trigger if exists transactions_refresh_balances on public.transactions;
create trigger transactions_refresh_balances
  after insert or update or delete on public.transactions
  for each row execute function public.tg_transactions_refresh_balances();

-- -----------------------------------------------------------------------------
-- 5. Funzioni di appartenenza e privacy (bypassano la RLS per evitare ricorsioni)
-- -----------------------------------------------------------------------------
create or replace function public.current_partner_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select p.id from public.partners p
  where p.user_id = auth.uid() and p.deleted_at is null
  limit 1;
$$;

create or replace function public.current_couple_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select p.couple_id from public.partners p
  where p.user_id = auth.uid() and p.deleted_at is null
  limit 1;
$$;

create or replace function public.is_couple_member(target_couple uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.partners p
    where p.couple_id = target_couple
      and p.user_id = auth.uid()
      and p.deleted_at is null
  );
$$;

-- Vero se l'utente può vedere i MOVIMENTI del conto (proprio, cointestato o trasparente).
create or replace function public.can_view_account_details(target_account uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.accounts a
    where a.id = target_account
      and public.is_couple_member(a.couple_id)
      and (a.is_joint or a.owner_id = public.current_partner_id() or a.visibility = 'transparent')
  );
$$;

-- Vero se l'utente può scrivere sul conto (proprio o cointestato).
create or replace function public.can_write_account(target_account uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.accounts a
    where a.id = target_account
      and public.is_couple_member(a.couple_id)
      and (a.is_joint or a.owner_id = public.current_partner_id())
  );
$$;

create or replace function public.is_visible_goal(target_goal uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.goals g
    where g.id = target_goal
      and public.is_couple_member(g.couple_id)
      and (g.owner_id is null or g.owner_id = public.current_partner_id() or not g.is_private)
  );
$$;

-- -----------------------------------------------------------------------------
-- 6. Row-Level Security
-- -----------------------------------------------------------------------------
alter table public.couples            enable row level security;
alter table public.partners           enable row level security;
alter table public.accounts           enable row level security;
alter table public.incomes            enable row level security;
alter table public.goals              enable row level security;
alter table public.recurring_rules    enable row level security;
alter table public.scheduled_expenses enable row level security;
alter table public.transactions       enable row level security;
alter table public.receipts           enable row level security;
alter table public.wishlist_items     enable row level security;

-- Rimuove le policy precedenti per rendere lo script rieseguibile.
do $$
declare
  pol record;
begin
  for pol in
    select policyname, tablename from pg_policies
    where schemaname = 'public'
      and tablename in ('couples', 'partners', 'accounts', 'incomes', 'goals', 'recurring_rules',
                        'scheduled_expenses', 'transactions', 'receipts', 'wishlist_items')
  loop
    execute format('drop policy if exists %I on public.%I', pol.policyname, pol.tablename);
  end loop;
end;
$$;

-- couples: visibili e modificabili dai membri; la creazione passa dalla RPC create_couple.
create policy couples_select on public.couples for select to authenticated
  using (public.is_couple_member(id));
create policy couples_insert on public.couples for insert to authenticated
  with check (public.is_couple_member(id));
create policy couples_update on public.couples for update to authenticated
  using (public.is_couple_member(id)) with check (public.is_couple_member(id));

-- partners: entrambi vedono i profili della coppia, ognuno modifica solo il proprio.
create policy partners_select on public.partners for select to authenticated
  using (public.is_couple_member(couple_id));
create policy partners_insert on public.partners for insert to authenticated
  with check (user_id = auth.uid() and public.is_couple_member(couple_id));
create policy partners_update on public.partners for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- accounts: i conti "private" del partner non esistono per l'altro.
create policy accounts_select on public.accounts for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (is_joint or owner_id = public.current_partner_id() or visibility <> 'private')
  );
create policy accounts_insert on public.accounts for insert to authenticated
  with check (
    public.is_couple_member(couple_id)
    and (is_joint or owner_id = public.current_partner_id())
  );
create policy accounts_update on public.accounts for update to authenticated
  using (public.is_couple_member(couple_id) and (is_joint or owner_id = public.current_partner_id()))
  with check (public.is_couple_member(couple_id) and (is_joint or owner_id = public.current_partner_id()));

-- incomes: condivise (servono alla ripartizione proporzionale), ognuno gestisce le proprie.
create policy incomes_select on public.incomes for select to authenticated
  using (public.is_couple_member(couple_id));
create policy incomes_insert on public.incomes for insert to authenticated
  with check (public.is_couple_member(couple_id) and partner_id = public.current_partner_id());
create policy incomes_update on public.incomes for update to authenticated
  using (public.is_couple_member(couple_id) and partner_id = public.current_partner_id())
  with check (public.is_couple_member(couple_id) and partner_id = public.current_partner_id());

-- goals: gli obiettivi individuali privati restano nascosti al partner.
create policy goals_select on public.goals for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (owner_id is null or owner_id = public.current_partner_id() or not is_private)
  );
create policy goals_insert on public.goals for insert to authenticated
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));
create policy goals_update on public.goals for update to authenticated
  using (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()))
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));

-- recurring_rules
create policy recurring_select on public.recurring_rules for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (owner_id is null or owner_id = public.current_partner_id() or is_shared
         or public.can_view_account_details(account_id))
  );
create policy recurring_insert on public.recurring_rules for insert to authenticated
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));
create policy recurring_update on public.recurring_rules for update to authenticated
  using (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()))
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));

-- scheduled_expenses
create policy scheduled_select on public.scheduled_expenses for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (owner_id is null or owner_id = public.current_partner_id() or is_shared
         or (account_id is not null and public.can_view_account_details(account_id)))
  );
create policy scheduled_insert on public.scheduled_expenses for insert to authenticated
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));
create policy scheduled_update on public.scheduled_expenses for update to authenticated
  using (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()))
  with check (public.is_couple_member(couple_id) and (owner_id is null or owner_id = public.current_partner_id()));

-- transactions: il cuore della matrice privacy.
--   * movimenti dei propri conti, dei conti cointestati e dei conti "trasparenti"
--   * spese di coppia e pareggi sempre visibili (servono al ledger "chi deve cosa")
--   * versamenti sugli obiettivi visibili
create policy transactions_select on public.transactions for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (
      partner_id = public.current_partner_id()
      or is_shared
      or kind = 'settlement'
      or public.can_view_account_details(account_id)
      or (to_account_id is not null and public.can_view_account_details(to_account_id))
      or (goal_id is not null and public.is_visible_goal(goal_id))
    )
  );
create policy transactions_insert on public.transactions for insert to authenticated
  with check (
    public.is_couple_member(couple_id)
    and (partner_id = public.current_partner_id() or public.can_write_account(account_id))
  );
create policy transactions_update on public.transactions for update to authenticated
  using (
    public.is_couple_member(couple_id)
    and (partner_id = public.current_partner_id() or public.can_write_account(account_id))
  )
  with check (
    public.is_couple_member(couple_id)
    and (partner_id = public.current_partner_id() or public.can_write_account(account_id))
  );

-- receipts: visibili al proprietario o se il movimento collegato è visibile.
create policy receipts_select on public.receipts for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (
      owner_id = public.current_partner_id()
      or exists (select 1 from public.transactions t where t.id = receipts.transaction_id)
    )
  );
create policy receipts_insert on public.receipts for insert to authenticated
  with check (public.is_couple_member(couple_id) and owner_id = public.current_partner_id());
create policy receipts_update on public.receipts for update to authenticated
  using (public.is_couple_member(couple_id) and owner_id = public.current_partner_id())
  with check (public.is_couple_member(couple_id) and owner_id = public.current_partner_id());

-- wishlist_items: le idee regalo restano una sorpresa per il destinatario.
create policy wishlist_select on public.wishlist_items for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (for_partner_id is null or for_partner_id <> public.current_partner_id() or added_by = public.current_partner_id())
  );
create policy wishlist_insert on public.wishlist_items for insert to authenticated
  with check (public.is_couple_member(couple_id) and added_by = public.current_partner_id());
create policy wishlist_update on public.wishlist_items for update to authenticated
  using (
    public.is_couple_member(couple_id)
    and (for_partner_id is null or for_partner_id <> public.current_partner_id() or added_by = public.current_partner_id())
  )
  with check (public.is_couple_member(couple_id));

-- -----------------------------------------------------------------------------
-- 7. RPC di pairing
-- -----------------------------------------------------------------------------
create or replace function public.create_couple(
  p_couple_name   text,
  p_display_name  text,
  p_emoji         text default '🙂',
  p_couple_id     uuid default null,
  p_partner_id    uuid default null
)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid     uuid := auth.uid();
  v_couple  uuid := coalesce(p_couple_id, gen_random_uuid());
  v_partner uuid := coalesce(p_partner_id, gen_random_uuid());
  v_code    text;
begin
  if v_uid is null then
    raise exception 'Utente non autenticato';
  end if;
  if exists (select 1 from public.partners p where p.user_id = v_uid and p.deleted_at is null) then
    raise exception 'Questo account appartiene già a uno spazio di coppia';
  end if;

  v_code := public.generate_invite_code();

  insert into public.couples (id, name, invite_code, created_by)
  values (v_couple, coalesce(nullif(trim(p_couple_name), ''), 'La nostra coppia'), v_code, v_uid);

  insert into public.partners (id, couple_id, user_id, display_name, emoji, color_index, role)
  values (v_partner, v_couple, v_uid, trim(p_display_name), coalesce(p_emoji, '🙂'), 0, 'a');

  return json_build_object('couple_id', v_couple, 'partner_id', v_partner, 'invite_code', v_code);
end;
$$;

create or replace function public.join_couple(
  p_invite_code   text,
  p_display_name  text,
  p_emoji         text default '🙂',
  p_partner_id    uuid default null
)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid     uuid := auth.uid();
  v_partner uuid := coalesce(p_partner_id, gen_random_uuid());
  v_couple  public.couples%rowtype;
  v_members int;
begin
  if v_uid is null then
    raise exception 'Utente non autenticato';
  end if;

  select * into v_couple from public.couples c
  where c.invite_code = upper(trim(p_invite_code)) and c.deleted_at is null;
  if not found then
    raise exception 'Codice invito non valido';
  end if;

  if exists (select 1 from public.partners p where p.user_id = v_uid and p.deleted_at is null) then
    raise exception 'Questo account appartiene già a uno spazio di coppia';
  end if;

  select count(*) into v_members from public.partners p
  where p.couple_id = v_couple.id and p.deleted_at is null;
  if v_members >= 2 then
    raise exception 'Questo spazio di coppia è già completo';
  end if;

  insert into public.partners (id, couple_id, user_id, display_name, emoji, color_index, role)
  values (v_partner, v_couple.id, v_uid, trim(p_display_name), coalesce(p_emoji, '🙂'), 1, 'b');

  return json_build_object('couple_id', v_couple.id, 'partner_id', v_partner, 'couple_name', v_couple.name);
end;
$$;

create or replace function public.regenerate_invite_code(p_couple_id uuid)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text;
begin
  if not public.is_couple_member(p_couple_id) then
    raise exception 'Operazione non consentita';
  end if;
  v_code := public.generate_invite_code();
  update public.couples set invite_code = v_code where id = p_couple_id;
  return v_code;
end;
$$;

revoke all on function public.create_couple(text, text, text, uuid, uuid) from public, anon;
revoke all on function public.join_couple(text, text, text, uuid) from public, anon;
revoke all on function public.regenerate_invite_code(uuid) from public, anon;
grant execute on function public.create_couple(text, text, text, uuid, uuid) to authenticated;
grant execute on function public.join_couple(text, text, text, uuid) to authenticated;
grant execute on function public.regenerate_invite_code(uuid) to authenticated;

-- -----------------------------------------------------------------------------
-- 8. Storage: foto degli scontrini (bucket privato, una cartella per coppia)
-- -----------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('receipts', 'receipts', false)
on conflict (id) do nothing;

drop policy if exists receipts_storage_select on storage.objects;
drop policy if exists receipts_storage_insert on storage.objects;
drop policy if exists receipts_storage_update on storage.objects;
drop policy if exists receipts_storage_delete on storage.objects;

create policy receipts_storage_select on storage.objects for select to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = public.current_couple_id()::text);
create policy receipts_storage_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'receipts' and (storage.foldername(name))[1] = public.current_couple_id()::text);
create policy receipts_storage_update on storage.objects for update to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = public.current_couple_id()::text);
create policy receipts_storage_delete on storage.objects for delete to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = public.current_couple_id()::text);

-- -----------------------------------------------------------------------------
-- 9. Realtime: le modifiche arrivano in tempo reale all'altro telefono
-- -----------------------------------------------------------------------------
do $$
declare
  t text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    create publication supabase_realtime;
  end if;
  foreach t in array array[
    'couples', 'partners', 'accounts', 'incomes', 'goals', 'recurring_rules',
    'scheduled_expenses', 'transactions', 'receipts', 'wishlist_items'
  ]
  loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end;
$$;

-- Fine dello schema ✔
