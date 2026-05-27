-- ============================================================================
-- HAPPNIN PAYMENT GATEWAY — SQL MIGRATION (Cashfree)
-- Run this in Supabase SQL Editor ONCE if payment columns/tables don't exist yet
-- ============================================================================

-- ============================================================================
-- STEP 1: Add payment columns to bookings table
-- Note: column names use legacy identifiers; the app stores Cashfree IDs here.
-- ============================================================================

ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS payment_status TEXT DEFAULT 'paid'
    CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded')),
  ADD COLUMN IF NOT EXISTS razorpay_order_id   TEXT,
  ADD COLUMN IF NOT EXISTS razorpay_payment_id TEXT,
  ADD COLUMN IF NOT EXISTS razorpay_signature  TEXT;

-- ============================================================================
-- STEP 2: Migrate existing bookings → payment_status = 'paid'
-- ============================================================================

UPDATE bookings
SET payment_status = 'paid'
WHERE payment_status IS NULL OR payment_status = 'pending';

-- ============================================================================
-- STEP 3: Create the payments audit table
-- ============================================================================

CREATE TABLE IF NOT EXISTS payments (
  id                   UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  booking_id           UUID REFERENCES bookings(id) ON DELETE CASCADE,
  user_id              UUID REFERENCES auth.users ON DELETE SET NULL,
  event_id             UUID REFERENCES events(id)  ON DELETE SET NULL,
  razorpay_order_id    TEXT NOT NULL,
  razorpay_payment_id  TEXT,
  amount               INTEGER NOT NULL,
  currency             TEXT DEFAULT 'INR',
  status               TEXT DEFAULT 'pending'
                         CHECK (status IN ('pending', 'paid', 'failed')),
  created_at           TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  verified_at          TIMESTAMP WITH TIME ZONE
);

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own payments" ON payments;
CREATE POLICY "Users can view own payments" ON payments
  FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Organisers can see payments for their events" ON payments;
CREATE POLICY "Organisers can see payments for their events" ON payments
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM events
      WHERE events.id = payments.event_id
        AND events.organiser_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Service role can insert payments" ON payments;
CREATE POLICY "Service role can insert payments" ON payments
  FOR INSERT WITH CHECK (true);

-- ============================================================================
-- STEP 4: Bookings RLS — users only see PAID bookings
-- ============================================================================

DROP POLICY IF EXISTS "Users can view own bookings" ON bookings;
CREATE POLICY "Users can view own bookings" ON bookings
  FOR SELECT USING (
    auth.uid() = user_id
    AND (payment_status = 'paid' OR payment_status IS NULL)
  );

-- ============================================================================
-- STEP 5: Service-role policies for Edge Functions
-- ============================================================================

DROP POLICY IF EXISTS "Service role can insert bookings" ON bookings;
CREATE POLICY "Service role can insert bookings" ON bookings
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Service role can update bookings" ON bookings;
CREATE POLICY "Service role can update bookings" ON bookings
  FOR UPDATE USING (true);

DROP POLICY IF EXISTS "Organisers can view bookings for own events" ON bookings;
CREATE POLICY "Organisers can view bookings for own events" ON bookings
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM events
      WHERE events.id = bookings.event_id
        AND events.organiser_id = auth.uid()
    )
    AND payment_status = 'paid'
  );

-- ============================================================================
-- DONE! Payment schema ready for Cashfree via Supabase Edge Functions.
-- ============================================================================
