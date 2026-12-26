# Releasing OldSkool on the App Store

## Status

Decided: version 1 keeps Yahoo Finance for stock prices (see [Risks](#risks)).

Done in the code:

- Apple Weather credit (logo and legal link) in Settings > Data, as WeatherKit requires
- Privacy policy: [PRIVACY.md](../PRIVACY.md)
- `ITSAppUsesNonExemptEncryption = NO`, so App Store Connect does not ask about encryption for each build
- Release builds leave out the Always on switch (workout session), the battery log and the `--demo` sample data
- Unused Health background-delivery entitlement removed
- A Release archive exports for App Store Connect with automatic signing
- `NSHealthUpdateUsageDescription` in Info.plist: App Store Connect rejects the upload without it, even though the app never writes to Health
- App created in App Store Connect as **OldSkool Terminal**; build 1 (version 1.0) uploaded on 26 December 2026

Still to do:

1. Test build 1 through TestFlight (internal testing group)
2. Fill in the listing below and take screenshots
3. Raise the build number (`CURRENT_PROJECT_VERSION`) for each new upload: archive in Xcode (**Product > Archive** with the **OldSkool Watch App** scheme), then **Distribute App > App Store Connect**
4. Submit for review

## App Store Connect

**New app**: platform iOS (watch-only apps are created as iOS apps), bundle ID `io.gamu.OldSkool`, SKU `oldskool`. Xcode created the App IDs when exporting.

| Field | Value |
|---|---|
| Name | OldSkool Terminal (the name on the watch stays OldSkool) |
| Subtitle (30 characters) | Your watch as a terminal |
| Category | Utilities; secondary Health & Fitness |
| Price | Free |
| Age rating | 4+ (answer No to everything) |
| Support URL | https://github.com/iamgaru/oldskool |
| Privacy policy URL | https://github.com/iamgaru/oldskool/blob/master/PRIVACY.md |
| Copyright | 2026 (your name) |

**Keywords** (100 characters):

```
terminal,retro,console,command line,complication,watch face,steps,heart rate,stocks,weather,geek
```

**Promotional text**:

```
A retro terminal for your wrist. Time, health, weather and stock prices as green-on-black command-line output.
```

**Description**:

```
OldSkool turns your Apple Watch into a terminal. Each line is a prompt, a short label and a value, like >STEP 7377, in a monospaced font on a black screen.

YOUR ROWS, YOUR ORDER
Choose up to 10 rows and put them in any order: time, date, battery, temperature, steps, heart rate, activity, the watchOS version, and up to four stock prices. Long press the screen to open Settings, then drag, add or remove rows.

ON YOUR WATCH FACE
Add OldSkool complications to show your rows on the watch face, three at a time.

RUNS ON YOUR WATCH
There is no iPhone app to install. Health data, battery and location come from the watch itself, and weather and stock prices load over the watch's own connection.

HONEST VALUES
OldSkool never makes up numbers. When there is no data, a row shows --.

PRIVATE
No accounts, no analytics, no ads. Health data never leaves your watch.

Weather data from Apple Weather. Stock prices from Yahoo Finance.
```

**App Privacy**: choose **Data Not Collected**. Health data stays on the watch. Location goes to Apple Weather only to answer the request, and stock tickers go to Yahoo Finance only to answer the request; neither is kept by the developer.

**App Review notes**:

```
OldSkool is a watch-only app with no iPhone app.

- On first launch it asks for Health access (steps, heart rate, activity) and location (for the temperature). Rows without access show "--".
- Long press anywhere on the main screen to open Settings, where rows can be reordered, added, removed or reset.
- Settings > Data shows the Apple Weather attribution and its legal link.
- Complications: edit a watch face and choose OldSkool > Rows 1–3.
```

## Screenshots

At least one Apple Watch size is required; App Store Connect uses it for the others. Take 3 to 5 from the 46mm Series 11 simulator (416 × 496) or the watch itself:

1. Main screen with all rows
2. Settings row list
3. Add row
4. A watch face with OldSkool complications

```bash
xcrun simctl io booted screenshot main.png
xcrun devicectl device capture screenshot --device <watch-udid> --destination main.png
```

## Risks

- **Yahoo Finance** is not an official API, and its terms do not allow this use. Reviewers rarely check data sources, but Yahoo can block or change the endpoint at any time, and stock rows would then show `--` until an update. The alternatives are an official API with a key (small free limits, ASX coverage often paid), a small server that caches prices, or leaving stocks out of the first version.
- **Health data use** (guideline 5.1.3): OldSkool only reads and displays today's values, which is allowed. Keep the usage description specific.
- **Minimum functionality** (guideline 4.2): unlikely to be a problem, given settings, complications and live data.
