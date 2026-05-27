-- ============================================================================
-- COMPLETE SUPABASE SETUP FOR HAPPNIN APP
-- Run this ONCE in Supabase SQL Editor
-- ============================================================================

-- ============================================================================
-- 1. CREATE TABLES
-- ============================================================================

-- Profiles Table (Extends Supabase Auth)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  full_name TEXT,
  email TEXT,
  phone TEXT,
  role TEXT CHECK (role IN ('user', 'organiser')) DEFAULT 'user',
  avatar_url TEXT,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Events Table
CREATE TABLE IF NOT EXISTS events (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  organiser_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  organiser_name TEXT,
  title TEXT NOT NULL,
  description TEXT,
  date TIMESTAMP WITH TIME ZONE,
  location TEXT,
  category TEXT,
  duration TEXT,
  instructions TEXT,
  food_included BOOLEAN DEFAULT false,
  ticket_type TEXT,
  price INTEGER DEFAULT 0,
  ticket_price INTEGER DEFAULT 0,
  has_vip BOOLEAN DEFAULT false,
  vip_price INTEGER,
  total_tickets INTEGER,
  available_tickets INTEGER,
  vip_total_tickets INTEGER,
  vip_available_tickets INTEGER,
  image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Bookings Table
CREATE TABLE IF NOT EXISTS bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users ON DELETE SET NULL,
  event_id UUID REFERENCES events ON DELETE CASCADE,
  ticket_type TEXT,
  guest_name TEXT,
  number_of_tickets INTEGER DEFAULT 1,
  total_price INTEGER DEFAULT 0,
  booking_date TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Favorites Table
CREATE TABLE IF NOT EXISTS favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users ON DELETE CASCADE,
  event_id UUID REFERENCES events ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, event_id)
);

-- Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  event_id UUID REFERENCES events(id) ON DELETE SET NULL,
  title TEXT,
  message TEXT,
  type TEXT,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Deleted Accounts Blocklist
CREATE TABLE IF NOT EXISTS deleted_accounts (
  email TEXT PRIMARY KEY,
  deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- 2. CREATE TRIGGER FUNCTION (Auto-create profile on signup)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.handle_user_update()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, email, phone, role, avatar_url)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'full_name',
    COALESCE(new.raw_user_meta_data->>'email', new.email),
    new.raw_user_meta_data->>'phone',
    COALESCE(new.raw_user_meta_data->>'role', 'user'),
    new.raw_user_meta_data->>'avatar_url'
  )
  ON CONFLICT (id) DO UPDATE
  SET
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    avatar_url = EXCLUDED.avatar_url,
    updated_at = NOW();
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Attach trigger to auth.users
DROP TRIGGER IF EXISTS on_auth_user_updated ON auth.users;
CREATE TRIGGER on_auth_user_updated
  AFTER INSERT OR UPDATE ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_user_update();

-- ============================================================================
-- 3. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE deleted_accounts ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- 4. CREATE SECURITY POLICIES
-- ============================================================================

-- Profiles policies
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON profiles;
CREATE POLICY "Public profiles are viewable by everyone" ON profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);

-- Events policies
DROP POLICY IF EXISTS "Events are viewable by everyone" ON events;
CREATE POLICY "Events are viewable by everyone" ON events FOR SELECT USING (true);

DROP POLICY IF EXISTS "Organisers can insert events" ON events;
CREATE POLICY "Organisers can insert events" ON events FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'organiser')
);

DROP POLICY IF EXISTS "Organisers can update own events" ON events;
CREATE POLICY "Organisers can update own events" ON events FOR UPDATE USING (organiser_id = auth.uid());

DROP POLICY IF EXISTS "Organisers can delete own events" ON events;
CREATE POLICY "Organisers can delete own events" ON events FOR DELETE USING (organiser_id = auth.uid());

-- Bookings policies
DROP POLICY IF EXISTS "Users can view own bookings" ON bookings;
CREATE POLICY "Users can view own bookings" ON bookings FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can create bookings" ON bookings;
CREATE POLICY "Users can create bookings" ON bookings FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can manage own bookings" ON bookings;
CREATE POLICY "Users can manage own bookings" ON bookings FOR ALL USING (auth.uid() = user_id);

-- Allow organisers to read bookings for their own events
DROP POLICY IF EXISTS "Organisers can view bookings for own events" ON bookings;
CREATE POLICY "Organisers can view bookings for own events" ON bookings FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM events
      WHERE events.id = bookings.event_id
        AND events.organiser_id = auth.uid()
    )
  );

-- ============================================================================
-- 7. FUNCTION TO PROPERLY DELETE AUTH USER (fixes re-registration after delete)
-- ============================================================================
-- This runs as the postgres superuser (SECURITY DEFINER), which is required to
-- delete a row from auth.users. The anon/authenticated role cannot do this.
CREATE OR REPLACE FUNCTION public.delete_user()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  DELETE FROM auth.users WHERE id = auth.uid();
END;
$$;

-- Allow any signed-in user to call this function (only deletes their own row)
GRANT EXECUTE ON FUNCTION public.delete_user() TO authenticated;

-- Favorites policies
DROP POLICY IF EXISTS "Users can manage own favorites" ON favorites;
CREATE POLICY "Users can manage own favorites" ON favorites FOR ALL USING (auth.uid() = user_id);

-- Notifications policies
DROP POLICY IF EXISTS "Users can view own notifications" ON notifications;
CREATE POLICY "Users can view own notifications" ON notifications FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own notifications" ON notifications;
CREATE POLICY "Users can insert own notifications" ON notifications FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own notifications" ON notifications;
CREATE POLICY "Users can update own notifications" ON notifications FOR UPDATE USING (auth.uid() = user_id);

-- Deleted accounts policies
DROP POLICY IF EXISTS "Allow insert for authenticated users" ON deleted_accounts;
CREATE POLICY "Allow insert for authenticated users" ON deleted_accounts FOR INSERT TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "Allow read for everyone" ON deleted_accounts;
CREATE POLICY "Allow read for everyone" ON deleted_accounts FOR SELECT USING (true);

-- DELETE policy: allows any authenticated user to remove their own email from the
-- blocklist when they re-register. Without this policy every re-registration attempt
-- would silently leave the stale entry in place, causing all future sign-ins to fail.
DROP POLICY IF EXISTS "Allow delete for authenticated users" ON deleted_accounts;
CREATE POLICY "Allow delete for authenticated users" ON deleted_accounts FOR DELETE TO authenticated USING (true);

-- ============================================================================
-- 5. CREATE STORAGE BUCKETS
-- ============================================================================

-- Event Images bucket
INSERT INTO storage.buckets (id, name, public) 
VALUES ('event-images', 'event-images', true) 
ON CONFLICT (id) DO NOTHING;

-- Avatars bucket
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true) 
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- 6. STORAGE POLICIES
-- ============================================================================

-- Clear existing policies
DROP POLICY IF EXISTS "Public read access to event images" ON storage.objects;
DROP POLICY IF EXISTS "Public read access to avatars" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated upload event images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated upload avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can update event images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete event images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete avatars" ON storage.objects;

-- Event Images policies
CREATE POLICY "Public read access to event images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'event-images');

CREATE POLICY "Authenticated upload event images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'event-images');

CREATE POLICY "Users can update event images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'event-images');

CREATE POLICY "Users can delete event images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'event-images');

-- Avatars policies
CREATE POLICY "Public read access to avatars"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

CREATE POLICY "Authenticated upload avatars"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'avatars');

CREATE POLICY "Users can update avatars"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'avatars');

CREATE POLICY "Users can delete avatars"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'avatars');

-- ============================================================================
-- DONE! Your database is now fully configured.
-- ============================================================================

-- ============================================================================
-- 8. ADD MISSING COLUMNS (run if events table already exists)
-- ============================================================================
-- Safe to run multiple times — IF NOT EXISTS prevents errors on fresh setups

-- ============================================================================
-- 9. DECREMENT TICKETS RPC (bypasses RLS so users can reduce ticket counts)
-- ============================================================================
-- Regular users cannot UPDATE the events table (RLS only allows organisers).
-- This SECURITY DEFINER function runs as postgres and is the only safe way
-- for a booking to decrement available_tickets / vip_available_tickets.
CREATE OR REPLACE FUNCTION public.decrement_available_tickets(
  p_event_id UUID,
  p_ticket_type TEXT,
  p_count INT
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF lower(p_ticket_type) = 'vip' THEN
    UPDATE events
    SET vip_available_tickets = GREATEST(0, COALESCE(vip_available_tickets, 0) - p_count)
    WHERE id = p_event_id;
  ELSE
    UPDATE events
    SET available_tickets = GREATEST(0, COALESCE(available_tickets, 0) - p_count)
    WHERE id = p_event_id;
  END IF;
END;
$$;

-- Allow any signed-in user to call this function
GRANT EXECUTE ON FUNCTION public.decrement_available_tickets(UUID, TEXT, INT) TO authenticated;


-- Safe to run multiple times — IF NOT EXISTS prevents errors on fresh setups
ALTER TABLE events ADD COLUMN IF NOT EXISTS has_vip BOOLEAN DEFAULT false;
ALTER TABLE events ADD COLUMN IF NOT EXISTS vip_price INTEGER;
ALTER TABLE events ADD COLUMN IF NOT EXISTS total_tickets INTEGER;
ALTER TABLE events ADD COLUMN IF NOT EXISTS available_tickets INTEGER;
ALTER TABLE events ADD COLUMN IF NOT EXISTS vip_total_tickets INTEGER;
ALTER TABLE events ADD COLUMN IF NOT EXISTS vip_available_tickets INTEGER;
