-- Public staff profile links (schema only).
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS slug text UNIQUE;
