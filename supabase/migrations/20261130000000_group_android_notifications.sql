alter table public.devices add column grouped_notifications boolean not null default false;

drop function public.claim_notifications();
create function public.claim_notifications()
returns table(id uuid, notice_id uuid, device_id text, attempts integer, title text, url text, fcm_token text, grouped_notifications boolean)
language sql security definer set search_path = public as $$
  with candidates as (
    select o.id from notification_outbox o
    join devices d on d.device_id = o.device_id and d.active
    join notices n on n.id = o.notice_id
    join notification_preferences p on p.device_id = d.device_id and p.board_code = n.board_code and p.enabled
    where o.status = 'pending' and o.attempts < 3 and o.next_attempt_at <= now()
    order by o.created_at limit 1 for update of o skip locked
  ), claimed as (
    update notification_outbox o set status = 'sending', attempts = o.attempts + 1
    from candidates c where o.id = c.id returning o.*
  )
  select c.id, c.notice_id, c.device_id, c.attempts, n.title, n.url, d.fcm_token, d.grouped_notifications
    from claimed c join notices n on n.id = c.notice_id join devices d on d.device_id = c.device_id;
$$;
revoke all on function public.claim_notifications() from public, anon, authenticated;
grant execute on function public.claim_notifications() to service_role;
