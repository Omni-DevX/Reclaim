# Reclaim — iPhone app blocker (MVP)

Lock distracting apps (Instagram, Facebook, YouTube, WhatsApp, Uber Eats, …) for a set time.
Once a block starts **there's no way to end it early** — the apps open again only when the timer runs out.
Try to open a blocked app and Reclaim either **motivates** you or **punishes** you by adding more time.

Built with SwiftUI and Apple's Screen Time APIs (`FamilyControls`, `ManagedSettings`, `DeviceActivity`), which are the only supported way to block other apps on iOS.

## How it works

| Piece | Target | What it does |
|---|---|---|
| App | `Reclaim` | Pick apps/categories, choose a duration and mode, start the block, live countdown |
| Shield UI | `ReclaimShieldConfiguration` | The screen you see instead of the blocked app: quote, time left, buttons |
| Shield buttons | `ReclaimShieldAction` | "I'll stay focused" closes the app. "Open anyway" **never unlocks**: in Punish mode it adds penalty minutes, in Motivate mode it shows a new message |
| Unlocker | `ReclaimMonitor` | iOS wakes this in the background when the block's schedule ends and removes the shields, even if Reclaim isn't running |

All four share state through an App Group (`Shared/`). The block logic lives in `Shared/BlockEngine.swift`.
While a block is active Reclaim also turns on *deny app removal*, so you can't delete apps to get around it.

## Running it on your iPhone

You need:
- A Mac with Xcode 15 or later
- An iPhone on iOS 16 or later (the Screen Time API **does not work in the Simulator**)
- A **paid Apple Developer Program** membership. Free "Personal Team" accounts can't sign the Family Controls capability. For running on your own phone you do *not* need Apple's Family Controls distribution approval — that's only for TestFlight/App Store.

Steps:

```bash
brew install xcodegen          # generates the Xcode project from project.yml
git clone <this repo> && cd Reclaim
```

1. Open `project.yml` and set the two values at the top:
   - `DEVELOPMENT_TEAM` — your Team ID (Xcode → Settings → Accounts → your team, or developer.apple.com → Membership)
   - `BUNDLE_PREFIX` — something unique to you, e.g. `com.yourname`
2. Generate and open the project:
   ```bash
   xcodegen generate
   open Reclaim.xcodeproj
   ```
3. Plug in your iPhone, select it as the run destination and the **Reclaim** scheme, press **Run** (⌘R).
   Xcode's automatic signing registers the bundle IDs, the App Group and the Family Controls capability for you.
   If signing complains, open each of the 4 targets → *Signing & Capabilities* and make sure your team is selected.
4. On the phone, the first time:
   - Settings → Privacy & Security → **Developer Mode** → on (phone restarts)
   - If asked, Settings → General → VPN & Device Management → trust your developer certificate
5. In Reclaim: tap **Allow Screen Time access** → confirm with Face ID/passcode.

## Trying it out

1. **Choose apps & categories** — tick *Social* (Facebook, Instagram, WhatsApp…), or expand categories and tick YouTube, Uber Eats, etc.
   Apple's picker is the only way to select apps, so they can't be pre-ticked for you.
2. Pick **5m** for your first test, choose **Punish me** and a penalty.
3. **Start block** → confirm. Go to the Home Screen and open Instagram: you get Reclaim's shield.
4. Tap **Open anyway (+N min)** — the shield redraws with more time remaining. Open Reclaim to see the countdown and attempt count go up.
5. When time runs out the apps unlock automatically and you get a "You did it" notification.

## Known limitations of this MVP

- **Emergency exit while testing:** Settings → Screen Time → *Apps with Screen Time Access* → turn off Reclaim. That revokes the permission and removes all shields. (A future version could protect this with a Screen Time passcode.)
- Category blocks also cover apps you might want (e.g. Messages is in *Social*). Pick individual apps if that's a problem.
- If iOS ever fails to wake the unlock extension, the block ends the next time you open Reclaim after the timer ends.
- Short blocks (< 15 min) are fine; iOS requires DeviceActivity schedules of at least 15 min so Reclaim starts the schedule window a little in the past — only the end time matters.
