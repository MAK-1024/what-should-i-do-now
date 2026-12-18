-- Ensure every user can SELECT, INSERT, UPDATE, and DELETE their own
-- categories (including per-user seeded starter categories), and ensure
-- deleting a category cascades to delete all tasks referencing it.

alter table public.categories enable row level security;

drop policy if exists "Categories are viewable by owner or global defaults"
  on public.categories;
create policy "Categories are viewable by owner or global defaults"
  on public.categories
  for select
  to authenticated
  using (user_id is null or auth.uid() = user_id);

drop policy if exists "Users can insert their own categories"
  on public.categories;
create policy "Users can insert their own categories"
  on public.categories
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own categories"
  on public.categories;
create policy "Users can update their own categories"
  on public.categories
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own categories"
  on public.categories;
create policy "Users can delete their own categories"
  on public.categories
  for delete
  to authenticated
  using (auth.uid() = user_id);

-- Update every foreign key referencing public.categories(id) to ON DELETE CASCADE
-- (including public.tasks.category_id) so deleting a category deletes its tasks.
do $$
declare
  r record;
begin
  for r in
    select
      con.conname as constraint_name,
      ns.nspname as table_schema,
      cls.relname as table_name,
      att.attname as column_name
    from pg_constraint con
    join pg_class cls on cls.oid = con.conrelid
    join pg_namespace ns on ns.oid = cls.relnamespace
    join pg_attribute att
      on att.attrelid = con.conrelid
     and att.attnum = con.conkey[1]
    where con.contype = 'f'
      and con.confrelid = 'public.categories'::regclass
  loop
    execute format(
      'alter table %I.%I drop constraint if exists %I',
      r.table_schema,
      r.table_name,
      r.constraint_name
    );
    execute format(
      'alter table %I.%I add constraint %I foreign key (%I) references public.categories(id) on delete cascade',
      r.table_schema,
      r.table_name,
      r.constraint_name,
      r.column_name
    );
  end loop;
end $$;
