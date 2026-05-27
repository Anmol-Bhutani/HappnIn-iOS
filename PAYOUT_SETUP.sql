-- ============================================================================
-- HAPPNIN — ORGANISER PAYOUT SYSTEM (Supabase-only admin)
-- Run ONCE in Supabase SQL Editor:
--   https://supabase.com/dashboard/project/hnddgwnbjtatmzkihhft/sql/new
-- ============================================================================
-- Organisers: Request Payout in the app (amount calculated server-side).
-- You (platform owner): Approve / reject / mark paid in Supabase Table Editor.
-- ============================================================================

-- Platform commission % (edit here if you change your fee)
-- Stored on each request row for audit history.

-- ============================================================================
-- 1. BANK DETAILS (one row per organiser)
-- ============================================================================

CREATE TABLE IF NOT EXISTS organiser_bank_details (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organiser_id        UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
  account_holder_name TEXT NOT NULL,
  bank_name           TEXT NOT NULL,
  account_number      TEXT NOT NULL,
  ifsc_code           TEXT NOT NULL,
  upi_id              TEXT,
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE organiser_bank_details ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Organisers manage own bank details" ON organiser_bank_details;
CREATE POLICY "Organisers manage own bank details" ON organiser_bank_details
  FOR ALL
  USING (auth.uid() = organiser_id)
  WITH CHECK (auth.uid() = organiser_id);

-- ============================================================================
-- 2. PAYOUT REQUESTS
-- ============================================================================

CREATE TABLE IF NOT EXISTS payout_requests (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_ref         TEXT NOT NULL UNIQUE,
  organiser_id        UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  gross_amount        INTEGER NOT NULL CHECK (gross_amount > 0),
  commission_percent  NUMERIC(5,2) NOT NULL DEFAULT 10,
  commission_amount   INTEGER NOT NULL CHECK (commission_amount >= 0),
  net_amount          INTEGER NOT NULL CHECK (net_amount > 0),
  status              TEXT NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'approved', 'rejected', 'paid')),
  event_breakdown     JSONB NOT NULL DEFAULT '[]'::jsonb,
  bank_snapshot       JSONB NOT NULL DEFAULT '{}'::jsonb,
  admin_note          TEXT,
  utr_reference       TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reviewed_at         TIMESTAMPTZ,
  paid_at             TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_payout_requests_organiser ON payout_requests(organiser_id);
CREATE INDEX IF NOT EXISTS idx_payout_requests_status   ON payout_requests(status);

ALTER TABLE payout_requests ENABLE ROW LEVEL SECURITY;

-- Organisers can READ their own requests only (cannot edit amounts/status)
DROP POLICY IF EXISTS "Organisers view own payout requests" ON payout_requests;
CREATE POLICY "Organisers view own payout requests" ON payout_requests
  FOR SELECT USING (auth.uid() = organiser_id);

-- Inserts only via SECURITY DEFINER RPC (submit_payout_request)
-- Updates done by you in Supabase Dashboard (uses service role — bypasses RLS)

-- ============================================================================
-- 3. HELPER: organiser gross earnings from paid bookings
-- ============================================================================

CREATE OR REPLACE FUNCTION public.organiser_gross_earnings(p_organiser_id UUID)
RETURNS INTEGER
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(SUM(b.total_price), 0)::INTEGER
  FROM bookings b
  INNER JOIN events e ON e.id = b.event_id
  WHERE e.organiser_id = p_organiser_id
    AND (b.payment_status = 'paid' OR b.payment_status IS NULL);
$$;

-- Gross already locked in pending/approved/paid requests
CREATE OR REPLACE FUNCTION public.organiser_settled_gross(p_organiser_id UUID)
RETURNS INTEGER
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(SUM(gross_amount), 0)::INTEGER
  FROM payout_requests
  WHERE organiser_id = p_organiser_id
    AND status IN ('pending', 'approved', 'paid');
$$;

-- Per-event breakdown JSON
CREATE OR REPLACE FUNCTION public.organiser_event_breakdown(p_organiser_id UUID)
RETURNS JSONB
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(
    jsonb_agg(
      jsonb_build_object(
        'event_id', e.id,
        'event_title', e.title,
        'tickets_sold', agg.tickets_sold,
        'revenue', agg.revenue
      )
      ORDER BY e.title
    ),
    '[]'::jsonb
  )
  FROM (
    SELECT b.event_id,
           SUM(b.number_of_tickets)::INTEGER AS tickets_sold,
           SUM(b.total_price)::INTEGER AS revenue
    FROM bookings b
    INNER JOIN events e2 ON e2.id = b.event_id
    WHERE e2.organiser_id = p_organiser_id
      AND (b.payment_status = 'paid' OR b.payment_status IS NULL)
    GROUP BY b.event_id
  ) agg
  INNER JOIN events e ON e.id = agg.event_id;
$$;

-- ============================================================================
-- 4. RPC: Preview (read-only summary for organiser app)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_payout_preview(p_commission_percent NUMERIC DEFAULT 10)
RETURNS JSON
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_role TEXT;
  v_total_gross INTEGER;
  v_settled_gross INTEGER;
  v_available_gross INTEGER;
  v_commission INTEGER;
  v_net INTEGER;
  v_has_bank BOOLEAN;
  v_pending BOOLEAN;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT role INTO v_role FROM profiles WHERE id = v_uid;
  IF v_role IS DISTINCT FROM 'organiser' THEN
    RAISE EXCEPTION 'Only organisers can request payouts';
  END IF;

  v_total_gross   := organiser_gross_earnings(v_uid);
  v_settled_gross := organiser_settled_gross(v_uid);
  v_available_gross := GREATEST(v_total_gross - v_settled_gross, 0);

  v_commission := FLOOR(v_available_gross * p_commission_percent / 100.0)::INTEGER;
  v_net := v_available_gross - v_commission;

  SELECT EXISTS(SELECT 1 FROM organiser_bank_details WHERE organiser_id = v_uid)
    INTO v_has_bank;

  SELECT EXISTS(
    SELECT 1 FROM payout_requests
    WHERE organiser_id = v_uid AND status = 'pending'
  ) INTO v_pending;

  RETURN json_build_object(
    'total_gross_earnings', v_total_gross,
    'already_requested_gross', v_settled_gross,
    'available_gross', v_available_gross,
    'commission_percent', p_commission_percent,
    'commission_amount', v_commission,
    'net_amount', v_net,
    'has_bank_details', v_has_bank,
    'has_pending_request', v_pending,
    'can_submit', (v_net > 0 AND v_has_bank AND NOT v_pending),
    'event_breakdown', organiser_event_breakdown(v_uid)
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_payout_preview(NUMERIC) TO authenticated;

-- ============================================================================
-- 5. RPC: Submit payout request (server locks amount — organiser cannot fake it)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.submit_payout_request(p_commission_percent NUMERIC DEFAULT 10)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_role TEXT;
  v_preview JSON;
  v_available_gross INTEGER;
  v_commission INTEGER;
  v_net INTEGER;
  v_breakdown JSONB;
  v_bank RECORD;
  v_ref TEXT;
  v_request_id UUID;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT role INTO v_role FROM profiles WHERE id = v_uid;
  IF v_role IS DISTINCT FROM 'organiser' THEN
    RAISE EXCEPTION 'Only organisers can request payouts';
  END IF;

  IF EXISTS(
    SELECT 1 FROM payout_requests
    WHERE organiser_id = v_uid AND status = 'pending'
  ) THEN
    RAISE EXCEPTION 'You already have a pending payout request. Wait for platform review.';
  END IF;

  SELECT * INTO v_bank FROM organiser_bank_details WHERE organiser_id = v_uid;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Add your bank details before requesting a payout.';
  END IF;

  v_preview := get_payout_preview(p_commission_percent);
  v_available_gross := (v_preview->>'available_gross')::INTEGER;
  v_commission      := (v_preview->>'commission_amount')::INTEGER;
  v_net             := (v_preview->>'net_amount')::INTEGER;
  v_breakdown       := (v_preview->>'event_breakdown')::JSONB;

  IF v_net IS NULL OR v_net < 1 THEN
    RAISE EXCEPTION 'No payout amount available. Minimum is ₹1.';
  END IF;

  v_ref := 'PAY-HAP-' || to_char(NOW() AT TIME ZONE 'Asia/Kolkata', 'YYYYMMDD')
           || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  INSERT INTO payout_requests (
    request_ref, organiser_id, gross_amount, commission_percent,
    commission_amount, net_amount, status, event_breakdown, bank_snapshot
  ) VALUES (
    v_ref, v_uid, v_available_gross, p_commission_percent,
    v_commission, v_net, 'pending', v_breakdown,
    jsonb_build_object(
      'account_holder_name', v_bank.account_holder_name,
      'bank_name', v_bank.bank_name,
      'account_number', v_bank.account_number,
      'ifsc_code', v_bank.ifsc_code,
      'upi_id', v_bank.upi_id
    )
  )
  RETURNING id INTO v_request_id;

  RETURN json_build_object(
    'success', true,
    'request_id', v_request_id,
    'request_ref', v_ref,
    'gross_amount', v_available_gross,
    'commission_amount', v_commission,
    'net_amount', v_net,
    'status', 'pending'
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.submit_payout_request(NUMERIC) TO authenticated;

-- ============================================================================
-- 6. NOTIFY ORGANISER when you change status in Supabase Table Editor
-- ============================================================================

CREATE OR REPLACE FUNCTION public.notify_payout_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    IF NEW.status = 'paid' THEN
      INSERT INTO notifications (user_id, title, message, type)
      VALUES (
        NEW.organiser_id,
        'Payout Completed',
        'Your payout ' || NEW.request_ref || ' of ₹' || NEW.net_amount
          || ' has been sent.'
          || COALESCE(' UTR: ' || NEW.utr_reference, ''),
        'payout_paid'
      );
    ELSIF NEW.status = 'rejected' THEN
      INSERT INTO notifications (user_id, title, message, type)
      VALUES (
        NEW.organiser_id,
        'Payout Request Declined',
        'Your payout request ' || NEW.request_ref || ' was declined.'
          || COALESCE(' Reason: ' || NEW.admin_note, ' Contact HappnIn support.'),
        'payout_rejected'
      );
    ELSIF NEW.status = 'approved' THEN
      INSERT INTO notifications (user_id, title, message, type)
      VALUES (
        NEW.organiser_id,
        'Payout Approved',
        'Your payout request ' || NEW.request_ref || ' for ₹' || NEW.net_amount
          || ' has been approved. Payment will be sent shortly.',
        'payout_approved'
      );
    END IF;
    NEW.updated_at := NOW();
    IF NEW.status IN ('approved', 'rejected') AND NEW.reviewed_at IS NULL THEN
      NEW.reviewed_at := NOW();
    END IF;
    IF NEW.status = 'paid' AND NEW.paid_at IS NULL THEN
      NEW.paid_at := NOW();
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_payout_status_notify ON payout_requests;
CREATE TRIGGER trg_payout_status_notify
  BEFORE UPDATE ON payout_requests
  FOR EACH ROW
  EXECUTE FUNCTION public.notify_payout_status_change();

-- ============================================================================
-- 7. ADMIN VIEW — run this query anytime to see pending requests
-- ============================================================================
-- SELECT
--   pr.request_ref,
--   pr.status,
--   pr.net_amount,
--   pr.gross_amount,
--   pr.commission_amount,
--   p.full_name,
--   p.email,
--   p.phone,
--   pr.bank_snapshot,
--   pr.event_breakdown,
--   pr.created_at
-- FROM payout_requests pr
-- JOIN profiles p ON p.id = pr.organiser_id
-- ORDER BY pr.created_at DESC;

SELECT 'Payout system ready. Open Table Editor → payout_requests to manage requests.' AS result;
