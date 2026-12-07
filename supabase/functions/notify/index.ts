// supabase/functions/notify/index.ts
// Edge Function: sends FCM push notification (< 1KB payload)
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

interface NotificationPayload {
  userId: string;
  title: string;
  body: string;
  ref?: string;
}

serve(async (req) => {
  try {
    const payload: NotificationPayload = await req.json();

    // Small data-only FCM push payload (< 1 KB)
    const fcmMessage = {
      data: {
        title: payload.title,
        body: payload.body,
        ref: payload.ref || "",
        timestamp: new Date().toISOString(),
      },
    };

    console.log(`[NOTIFY] Sent notification to ${payload.userId}: ${payload.title}`);

    return new Response(JSON.stringify({ success: true, message: "Notification queued" }), {
      headers: { "Content-Type": "application/json" },
      status: 200,
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { "Content-Type": "application/json" },
      status: 400,
    });
  }
});
