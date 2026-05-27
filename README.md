# HappnIn iOS

HappnIn is an iOS event discovery and ticketing application built with **Swift** and **UIKit**. Users can browse events, book tickets, and pay securely online. Organisers can create events, track sales, and request payouts.

**App Store:** [HappnIn on the App Store](https://apps.apple.com/us/app/happnin/id6760819136)

---

## Features

### Users
- Sign up / sign in (email OTP)
- Browse and filter events
- Book tickets (Regular & VIP)
- **Cashfree payment gateway** — UPI, cards, net banking
- Booked events, favorites, notifications
- Downloadable PDF tickets

### Organisers
- Create, edit, and manage events
- Dashboard — tickets sold, revenue, event count
- **Bank details** — save payout account information
- **Request payout** — server-calculated earnings with platform commission

### Platform
- Supabase backend (Auth, PostgreSQL, Edge Functions)
- Server-side payment order creation and verification
- Organiser payout requests managed via Supabase Dashboard

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Mobile | Swift, UIKit, Xcode |
| Backend | Supabase (PostgreSQL, Auth, Storage) |
| Payments | Cashfree Payments (iOS SDK + Edge Functions) |
| Architecture | Client–server; payment secrets stored on server only |

---

## Project Structure

```
HappnIn/                    # iOS app source
├── Authentication/         # Sign in, sign up, OTP
├── Services/               # PaymentService (Cashfree via Supabase)
├── Supabase/               # SupabaseManager, models
├── Models/                 # User & organiser data models
└── ...

supabase/functions/         # Edge Functions
├── create-cashfree-order/
└── verify-cashfree-payment/

PAYMENTS_SETUP.sql          # Payment schema migration
PAYOUT_SETUP.sql            # Organiser payout tables & RPC
CASHFREE_SETUP.md           # Cashfree integration guide
PAYOUT_ADMIN_GUIDE.md       # Payout admin workflow
```

---

## Setup

### 1. Clone and open

```bash
git clone https://github.com/Anmol-Bhutani/HappnIn-iOS.git
cd HappnIn-iOS
open HappnIn.xcodeproj
```

### 2. Supabase

1. Create a Supabase project
2. Run `SUPABASE_COMPLETE_SETUP.sql`, then `PAYMENTS_SETUP.sql` and `PAYOUT_SETUP.sql`
3. Deploy Edge Functions:

```bash
supabase functions deploy create-cashfree-order
supabase functions deploy verify-cashfree-payment
```

4. Set secrets (see `CASHFREE_SETUP.md`):

```bash
supabase secrets set \
  CASHFREE_CLIENT_ID="your_app_id" \
  CASHFREE_CLIENT_SECRET="your_secret" \
  CASHFREE_ENV="sandbox"
```

### 3. Cashfree

1. Create a merchant account at [Cashfree](https://www.cashfree.com)
2. Obtain sandbox or production API keys
3. Match `kCashfreeEnvironment` in `TicketBookingViewController.swift` with `CASHFREE_ENV`

### 4. Run

Build and run on a **physical iPhone** (required for UPI payments). Sign in as a user to book paid events.

---

## Security

- Cashfree **Secret Key** is stored in **Supabase secrets only** — never in the iOS app
- Payment verification runs server-side before a booking is created
- Payout amounts are calculated by PostgreSQL RPC from paid bookings (organisers cannot edit amounts)

---

## Author

**Anmol Bhutani**

---

## License

Private / academic project. All rights reserved unless otherwise specified.
