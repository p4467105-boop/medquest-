-- MedQuest Pro initial Supabase schema (review and run in a new project)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  category text not null check (category in ('preclinical','para-clinical','clinical','other')),
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  unique(subject_id, name)
);

create table if not exists public.topics (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  unique(chapter_id, name)
);

create table if not exists public.source_documents (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  file_name text not null,
  storage_path text not null,
  mime_type text not null default 'application/pdf',
  page_count integer,
  status text not null default 'uploaded' check (status in ('uploaded','extracting','needs_review','published','failed')),
  extracted_text text,
  created_at timestamptz not null default now()
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  topic_id uuid references public.topics(id) on delete set null,
  source_document_id uuid references public.source_documents(id) on delete set null,
  source_page integer,
  source_question_number text,
  question_text text not null,
  question_type text not null default 'single_best_answer' check (question_type in ('single_best_answer','multiple_response','image_based','clinical_scenario','matching')),
  difficulty text not null default 'medium' check (difficulty in ('easy','medium','hard')),
  explanation text,
  status text not null default 'draft' check (status in ('draft','needs_review','verified','published','archived')),
  exact_source_preserved boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.question_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  option_label text,
  option_text text not null,
  sort_order integer not null,
  is_correct boolean not null default false,
  unique(question_id, sort_order)
);

create table if not exists public.question_assets (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  storage_path text not null,
  alt_text text,
  sort_order integer not null default 0
);

create table if not exists public.attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  selected_option_ids uuid[] not null default '{}',
  is_correct boolean,
  mode text not null check (mode in ('practice','exam','revision')),
  attempted_at timestamptz not null default now()
);

create table if not exists public.bookmarks (
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, question_id)
);

create table if not exists public.exam_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Mock examination',
  status text not null default 'in_progress' check (status in ('in_progress','submitted','timed_out')),
  total_questions integer not null default 0,
  correct_count integer,
  score_percent numeric(5,2),
  started_at timestamptz not null default now(),
  submitted_at timestamptz
);

-- Enable RLS on user-owned records. Production policies should be reviewed
-- alongside Storage bucket policies and any privileged import service.
alter table public.profiles enable row level security;
alter table public.source_documents enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;
alter table public.bookmarks enable row level security;
alter table public.exam_sessions enable row level security;

create policy "profile owner access" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "document owner access" on public.source_documents for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "question owner or published read" on public.questions for select using (status = 'published' or auth.uid() = owner_id);
create policy "question owner manage" on public.questions for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "attempt owner access" on public.attempts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "bookmark owner access" on public.bookmarks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "exam owner access" on public.exam_sessions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
