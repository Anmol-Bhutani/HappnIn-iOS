# Cashfree Payments — Setup Guide for HappnIn

Follow these steps **in order** to get payments working in your app.

---

## PART A — What YOU need to do (Cashfree Dashboard)

### Step 1: Create a Cashfree account

1. Go to [https://www.cashfree.com](https://www.cashfree.com)
2. Click **Sign Up** → create a merchant account
3. Complete email verification

### Step 2: Get Sandbox (Test) API keys

1. Log in to [Cashfree Merchant Dashboard](https://merchant.cashfree.com)
2. Make sure **Test/Sandbox** mode is ON (toggle at bottom-left)
3. Go to **Developers → API Keys** (or **Payment Gateway → Developers**)
4. Copy these two values:
   - **App ID** (Client ID) — e.g. `TEST1234567890abcdef`
   - **Secret Key** (Client Secret) — shown once, save it safely

> Keep Secret Key private. It must NEVER go in the iOS app — only in Supabase secrets.

### Step 3: Test a sandbox payment in dashboard (optional)

1. In dashboard, use **Payment Gateway → Orders** to confirm sandbox is active
2. You can create a test order manually to verify keys work

### Step 4: Apply for Live mode (when ready for real money)

1. Complete **Account Activation** in Cashfree dashboard:
   - PAN card
   - Bank account (your name)
   - Aadhaar verification
   - App/website URL + Privacy Policy + Refund Policy
2. GST is **not always required** for individuals/small sellers
3. After approval, switch to **Production** keys and set `CASHFREE_ENV=production`

---

## PART B — What YOU need to do (Supabase)

### Step 5: Set Supabase secrets

Open terminal in your project folder and run (replace with your real sandbox keys):

```bash
supabase secrets set \
  CASHFREE_CLIENT_ID="YOUR_SANDBOX_APP_ID" \
  CASHFREE_CLIENT_SECRET="YOUR_SANDBOX_SECRET_KEY" \
  CASHFREE_ENV="sandbox"
```

For live mode later:

```bash
supabase secrets set \
  CASHFREE_CLIENT_ID="YOUR_LIVE_APP_ID" \
  CASHFREE_CLIENT_SECRET="YOUR_LIVE_SECRET_KEY" \
  CASHFREE_ENV="production"
```

### Step 6: Deploy Edge Functions

```bash
supabase functions deploy create-cashfree-order
supabase functions deploy verify-cashfree-payment
```

### Step 7: Run database SQL (if not already done)

If you already ran `PAYMENTS_SETUP.sql`, **no new SQL is required**.

If you never ran it, run `PAYMENTS_SETUP.sql` first (creates payment columns and audit table).

---

## PART C — What was changed in the iOS app (already done)

| File | Change |
|---|---|
| `PaymentService.swift` | Calls `create-cashfree-order` + `verify-cashfree-payment` |
| `TicketBookingViewController.swift` | Cashfree iOS SDK checkout |
| `Info.plist` | UPI app URL schemes for Cashfree |
| `HappnIn.xcodeproj` | CashfreePG SDK (replaces old payment SDK) |
| Edge Functions | New `create-cashfree-order`, `verify-cashfree-payment` |

---

## PART D — Xcode setup (one-time)

1. Open `HappnIn.xcodeproj` in Xcode
2. Xcode should auto-resolve the **CashfreePG** Swift package from:
   `https://github.com/cashfree/core-ios-sdk.git`
3. If package fails to resolve: **File → Packages → Reset Package Caches**
4. Build and run on a **real device** for UPI testing (simulator cannot open UPI apps)

---

## PART E — How to test end-to-end

1. Sign in as a **user** (not guest)
2. Open an event with a **paid ticket** (price > ₹0)
3. Tap **Pay ₹XXX** → Cashfree checkout opens
4. In **sandbox mode**, use Cashfree test cards/UPI from their docs
5. After payment → booking appears in **Booked Events** with Payment ID

### Cashfree sandbox test UPI (common)
- Use test credentials from: [Cashfree Test Data](https://www.cashfree.com/docs/payments/online/resources/test-data)

---

## PART F — Switch to Live (Production)

When Cashfree approves your account:

1. Set Supabase secrets with **production** keys + `CASHFREE_ENV=production`
2. In `TicketBookingViewController.swift`, set `kCashfreeEnvironment = .PRODUCTION`
3. Archive and submit to App Store

To switch back to sandbox testing, set `CASHFREE_ENV=sandbox` in Supabase **and**
`kCashfreeEnvironment = .SANDBOX` in the app — both must match.

---

## Payment flow (how it works now)

```
User taps Pay
    → iOS calls Supabase Edge Function: create-cashfree-order
    → Cashfree returns order_id + payment_session_id
    → Cashfree iOS SDK opens checkout (UPI / Card / Netbanking)
    → User pays
    → SDK calls verifyPayment(order_id)
    → iOS calls Supabase Edge Function: verify-cashfree-payment
    → Server confirms order_status = PAID with Cashfree API
    → Booking created in Supabase + tickets decremented + notification sent
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| "Cashfree credentials not configured" | Run `supabase secrets set` with your keys |
| "Failed to create Cashfree order" | Check App ID + Secret Key are sandbox keys in sandbox mode |
| UPI apps don't open | Test on real device; check Info.plist URL schemes |
| Payment succeeded but no booking | Check Edge Function logs in Supabase dashboard |
| Package not found in Xcode | File → Add Package → `https://github.com/cashfree/core-ios-sdk.git` → product `CashfreePG` |

---

## Support

- Cashfree docs: [https://www.cashfree.com/docs](https://www.cashfree.com/docs)
- HappnIn support: happnin.connect@gmail.com
