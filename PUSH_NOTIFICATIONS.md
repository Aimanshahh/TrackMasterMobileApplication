# Push notification contract (backend)

The Android client treats FCM as the primary delivery path and the 15s
`/get_events` poll as a fallback. For alerts to arrive after 1–2 days of
inactivity (Doze, App Standby, OEM battery managers), the backend must send
**high-priority messages to the device token**.

## Required request

Firebase Cloud Messaging HTTP v1, project **`rc-tracks-a4e38`**
(the project in `android/app/google-services.json`; the app auto-initializes
from it, so `lib/config/firebase_options.dart` is not used on Android).

```json
{
  "message": {
    "token": "<device-token>",
    "notification": {
      "title": "Vehicle Alert",
      "body": "Ignition ON — ABC-123"
    },
    "data": {
      "event_id": "987654",
      "title": "Vehicle Alert",
      "body": "Ignition ON — ABC-123",
      "device_name": "ABC-123"
    },
    "android": {
      "priority": "high",
      "ttl": "86400s",
      "collapse_key": "vehicle_event",
      "notification": {
        "channel_id": "vehicle_events_channel",
        "sound": "default",
        "default_vibrate_timings": true
      }
    },
    "apns": {
      "headers": { "apns-priority": "10" },
      "payload": { "aps": { "sound": "default", "badge": 1 } }
    }
  }
}
```

Rules:

1. `android.priority` **must** be `"high"`; `normal` data messages are deferred
   by Doze until the app opens.
2. `channel_id` must stay `vehicle_events_channel` (the app creates it with
   `Importance.max`; the channel is also the manifest default).
3. `event_id` is required for deduplication: the app shows an event once even
   if FCM and the poller both see it. It must match the `/get_events` id.
4. `ttl` keeps messages useful for a day; tune per alert type.
5. One token row per **(user, device)** — never overwrite a user's other
   devices on login. Delete rows on `UNREGISTERED` / `INVALID_ARGUMENT`, and
   when the user logs out.
6. Send `notification` **and** `data`. The Android OS displays the
   notification block while the app is backgrounded/terminated; the data block
   feeds in-app routing, dedupe and TTS.

## Token registration

`POST /api/save-device-token` with:

```json
{
  "user_id": 1234,
  "token": "<fcm-token>",
  "platform": "android",
  "user_api_hash": "<session hash>"
}
```

The app retries registration up to 3 times with backoff, re-registers on
`onTokenRefresh`, and re-registers on every cold start. The endpoint should be
idempotent and return 2xx on success.

## Delivery diagnostics

Log and alert on FCM error codes: `UNREGISTERED`, `SENDER_ID_MISMATCH`,
`QUOTA_EXCEEDED`, `UNAVAILABLE`. `SENDER_ID_MISMATCH` means the service
account belongs to a different Firebase project than the app's token.

## Verification checklist

- Send to a token while the phone has been idle for 8+ hours (screen off,
  unplugged, not charging).
- Confirm arrival with the app in foreground, background, and swiped from
  Recents.
- Confirm the notification arrives with battery saver ON (high priority
  should pass; the polling fallback will not).
- Send the same `event_id` through FCM and `/get_events` and confirm only one
  notification appears.
- After the exemption is granted, kill the app process and confirm the
  background service restarts and catches up on missed events.
