# Taskorae Mobile v1.0.2 — Android 10+ source

Flutter Android application source for the Taskorae WordPress platform.

## Android compatibility
- Minimum Android version: Android 10 (API 29).
- Android 10 and newer are the supported target devices.
- Package ID: `com.motsebone.taskorae`.

## Current mobile home-screen milestone
- Communications-first landing screen: the dialer is the first primary feature after sign-in.
- Compact staff-extension status area directly above the dialer.
- Numeric keypad and number entry.
- Incoming customer-chat area immediately below the dialer.
- Separate internal staff-chat area and dedicated Chats navigation destination.
- Left slide-out navigation for Communications, CRM, tickets/repairs, documents, inventory, finance and account sections.
- Bottom navigation: Phone, Chats, CRM, Repairs and More.
- Existing secure bearer-token login and initial CRM/jobs/documents/product/notification list screens retained.

## Important integration status
This source implements the approved mobile layout and interaction shell. It does **not** yet implement live mobile calling or messaging. The supplied platform v0.13.53 contains a browser SIP softphone and tenant communications data, but the current mobile API does not expose mobile SIP credentials/presence, staff extension status, internal staff conversations, or mobile customer-chat inbox endpoints. The UI deliberately identifies these services as pending; it does not fabricate online staff, calls, or messages.

Before production release, implement and security-test tenant-scoped API endpoints for:
- Staff directory and SIP presence/extension state, visible only to authorised tenant staff.
- Secure per-user SIP configuration retrieval without exposing stored SIP passwords in ordinary API responses; use a short-lived credential/token strategy where possible.
- Mobile SIP/WebRTC calling integration, audio routing, incoming-call handling, call controls, and Android foreground/background behaviour.
- Customer conversation inbox, thread retrieval, reply, assignment and read/unread state.
- Internal one-to-one and group chat, memberships, message history, delivery/read receipts, attachments and push notifications.
- Runtime microphone/notification permissions and device-level testing.

The existing API root is `/wp-json/taskorae-mobile/v1`. Existing routes include authentication, `/me`, `/dashboard`, customers, jobs, documents, products and notifications. The current app does not use the legacy `/serviqo/v1` API.

## Build
Requires Flutter 3.22+ and Android SDK/Android Studio. From this directory:

```bash
flutter pub get
flutter analyze
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`.

This source archive is not an APK. It has not been compiled or device-tested in this environment because Flutter/Dart, Gradle and Android SDK build tools are not installed here. Do not deploy as a production communications app until the integrations and tests above are complete.
