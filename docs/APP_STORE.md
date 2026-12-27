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
- App created in App Store Connect (store name now **TTY**); build 1 (version 1.0) uploaded on 26 December 2026
- **Build 2 is a personal build with Always on**, for internal TestFlight testing only. Never submit it for review: submit a Release build (3 or later). It was archived with the Debug configuration: `xcodebuild archive -configuration Debug CURRENT_PROJECT_VERSION=2 ENABLE_DEBUG_DYLIB=NO ...`
- The build number comes from `CURRENT_PROJECT_VERSION` in the project (Info.plist no longer hard-codes it)

Still to do:

1. Test build 1 through TestFlight (internal testing group): done, except complications
2. Fill in the listing below and upload the screenshots (see [Submitting, step by step](#submitting-step-by-step))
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

Ready in [screenshots/](../screenshots), 416 × 496 (Apple Watch Series 11, 46mm), taken with sample data and no Always on switch:

1. `1-main.png`: main screen with all 10 rows
2. `2-rows.png`: Settings row list
3. `3-stock.png`: editing a stock row
4. `4-data.png`: Apple Weather and Yahoo Finance credits
5. `5-add-row.png`: adding a row

Upload them under **Apple Watch** in the version page; one size is enough, App Store Connect scales it for the others. To take them again:

```bash
Tools/take_screenshots.sh
```

A watch face with OldSkool complications would make a good sixth; take it on the watch (press the side button and Digital Crown together, then find it in the iPhone Photos app).

## Submitting, step by step

In App Store Connect, **Apps > OldSkool Terminal**:

1. **Distribution > iOS App 1.0** (the version page)
   - Apple Watch screenshots: the five above
   - Promotional text, description, keywords, support URL: from the listing above
   - Build: **1.0 (1)**
   - Copyright: `2026 <your name>`
   - App Review Information: your name, phone and email (only Apple sees these); no sign-in required; notes from above
   - Version release: automatic or manual, your choice
2. **App Information** (sidebar): name, subtitle, categories, **Content Rights** (the app shows third-party data, weather and stock prices; answer that you have the rights to use it), **Age Rating** (answer None/No throughout, giving 4+)
3. **App Privacy** (sidebar): privacy policy URL, then **Get Started > No, we do not collect data from this app**, then **Publish**
4. **Pricing and Availability** (sidebar): Free; all countries or your choice
5. Back on the version page: **Add for Review**, then **Submit for Review**

The privacy policy URL points at `master`, so merge the App Store pull request before submitting or the link is broken.

## Risks

- **Yahoo Finance** is not an official API, and its terms do not allow this use. Reviewers rarely check data sources, but Yahoo can block or change the endpoint at any time, and stock rows would then show `--` until an update. The alternatives are an official API with a key (small free limits, ASX coverage often paid), a small server that caches prices, or leaving stocks out of the first version.
- **Health data use** (guideline 5.1.3): OldSkool only reads and displays today's values, which is allowed. Keep the usage description specific.
- **Minimum functionality** (guideline 4.2): unlikely to be a problem, given settings, complications and live data.
