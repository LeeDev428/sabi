# Sabi Store Launch Plan (Android + iOS)

## Current State

The current workspace contains product/design requirements only. There is no Flutter app source yet, so store upload cannot start until the app is implemented and buildable.

## What To Do First (Start Now)

1. Create the Flutter app skeleton and baseline modules.
2. Implement MVP flows from the requirement docs:
- one-tap recording
- offline speech-to-text
- auto-save notes
- edit, search, pin
3. Add legal/compliance items required by stores:
- privacy policy URL
- terms of use (recommended)
- in-app data handling disclosure

## Google Play Upload Flow

1. Create Google Play Console account.
- Fee: USD 25 one-time.
2. Prepare Android app signing.
- Generate keystore.
- Configure release signing in Gradle.
- Build AAB (Android App Bundle).
3. Create app in Play Console.
- App name, default language, category.
- Add icon, feature graphic, screenshots.
- Add privacy policy URL.
4. Complete mandatory forms.
- Data safety form.
- Content rating questionnaire.
- Ads declaration.
- Target audience declaration.
5. Testing tracks.
- Internal test first.
- Closed testing/public testing as needed.
- For many new personal accounts, Google may require a closed test period before production.
6. Submit production release.
- Upload AAB.
- Add release notes.
- Roll out gradually.

## Apple App Store Upload Flow

1. Create Apple Developer account.
- Fee: USD 99/year.
2. iOS build requirement.
- You need macOS + Xcode to build/sign iOS app.
3. Configure app identifiers and signing.
- Bundle ID
- Certificates/profiles (or automatic signing)
4. Create app in App Store Connect.
- App metadata, category, age rating.
- Privacy details and data collection disclosure.
- Screenshots for required iPhone sizes.
5. Upload build.
- Archive from Xcode.
- Upload via Xcode Organizer/Transporter.
6. TestFlight.
- Internal testers first, then external testers (optional).
7. Submit for review.
- Fill review notes.
- Answer encryption/export compliance prompts.

## Assets You Must Prepare

1. App icon (Android adaptive + iOS).
2. Screenshots (phone sizes per platform).
3. Short and full app descriptions.
4. Privacy policy hosted on a public URL.
5. Support email and optional support URL.
6. Release notes for every version.

## Suggested Launch Sequence

1. Week 1-2: Finish MVP and local QA.
2. Week 3: Internal testing (Android + TestFlight).
3. Week 4: Fix feedback and submit both stores.

## Common Reasons For Rejection

1. Crashes or broken core flow.
2. Missing privacy policy or inaccurate data disclosure.
3. Misleading metadata/screenshots.
4. Non-functional premium purchase flow.
5. Low-quality UX (hard to navigate, unclear value).
