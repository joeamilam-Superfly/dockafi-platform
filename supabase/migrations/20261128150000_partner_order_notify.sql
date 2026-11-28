-- Partner checkout notifications.
-- Adds an operator-only draft kind and stops a retried payment from
-- inserting a second orders_queue row or a second end user.
-- Existing rows are not updated.
-- The Orders screen labels a partner_order draft by its kind.

alter table public.email_drafts drop constraint if exists email_drafts_kind_check;

alter table public.email_drafts add constraint email_drafts_kind_check
  check (kind = any (array[
    'welcome'::text,
    'password_reset'::text,
    'tello_change'::text,
    'warning'::text,
    'auto_cancel'::text,
    'customer_notice'::text,
    'partner_order'::text
  ]));

create unique index if not exists orders_queue_stripe_ref_key
  on public.orders_queue (stripe_ref)
  where stripe_ref is not null and btrim(stripe_ref) <> '';

create unique index if not exists end_users_email_normalized_key
  on public.end_users (email_normalized);
