-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.alert_prefs (
  user_id bigint NOT NULL,
  usd_threshold numeric,
  eur_threshold numeric,
  uf_threshold numeric,
  pct_threshold numeric,
  quiet_start time without time zone,
  quiet_end time without time zone,
  tz text DEFAULT 'America/Santiago'::text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT alert_prefs_pkey PRIMARY KEY (user_id),
  CONSTRAINT alert_prefs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id)
);
CREATE TABLE public.category (
  id integer NOT NULL DEFAULT nextval('category_id_seq'::regclass),
  name character varying NOT NULL UNIQUE,
  CONSTRAINT category_pkey PRIMARY KEY (id)
);
CREATE TABLE public.chat_message (
  id bigint NOT NULL DEFAULT nextval('chat_message_id_seq'::regclass),
  user_id bigint,
  sender character varying NOT NULL CHECK (sender::text = ANY (ARRAY['user'::character varying, 'bot'::character varying]::text[])),
  message text NOT NULL,
  timestamp timestamp with time zone DEFAULT now(),
  CONSTRAINT chat_message_pkey PRIMARY KEY (id),
  CONSTRAINT chat_message_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id)
);
CREATE TABLE public.finance_news (
  id bigint NOT NULL DEFAULT nextval('finance_news_id_seq'::regclass),
  created_at timestamp with time zone DEFAULT now(),
  title text NOT NULL,
  url text NOT NULL UNIQUE,
  source text,
  published_at timestamp with time zone,
  CONSTRAINT finance_news_pkey PRIMARY KEY (id)
);
CREATE TABLE public.financial_goal (
  id bigint NOT NULL DEFAULT nextval('financial_goal_id_seq'::regclass),
  user_id bigint,
  title character varying NOT NULL,
  description text,
  target_amount numeric NOT NULL,
  current_amount numeric NOT NULL DEFAULT 0,
  deadline date,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT financial_goal_pkey PRIMARY KEY (id),
  CONSTRAINT financial_goal_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id)
);
CREATE TABLE public.fx_snapshot (
  id bigint NOT NULL DEFAULT nextval('fx_snapshot_id_seq'::regclass),
  base text NOT NULL DEFAULT 'CLP'::text,
  usd numeric NOT NULL,
  eur numeric NOT NULL,
  uf numeric NOT NULL,
  taken_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT fx_snapshot_pkey PRIMARY KEY (id)
);
CREATE TABLE public.goal_contribution (
  id bigint NOT NULL DEFAULT nextval('goal_contribution_id_seq'::regclass),
  goal_id bigint,
  amount numeric NOT NULL,
  note text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT goal_contribution_pkey PRIMARY KEY (id),
  CONSTRAINT goal_contribution_goal_id_fkey FOREIGN KEY (goal_id) REFERENCES public.financial_goal(id)
);
CREATE TABLE public.market_snapshot (
  id bigint NOT NULL DEFAULT nextval('market_snapshot_id_seq'::regclass),
  created_at timestamp with time zone DEFAULT now(),
  usd numeric NOT NULL,
  eur numeric NOT NULL,
  uf numeric NOT NULL,
  source text DEFAULT 'mindicador.cl'::text,
  CONSTRAINT market_snapshot_pkey PRIMARY KEY (id)
);
CREATE TABLE public.news_seen (
  article_id text NOT NULL,
  title text,
  url text NOT NULL,
  source text,
  published_at timestamp with time zone,
  first_seen timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT news_seen_pkey PRIMARY KEY (article_id)
);
CREATE TABLE public.news_state (
  id smallint NOT NULL DEFAULT 1 CHECK (id = 1),
  last_article_id text,
  last_article_at timestamp with time zone,
  last_usd numeric,
  last_eur numeric,
  last_uf numeric,
  last_fx_at timestamp with time zone,
  CONSTRAINT news_state_pkey PRIMARY KEY (id)
);
CREATE TABLE public.push_token (
  id bigint NOT NULL DEFAULT nextval('push_token_id_seq'::regclass),
  user_id integer NOT NULL,
  token text NOT NULL UNIQUE,
  platform text CHECK (platform = ANY (ARRAY['ios'::text, 'android'::text, 'web'::text])),
  last_seen timestamp with time zone DEFAULT now(),
  active boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT push_token_pkey PRIMARY KEY (id),
  CONSTRAINT push_token_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id)
);
CREATE TABLE public.recommendation (
  id bigint NOT NULL DEFAULT nextval('recommendation_id_seq'::regclass),
  user_id bigint,
  text text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  seen boolean DEFAULT false,
  CONSTRAINT recommendation_pkey PRIMARY KEY (id),
  CONSTRAINT recommendation_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id)
);
CREATE TABLE public.transaction (
  id bigint NOT NULL DEFAULT nextval('transaction_id_seq'::regclass),
  user_id bigint,
  amount numeric NOT NULL,
  type character varying NOT NULL CHECK (type::text = ANY (ARRAY['income'::character varying, 'expense'::character varying]::text[])),
  category_id integer,
  description text,
  occurred_at date NOT NULL DEFAULT (timezone('America/Santiago'::text, now()))::date,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT transaction_pkey PRIMARY KEY (id),
  CONSTRAINT transaction_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.user_profile(id),
  CONSTRAINT transaction_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.category(id)
);
CREATE TABLE public.user_profile (
  id bigint NOT NULL DEFAULT nextval('user_profile_id_seq'::regclass),
  id_supabase uuid UNIQUE,
  name character varying NOT NULL,
  email character varying NOT NULL UNIQUE,
  age_range character varying,
  finance_goal text,
  monthly_income numeric,
  experience character varying CHECK (experience::text = ANY (ARRAY['beginner'::character varying, 'intermediate'::character varying, 'advanced'::character varying]::text[])),
  created_at timestamp with time zone DEFAULT now(),
  current_situation text,
  fecnac date,
  CONSTRAINT user_profile_pkey PRIMARY KEY (id)
);