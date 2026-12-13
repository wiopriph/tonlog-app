-- Deleting an account from the app or the site. The stores require it wherever an account can be created.
-- A manager leaves the company and its records stay. The only owner takes the company with them.
-- The sign-in itself is removed by the server afterwards: only the service role can do that.

create function public.delete_account_data(p_company_name text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_member public.company_members%rowtype;
  v_company_name text;
begin
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select * into v_member
  from public.company_members
  where user_id = v_user_id and status <> 'revoked';

  if found and v_member.role = 'owner' then
    if exists (
      select 1 from public.company_members
      where company_id = v_member.company_id and user_id <> v_user_id and status <> 'revoked'
    ) then
      raise exception 'company_has_members';
    end if;

    select name into v_company_name from public.companies where id = v_member.company_id;
    if lower(btrim(coalesce(p_company_name, ''))) <> lower(btrim(v_company_name)) then
      raise exception 'company_name_mismatch';
    end if;

    -- A purchase with payments refuses to be deleted, so the payments go first.
    delete from public.payments where company_id = v_member.company_id;
    delete from public.companies where id = v_member.company_id;
    return 'company_deleted';
  end if;

  -- Records keep their author by id; the name and the membership are what identifies the person.
  delete from public.company_members where user_id = v_user_id;
  update public.profiles set display_name = '', ui_locale = null where id = v_user_id;
  return 'left';
end;
$$;

revoke execute on function public.delete_account_data(text) from public, anon, authenticated;
grant execute on function public.delete_account_data(text) to authenticated;
