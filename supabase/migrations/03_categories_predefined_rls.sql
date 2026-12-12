-- Ensure global predefined categories (user_id IS NULL) and user-owned
-- categories are both readable via RLS, while writes remain restricted
-- to the authenticated owner.

alter table public.categories
  add column if not exists is_default boolean not null default false;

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
