-- The oldest build of the mobile app that may still work with the database.
-- The app reads the row of its platform at start and shows "Update the app" when its build number is lower.
-- A missing row means "any build": the check never locks out a working app.

create table public.app_versions (
  platform text primary key check (platform in ('ios', 'android')),
  min_build integer not null check (min_build >= 1),
  updated_at timestamptz not null default now()
);

alter table public.app_versions enable row level security;

-- Read before sign-in too; changed only by a migration or in the dashboard.
create policy app_versions_select on public.app_versions for select to anon, authenticated
  using (true);

revoke all on public.app_versions from anon, authenticated;
grant select on public.app_versions to anon, authenticated;
grant all on public.app_versions to service_role;

insert into public.app_versions (platform, min_build) values ('ios', 1), ('android', 1);
