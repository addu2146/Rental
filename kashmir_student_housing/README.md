# Kashmir Student Housing Marketplace

Flutter + Riverpod + Supabase marketplace for student housing across Kashmir.

## Implemented MVP Scaffold
- Phone OTP authentication via Supabase.
- Role-based app flows (`student`, `owner`, `admin`).
- Owner listing create/edit with admin approval pipeline.
- Student browsing with filters and per-university distance support.
- Inquiry tracking (`pending -> replied -> closed`) + wishlist.
- Razorpay featured listing flow (`INR 799 / 30 days`) via edge functions.
- FCM notification dispatch integration point.
- Supabase migration with schema, RPC functions, RLS, and storage bucket policies.

## Local Setup
1. Install Flutter 3.10+ and Dart 3.0+.
2. Copy `.env.example` to `.env` and fill credentials.
3. Install packages:
   - `flutter pub get`
4. Generate Riverpod files:
   - `dart run build_runner build --delete-conflicting-outputs`
5. Apply SQL migration from `supabase/migrations/202603040001_init_schema.sql`.
6. Deploy edge functions from `supabase/functions/`.
7. Run app:
   - `flutter run -d android`
   - `flutter run -d chrome`

## Supabase Functions
- `create_razorpay_order`
- `verify_razorpay_payment`
- `dispatch_notification`

See [supabase/functions/README.md](supabase/functions/README.md) for environment variables and deploy commands.

## Important
- `flutter create .` should be run once locally to generate full platform scaffolding before release builds.
- This environment did not have Flutter/Dart installed, so codegen/analyze/test were not executed here.
