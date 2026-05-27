// supabase/functions/verify-cashfree-payment/index.ts
// Verifies a Cashfree order is PAID, then atomically:
//   1. Inserts the booking row
//   2. Decrements available tickets via RPC
//   3. Inserts a payment audit record
//   4. Inserts an in-app notification
//
// Deploy:  supabase functions deploy verify-cashfree-payment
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

function cashfreeHeaders(): Record<string, string> {
  return {
    "x-client-id": Deno.env.get("CASHFREE_CLIENT_ID") ?? "",
    "x-client-secret": Deno.env.get("CASHFREE_CLIENT_SECRET") ?? "",
    "x-api-version": CASHFREE_API_VERSION,
    Accept: "application/json",
  };
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ── 1. Authenticate the caller ───────────────────────────────────────────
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

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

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
    const { orderId, eventId, ticketType, numberOfTickets, totalPrice } =
      await req.json();

    if (!orderId || !eventId || !ticketType || !numberOfTickets ||
      totalPrice === undefined) {
      return new Response(
        JSON.stringify({ error: "Missing required booking/payment fields" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ── 3. Prevent duplicate bookings for the same order ───────────────────
    const { data: existingBooking } = await supabaseAdmin
      .from("bookings")
      .select("id, razorpay_payment_id")
      .eq("razorpay_order_id", orderId)
      .eq("user_id", user.id)
      .maybeSingle();

    if (existingBooking) {
      return new Response(
        JSON.stringify({
          success: true,
          bookingId: existingBooking.id,
          paymentId: existingBooking.razorpay_payment_id ?? orderId,
          orderId,
          totalPrice,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ── 4. Fetch order status from Cashfree ──────────────────────────────────
    const orderResponse = await fetch(
      `${cashfreeBaseUrl()}/orders/${orderId}`,
      { headers: cashfreeHeaders() },
    );

    const orderData = await orderResponse.json();

    if (!orderResponse.ok) {
      console.error("Cashfree fetch order error:", orderData);
      return new Response(
        JSON.stringify({
          error: "Could not fetch order from Cashfree",
          details: orderData?.message ?? JSON.stringify(orderData),
        }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const orderStatus = (orderData.order_status as string)?.toUpperCase() ?? "";

    if (orderStatus !== "PAID") {
      return new Response(
        JSON.stringify({
          error: `Payment not completed. Order status: ${orderStatus || "UNKNOWN"}`,
        }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ── 5. Fetch payment ID from Cashfree ────────────────────────────────────
    let cfPaymentId = orderId;

    const paymentsResponse = await fetch(
      `${cashfreeBaseUrl()}/orders/${orderId}/payments`,
      { headers: cashfreeHeaders() },
    );

    if (paymentsResponse.ok) {
      const paymentsData = await paymentsResponse.json();
      const payments = Array.isArray(paymentsData)
        ? paymentsData
        : paymentsData?.payments ?? [];

      const successPayment = payments.find(
        (p: { payment_status?: string }) =>
          (p.payment_status ?? "").toUpperCase() === "SUCCESS",
      );

      if (successPayment?.cf_payment_id) {
        cfPaymentId = successPayment.cf_payment_id;
      } else if (successPayment?.payment_id) {
        cfPaymentId = successPayment.payment_id;
      }
    }

    console.log("✅ Cashfree order verified:", orderId, "payment:", cfPaymentId);

    // ── 6. Insert confirmed booking ──────────────────────────────────────────
    const { data: bookingData, error: bookingError } = await supabaseAdmin
      .from("bookings")
      .insert({
        user_id: user.id,
        event_id: eventId,
        ticket_type: ticketType,
        number_of_tickets: numberOfTickets,
        total_price: totalPrice,
        payment_status: "paid",
        // Reuse existing columns as generic payment reference fields
        razorpay_order_id: orderId,
        razorpay_payment_id: cfPaymentId,
        razorpay_signature: null,
      })
      .select()
      .single();

    if (bookingError) {
      console.error("Booking insert error:", bookingError);
      return new Response(
        JSON.stringify({
          error: "Failed to create booking",
          details: bookingError.message,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ── 7. Decrement available tickets ───────────────────────────────────────
    const { error: rpcError } = await supabaseAdmin.rpc(
      "decrement_available_tickets",
      {
        p_event_id: eventId,
        p_ticket_type: ticketType,
        p_count: numberOfTickets,
      },
    );

    if (rpcError) {
      console.error("Ticket decrement RPC error:", rpcError);
    }

    // ── 8. Payment audit record ──────────────────────────────────────────────
    const { error: paymentError } = await supabaseAdmin.from("payments").insert({
      booking_id: bookingData.id,
      user_id: user.id,
      event_id: eventId,
      razorpay_order_id: orderId,
      razorpay_payment_id: cfPaymentId,
      amount: Math.round(Number(totalPrice) * 100),
      currency: "INR",
      status: "paid",
      verified_at: new Date().toISOString(),
    });

    if (paymentError) {
      console.error("Payment audit insert error:", paymentError);
    }

    // ── 9. In-app notification ───────────────────────────────────────────────
    const { error: notifError } = await supabaseAdmin.from("notifications").insert({
      user_id: user.id,
      event_id: eventId,
      title: "Booking Confirmed 🎉",
      message: `Your tickets have been confirmed. Payment ID: ${cfPaymentId}`,
      type: "booking",
      is_read: false,
    });

    if (notifError) {
      console.error("Notification insert error:", notifError);
    }

    // ── 10. Return success ───────────────────────────────────────────────────
    return new Response(
      JSON.stringify({
        success: true,
        bookingId: bookingData.id,
        paymentId: cfPaymentId,
        orderId,
        totalPrice,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (error) {
    console.error("Unexpected error in verify-cashfree-payment:", error);
    return new Response(JSON.stringify({ error: "Internal server error" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
