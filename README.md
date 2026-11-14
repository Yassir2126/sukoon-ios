# Sukoon 🌙

An iOS app that helps Muslims stop listening to music, step by step.

- **Blocks music apps** (Spotify, Apple Music, Amazon Music, YouTube Music, …) using Apple's Screen Time API.
- **Unlock by knowledge**: answer 10 questions about Islam (8/10 to pass) to earn a listening session.
- **Levels that wean you off**: Level 1 allows 4 h/day; each level shrinks the allowance (240 → 180 → 150 → 120 → 90 → 60 → 30 → 15 → 0 min) until you're music-free at Level 9.
- **Auto re-block**: a DeviceActivity extension re-applies the block the moment the daily allowance is used up — even if the app isn't running.
- **Daily reminders** at 8 PM with your progress and practical advice.
- **Subscription**: $10.99/month with a 1-week free trial (StoreKit 2 auto-renewable).

## Project layout

| Path | What it is |
|---|---|
| `Sukoon/` | Main SwiftUI app (onboarding, home, quiz, paywall, settings) |
| `SukoonMonitor/` | DeviceActivityMonitor extension — re-blocks apps when the limit is hit |
| `Shared/` | Models + App-Group store shared by both targets |
| `Sukoon.storekit` | Local StoreKit config so the paywall works without App Store Connect |
| `project.yml` | XcodeGen spec — regenerate the project with `xcodegen generate` |

## How the blocking works (important)

Apple does not let apps block other apps directly. The only sanctioned way is the
**Screen Time API** (`FamilyControls` + `ManagedSettings` + `DeviceActivity`):

1. The user grants Screen Time authorization once during onboarding.
2. A system **FamilyActivityPicker** appears and the user selects their music apps
   (or the entire *Music* category). Apple's privacy rules mean the app receives
   opaque tokens — it can never see or choose app names like "Spotify" itself.
3. `ManagedSettingsStore.shield` blocks those apps (they show a system shield screen).
4. After a passed quiz, shields are lifted and a `DeviceActivityEvent` with a
   usage threshold equal to the level's daily allowance starts. When the user has
   actually *used* the music apps for that long, the extension re-applies the shields.

## Running it — checklist

1. **Apple Developer Program** ($99/yr) — required for the Family Controls entitlement and StoreKit.
2. **Request the Family Controls entitlement** for BOTH bundle IDs
   (`com.yassir.sukoon` and `com.yassir.sukoon.monitor`) at:
   https://developer.apple.com/contact/request/family-controls-distribution
   (Development builds work immediately with the entitlement in Xcode; the request is needed for TestFlight/App Store distribution.)
3. Open `Sukoon.xcodeproj`, select your **team** in Signing & Capabilities for both targets.
4. Make sure the **App Group** `group.com.yassir.sukoon` is registered on your team
   (Xcode can do this automatically; if you change the group name, update `SharedStore.appGroupID`).
5. **Run on a real iPhone** (iOS 17+). Screen Time blocking does not work in the Simulator.
6. The scheme already uses `Sukoon.storekit`, so the paywall and free trial work locally.

## Shipping the subscription

In App Store Connect, create an auto-renewable subscription:
- Product ID: `sukoon.premium.monthly` (must match `SubscriptionManager.monthlyProductID`)
- Price: $10.99/month
- Introductory offer: 1 week free
Apple then handles the trial, billing, cancellation, and renewals — no backend needed.

## Rebuilding the project file

The `.xcodeproj` is generated. After editing `project.yml`:

```sh
brew install xcodegen   # if needed
xcodegen generate
```

## Roadmap ideas

- Supabase/CloudKit sync for accounts, leaderboards, or family accountability.
- Bigger question bank with difficulty tiers per level (edit `Sukoon/Resources/questions.json`).
- Custom shield screen appearance via a ShieldConfiguration extension.
- Arabic/French localization.
