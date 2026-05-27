# HappnIn — Payout Admin Guide (Supabase Dashboard)

Organisers request payouts **in the app**. You approve, reject, and mark paid **in Supabase** — no admin screen in the app.

---

## One-time setup

1. Open [Supabase SQL Editor](https://supabase.com/dashboard/project/hnddgwnbjtatmzkihhft/sql/new)
2. Paste and run the full contents of **`PAYOUT_SETUP.sql`**
3. Rebuild and run HappnIn on a device

---

## Where you manage payouts

**Supabase Dashboard → Table Editor → `payout_requests`**

Direct link:  
https://supabase.com/dashboard/project/hnddgwnbjtatmzkihhft/editor/payout_requests

---

## When an organiser submits a request

They tap **Profile → Request Payout → Submit**. A row appears in `payout_requests` with:

| Column | Meaning |
|--------|---------|
| `request_ref` | Unique ID e.g. `PAY-HAP-20260526-A1B2C3` |
| `organiser_id` | Their account (join `profiles` for name/email) |
| `gross_amount` | Ticket sales included in this request |
| `commission_amount` | Your 10% platform fee |
| `net_amount` | **Pay this amount** to the organiser |
| `status` | Starts as `pending` |
| `event_breakdown` | JSON — events, tickets, revenue |
| `bank_snapshot` | JSON — bank details at time of request |

---

## Your workflow

### Step 1 — See pending requests

**Table Editor → `payout_requests`** → filter `status = pending`

Or run in **SQL Editor**:

```sql
SELECT
  pr.request_ref,
  pr.status,
  pr.net_amount,
  pr.gross_amount,
  pr.commission_amount,
  p.full_name,
  p.email,
  p.phone,
  pr.bank_snapshot,
  pr.event_breakdown,
  pr.created_at
FROM payout_requests pr
JOIN profiles p ON p.id = pr.organiser_id
WHERE pr.status = 'pending'
ORDER BY pr.created_at ASC;
```

### Step 2 — Verify (optional)

- Compare `gross_amount` with Cashfree dashboard total
- Confirm organiser in `profiles` (`role = organiser`)
- Bank details are in `bank_snapshot`

### Step 3 — Approve (optional step)

Click the row → set `status` = **`approved`**

Organiser gets an in-app notification.

### Step 4 — Pay from your bank

Transfer **`net_amount`** rupees to the account in `bank_snapshot`:

- `account_holder_name`
- `account_number`
- `ifsc_code`

Use NEFT / IMPS / UPI from money Cashfree settled to you.

### Step 5 — Mark as paid

Click the row → update:

| Field | Value |
|-------|--------|
| `status` | **`paid`** |
| `utr_reference` | Bank UTR / transaction ID (e.g. `UTR1234567890`) |
| `admin_note` | Optional note |

Organiser gets a **“Payout Completed”** notification with UTR.

---

## Reject a request

Set `status` = **`rejected`**  
Add `admin_note` = reason (organiser sees this in app)

---

## Commission rate

Default **10%** is set in:

- SQL functions in `PAYOUT_SETUP.sql`
- `SupabaseManager.platformCommissionPercent` in the iOS app

Change both if you update your fee.

---

## Status meanings

| Status | Meaning |
|--------|---------|
| `pending` | Waiting for you |
| `approved` | You confirmed; payment incoming |
| `paid` | Money sent — UTR recorded |
| `rejected` | Declined |

---

## Anti-fraud (built in)

- Amounts calculated **on the server** from paid `bookings` — organiser cannot edit
- Only **one pending request** at a time per organiser
- Already requested/paid gross is subtracted from the next request
- Bank details snapshotted on each request

---

## Organiser bank details (reference)

**Table Editor → `organiser_bank_details`**

Organisers edit this in the app under **Profile → Bank Details**.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| “function get_payout_preview does not exist” | Run `PAYOUT_SETUP.sql` |
| Organiser sees ₹0 | No paid bookings yet, or all gross already paid out |
| Can’t edit `payout_requests` | Use Supabase Dashboard (you’re logged in as project owner) |

---

## Quick checklist per payout

- [ ] Open `payout_requests` → find `pending` row  
- [ ] Note `net_amount` and `bank_snapshot`  
- [ ] Transfer money from your bank  
- [ ] Set `status` = `paid`, fill `utr_reference`  
- [ ] Organiser sees confirmation in **Payout History**
