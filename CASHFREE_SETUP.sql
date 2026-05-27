-- ============================================================================
-- CASHFREE PAYMENT INTEGRATION — HappnIn
-- ============================================================================
-- No schema changes needed if PAYMENTS_SETUP.sql was already run.
-- Deploy Edge Functions:
--   supabase functions deploy create-cashfree-order
--   supabase functions deploy verify-cashfree-payment
--
-- Set secrets:
--   supabase secrets set CASHFREE_CLIENT_ID=xxx CASHFREE_CLIENT_SECRET=xxx CASHFREE_ENV=sandbox

SELECT 'Cashfree is configured — no additional SQL required.' AS status;
