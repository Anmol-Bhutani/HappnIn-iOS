// supabase/functions/create-cashfree-order/index.ts
// Creates a Cashfree PG order and returns order_id + payment_session_id to the iOS app.
// Client Secret stays in Supabase secrets — never exposed to the client.
//
// Deploy:  supabase functions deploy create-cashfree-order
// Secrets: supabase secrets set CASHFREE_CLIENT_ID=xxx CASHFREE_CLIENT_SECRET=xxx CASHFREE_ENV=sandbox

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const CASHFREE_API_VERSION = "2025-01-01";

function cashfreeBaseUrl(): string {
  const env = (Deno.env.get("CASHFREE_ENV") ?? "sandbox").toLowerCase();
  return env === "production"
    ? "https://api.cashfree.com/pg"
    : "https://sandbox.cashfree.com/pg";
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ── 1. Verify the caller is a logged-in Supabase user ───────────────────
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing Authorization header" }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      { global: { headers: { Authorization: authHeader } } },
    );

    const {
      data: { user },
      error: userError,
    } = await supabaseClient.auth.getUser();

    if (userError || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // ── 2. Parse request body ────────────────────────────────────────────────
    const { amount, eventId, numberOfTickets, ticketType, totalPrice } =
      await req.json();

    if (!amount || !eventId) {
      return new Response(
        JSON.stringify({ error: "Missing required fields: amount, eventId" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Cashfree order_amount is in rupees (decimal), NOT paise.
    const amountInRupees = Number(totalPrice ?? amount);
    if (amountInRupees < 1) {
      return new Response(
        JSON.stringify({ error: "Amount must be at least ₹1" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const clientId = Deno.env.get("CASHFREE_CLIENT_ID") ?? "";
    const clientSecret = Deno.env.get("CASHFREE_CLIENT_SECRET") ?? "";

    if (!clientId || !clientSecret) {
      return new Response(
        JSON.stringify({
          error: "Cashfree credentials not configured on server",
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const customerPhone =
      (user.user_metadata?.phone as string | undefined)?.replace(/\D/g, "") ??
      "9999999999";
    const customerEmail = user.email ?? "user@happnin.app";

    // ── 3. Create Cashfree order ─────────────────────────────────────────────
    const orderPayload = {
      order_amount: amountInRupees,
      order_currency: "INR",
      customer_details: {
        customer_id: user.id,
        customer_name:
          (user.user_metadata?.full_name as string | undefined) ?? "HappnIn User",
        customer_email: customerEmail,
        customer_phone: customerPhone.length >= 10
          ? customerPhone.slice(-10)
          : "9999999999",
      },
      order_meta: {
        // Required by Cashfree; used for web redirects. Mobile SDK ignores this.
        return_url: "https://happnin.app/payment-return?order_id={order_id}",
      },
      order_note: `HappnIn | event:${eventId} | ${numberOfTickets ?? 1}x ${ticketType ?? "Regular"}`,
    };

    const cfResponse = await fetch(`${cashfreeBaseUrl()}/orders`, {
      method: "POST",
      headers: {
        "x-client-id": clientId,
        "x-client-secret": clientSecret,
        "x-api-version": CASHFREE_API_VERSION,
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify(orderPayload),
    });

    const cfBody = await cfResponse.json();

    if (!cfResponse.ok) {
      console.error("Cashfree create order error:", cfBody);
      const message =
        cfBody?.message ?? cfBody?.error?.message ?? JSON.stringify(cfBody);
      return new Response(
        JSON.stringify({ error: `Failed to create Cashfree order: ${message}` }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const orderId = cfBody.order_id as string;
    const paymentSessionId = cfBody.payment_session_id as string;

    if (!orderId || !paymentSessionId) {
      return new Response(
        JSON.stringify({ error: "Cashfree response missing order_id or payment_session_id" }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ── 4. Return to iOS ─────────────────────────────────────────────────────
    return new Response(
      JSON.stringify({
        orderId,
        paymentSessionId,
        amount: amountInRupees,
        currency: "INR",
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (error) {
    console.error("Unexpected error in create-cashfree-order:", error);
    return new Response(JSON.stringify({ error: "Internal server error" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
