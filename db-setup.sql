create table news (
  id uuid not null default gen_random_uuid(),
  title text not null,
  image_url text null,
  description text null,
  timestamp timestamp with time zone null default (now() AT TIME ZONE 'utc'::text),
  link text not null,
  category text not null,
  specific_category text null,
  created_at timestamp with time zone not null default now(),
  constraint news_pkey primary key (id),
  constraint news_link_key unique (link)
) TABLESPACE pg_default;

create index IF not exists idx_news_category on public.news using btree (category) TABLESPACE pg_default;

create index IF not exists idx_news_specific_category on public.news using btree (specific_category) TABLESPACE pg_default;

create index IF not exists idx_news_timestamp on public.news using btree ("timestamp" desc) TABLESPACE pg_default;