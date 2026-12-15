-- Ensure every user can SELECT, INSERT, UPDATE, and DELETE their own
-- categories (including per-user seeded starter categories), and ensure
-- deleting a category safely sets tasks.category_id = NULL rather than
-- deleting tasks or failing with a foreign-key violation.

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

-- Allow tasks to become uncategorized (category_id = NULL) when a category is deleted.
alter table public.tasks
  alter column category_id drop not null;

alter table public.tasks
  drop constraint if exists tasks_category_id_fkey;

alter table public.tasks
  add constraint tasks_category_id_fkey
  foreign key (category_id)
  references public.categories(id)
  on delete set null;
