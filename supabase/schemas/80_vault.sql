-- Provider API keys live in Supabase Vault as secrets named provider_key_<provider>.
-- Admins can set, delete and see the status of keys; only the service role can read a key.

create or replace function public.set_provider_key(p_provider text, p_api_key text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  if p_provider is null or p_provider not in ('gemini', 'openai', 'anthropic') then
    raise exception 'Invalid provider: %', p_provider using errcode = '22023';
  end if;
  if coalesce(trim(p_api_key), '') = '' then
    raise exception 'API key is required' using errcode = '22023';
  end if;

  select id into v_id from vault.secrets where name = 'provider_key_' || p_provider;
  if v_id is null then
    perform vault.create_secret(trim(p_api_key), 'provider_key_' || p_provider, 'LLM provider API key');
  else
    perform vault.update_secret(v_id, trim(p_api_key));
  end if;
end;
$$;

create or replace function public.delete_provider_key(p_provider text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  if p_provider is null or p_provider not in ('gemini', 'openai', 'anthropic') then
    raise exception 'Invalid provider: %', p_provider using errcode = '22023';
  end if;
  delete from vault.secrets where name = 'provider_key_' || p_provider;
end;
$$;

-- Never returns the key itself.
create or replace function public.provider_key_status()
returns table (provider text, has_key boolean, updated_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  return query
  select p.provider, s.id is not null, s.updated_at
  from unnest(array['gemini', 'openai', 'anthropic']) with ordinality as p (provider, ord)
  left join vault.secrets s on s.name = 'provider_key_' || p.provider
  order by p.ord;
end;
$$;

-- Service role only (the agent server). Null when no key is stored.
create or replace function public.get_provider_key(p_provider text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select decrypted_secret from vault.decrypted_secrets where name = 'provider_key_' || p_provider limit 1
$$;

revoke execute on function public.set_provider_key(text, text) from public, anon;
revoke execute on function public.delete_provider_key(text) from public, anon;
revoke execute on function public.provider_key_status() from public, anon;
revoke execute on function public.get_provider_key(text) from public, anon, authenticated;

grant execute on function public.set_provider_key(text, text) to authenticated;
grant execute on function public.delete_provider_key(text) to authenticated;
grant execute on function public.provider_key_status() to authenticated;
grant execute on function public.get_provider_key(text) to service_role;
