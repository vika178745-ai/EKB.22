-- Run in Supabase SQL Editor. Server-side Netlify Functions use the service-role key.
create extension if not exists pgcrypto;
create table if not exists public.users (
 id uuid primary key default gen_random_uuid(), nick text not null unique, password_hash text not null,
 role text not null default 'user' check(role in ('user','faction','leader','moderator','admin')),
 avatar_url text, bio text default '', created_at timestamptz not null default now()
);
create table if not exists public.sections (
 id uuid primary key default gen_random_uuid(), title text not null, slug text not null unique,
 description text default '', icon text default '📁', sort_order int default 0, created_at timestamptz default now()
);
create table if not exists public.topics (
 id uuid primary key default gen_random_uuid(), section_id uuid not null references sections(id), author_id uuid not null references users(id),
 title text not null, status text not null default 'open', pinned boolean default false, closed boolean default false,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.posts (
 id uuid primary key default gen_random_uuid(), topic_id uuid not null references topics(id) on delete cascade,
 author_id uuid not null references users(id), content text not null, created_at timestamptz not null default now()
);
create table if not exists public.attachments (
 id uuid primary key default gen_random_uuid(), topic_id uuid references topics(id) on delete cascade,
 post_id uuid references posts(id) on delete cascade, uploaded_by uuid references users(id),
 file_name text not null, mime text not null, size bigint, url text not null, created_at timestamptz default now()
);
create table if not exists public.applications (
 id uuid primary key default gen_random_uuid(), user_id uuid references users(id), type text not null,
 title text not null, content text not null, status text not null default 'pending', attachments jsonb default '[]'::jsonb,
 reviewer_id uuid references users(id), review_note text default '', created_at timestamptz default now()
);
create table if not exists public.audit_logs (
 id uuid primary key default gen_random_uuid(), event_type text not null, actor_id uuid references users(id), actor_nick text,
 details jsonb default '{}'::jsonb, created_at timestamptz not null default now()
);
insert into sections(title,slug,description,icon,sort_order) values
('Информация и новости','news','Новости, правила, объявления и FAQ','📢',1),
('Государственные структуры','state','МВД, МЧС, СМП, Росгвардия, ВС и ФСИН','🚔',2),
('Криминальные структуры','crime','ОПГ, банды, регистрации и RP-биографии','🕶️',3),
('Role Play','roleplay','Биографии, RP-ситуации, организации и гайды','📖',4),
('Общение и поддержка','support','Оффтоп, помощь, баги и предложения','💬',5),
('Администрация','admin','Жалобы на администрацию, апелляции и набор в стафф','⚖️',6)
on conflict(slug) do nothing;
-- Private storage bucket, files accessed through public URLs for forum attachments (set size limit and MIME allowlist in dashboard).
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('forum-uploads','forum-uploads',true,15728640,array['image/jpeg','image/png','image/gif','image/webp','video/mp4','video/webm','application/pdf','application/zip','text/plain']) on conflict(id) do update set public=true,file_size_limit=15728640;
-- Lock down direct database access; service-role backend bypasses RLS.
alter table users enable row level security; alter table sections enable row level security; alter table topics enable row level security; alter table posts enable row level security; alter table attachments enable row level security; alter table applications enable row level security; alter table audit_logs enable row level security;
