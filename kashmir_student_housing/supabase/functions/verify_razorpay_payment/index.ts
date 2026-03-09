import { createHmac } from 'npm:crypto';
import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const { razorpay_order_id, razorpay_payment_id, razorpay_signature } = await req.json();
    if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature) {
      return new Response(JSON.stringify({ verified: false, error: 'Missing fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const secret = Deno.env.get('RAZORPAY_KEY_SECRET');
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

    if (!secret || !supabaseUrl || !serviceRoleKey) {
      return new Response(JSON.stringify({ verified: false, error: 'Missing server env configuration' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const expectedSignature = createHmac('sha256', secret)
      .update(`${razorpay_order_id}|${razorpay_payment_id}`)
      .digest('hex');

    if (expectedSignature !== razorpay_signature) {
      return new Response(JSON.stringify({ verified: false, error: 'Invalid signature' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey);
    const { data: paymentRow, error: paymentError } = await supabase
      .from('featured_payments')
      .select('id, property_id, valid_until')
      .eq('razorpay_order_id', razorpay_order_id)
      .single();

    if (paymentError || !paymentRow) {
      return new Response(JSON.stringify({ verified: false, error: paymentError?.message ?? 'Payment row not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const now = new Date();
    const base = paymentRow.valid_until ? new Date(paymentRow.valid_until) : now;
    const start = base > now ? base : now;
    const validUntil = new Date(start.getTime() + 30 * 24 * 60 * 60 * 1000).toISOString();

    const { error: updatePaymentError } = await supabase
      .from('featured_payments')
      .update({
        status: 'paid',
        razorpay_payment_id,
        valid_until: validUntil,
      })
      .eq('id', paymentRow.id);

    if (updatePaymentError) {
      return new Response(JSON.stringify({ verified: false, error: updatePaymentError.message }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { error: updatePropertyError } = await supabase
      .from('properties')
      .update({ featured_until: validUntil })
      .eq('id', paymentRow.property_id);

    if (updatePropertyError) {
      return new Response(JSON.stringify({ verified: false, error: updatePropertyError.message }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    return new Response(JSON.stringify({ verified: true, valid_until: validUntil }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (error) {
    return new Response(JSON.stringify({ verified: false, error: `${error}` }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
