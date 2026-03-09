# Supabase Edge Functions

Functions included:
- `create_razorpay_order`
- `verify_razorpay_payment`
- `dispatch_notification`

## Required environment variables
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`
- `RAZORPAY_KEY_ID`
- `RAZORPAY_KEY_SECRET`

## Deploy
```bash
supabase functions deploy create_razorpay_order
supabase functions deploy verify_razorpay_payment
supabase functions deploy dispatch_notification
```
