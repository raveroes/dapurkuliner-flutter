-- Skema Database Dapur Kuliner untuk Supabase SQL Editor

-- 1. Tabel app_users
CREATE TABLE IF NOT EXISTS public.app_users (
  id text PRIMARY KEY,
  name text,
  email text UNIQUE NOT NULL,
  password text NOT NULL,
  role text DEFAULT 'user',
  avatar_url text DEFAULT '',
  avatar_path text DEFAULT '',
  favorite_categories jsonb DEFAULT '[]'::jsonb,
  saved_menu_ids jsonb DEFAULT '[]'::jsonb,
  enable_new_restaurant_notif boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Seed Admin Default
INSERT INTO public.app_users (id, name, email, password, role)
VALUES ('admin_1', 'Admin Dapur Kuliner', 'admin@polimedia.ac.id', 'admin123', 'admin')
ON CONFLICT DO NOTHING;

-- 2. Tabel umkm_partners
CREATE TABLE IF NOT EXISTS public.umkm_partners (
  id text PRIMARY KEY,
  name text NOT NULL,
  whatsapp_number text DEFAULT '',
  address text DEFAULT '',
  location text DEFAULT '',
  rating numeric DEFAULT 5.0,
  open_hours text DEFAULT '',
  badge text DEFAULT '',
  highlight text DEFAULT '',
  menu_price_info text DEFAULT '',
  category text DEFAULT '',
  distance text DEFAULT '',
  image_url text DEFAULT '',
  detail_description text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- 3. Tabel menu_items
CREATE TABLE IF NOT EXISTS public.menu_items (
  id text PRIMARY KEY,
  code text,
  name text NOT NULL,
  category text NOT NULL,
  restaurant_name text NOT NULL,
  price numeric NOT NULL,
  image_url text DEFAULT '',
  description text DEFAULT '',
  is_available boolean DEFAULT true,
  is_published boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- 4. Tabel menu_reviews
CREATE TABLE IF NOT EXISTS public.menu_reviews (
  id text PRIMARY KEY,
  menu_id text NOT NULL,
  user_email text NOT NULL,
  user_name text NOT NULL,
  rating int NOT NULL,
  comment text DEFAULT '',
  created_at timestamptz DEFAULT now(),
  UNIQUE (menu_id, user_email)
);

-- Aktifkan Row Level Security (RLS)
ALTER TABLE public.app_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.umkm_partners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_reviews ENABLE ROW LEVEL SECURITY;

-- Policy akses penuh untuk anon dan authenticated (hindari error 403)
DROP POLICY IF EXISTS "Allow full access app_users" ON public.app_users;
CREATE POLICY "Allow full access app_users"
  ON public.app_users
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow full access umkm_partners" ON public.umkm_partners;
CREATE POLICY "Allow full access umkm_partners"
  ON public.umkm_partners
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow full access menu_items" ON public.menu_items;
CREATE POLICY "Allow full access menu_items"
  ON public.menu_items
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow full access menu_reviews" ON public.menu_reviews;
CREATE POLICY "Allow full access menu_reviews"
  ON public.menu_reviews
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);


GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.app_users TO anon, authenticated;
GRANT ALL ON TABLE public.umkm_partners TO anon, authenticated;
GRANT ALL ON TABLE public.menu_items TO anon, authenticated;
GRANT ALL ON TABLE public.menu_reviews TO anon, authenticated;

-- 5. Setup Supabase Storage Bucket & Policies (dapur-kuliner-images)
INSERT INTO storage.buckets (id, name, public)
VALUES ('dapur-kuliner-images', 'dapur-kuliner-images', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public read dapur-kuliner-images" ON storage.objects;
CREATE POLICY "Public read dapur-kuliner-images"
  ON storage.objects
  FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'dapur-kuliner-images');

DROP POLICY IF EXISTS "Allow upload dapur-kuliner-images" ON storage.objects;
CREATE POLICY "Allow upload dapur-kuliner-images"
  ON storage.objects
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (bucket_id = 'dapur-kuliner-images');

DROP POLICY IF EXISTS "Allow update dapur-kuliner-images" ON storage.objects;
CREATE POLICY "Allow update dapur-kuliner-images"
  ON storage.objects
  FOR UPDATE
  TO anon, authenticated
  USING (bucket_id = 'dapur-kuliner-images')
  WITH CHECK (bucket_id = 'dapur-kuliner-images');

DROP POLICY IF EXISTS "Allow delete dapur-kuliner-images" ON storage.objects;
CREATE POLICY "Allow delete dapur-kuliner-images"
  ON storage.objects
  FOR DELETE
  TO anon, authenticated
  USING (bucket_id = 'dapur-kuliner-images');

-- Enable Realtime replication for menu_items and menu_reviews
ALTER TABLE public.menu_items REPLICA IDENTITY FULL;
ALTER TABLE public.menu_reviews REPLICA IDENTITY FULL;
ALTER PUBLICATION supabase_realtime ADD TABLE public.menu_items;
ALTER PUBLICATION supabase_realtime ADD TABLE public.menu_reviews;
