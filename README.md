# OldSkool

A retro terminal for your wrist: an Apple Watch app that shows the time, health, weather and stock prices as green-on-black command-line output.

OldSkool turns your watch into a terminal. Each line is a prompt, a short label and a value, like `>STEP 👣 7377`, in a monospaced font on a black screen. Choose which lines appear and in what order, from the time and date to battery, temperature, steps, heart rate, activity rings, stock prices and the watchOS version. Put them on your watch face as complications too.

**It runs entirely on the watch.** There is no iPhone companion app to install, and nothing to set up on the phone. Install OldSkool on the watch, set it up there, and it keeps working when your iPhone is out of range: health data, battery and location come from the watch itself, and weather and stock prices load over the watch's own Wi-Fi or cellular connection.

<p>
  <img src="oldskool.png" alt="OldSkool on Apple Watch" width="260">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="walkthrough.gif" alt="Opening Settings, moving the heart rate row up and adding a System row" width="260">
</p>

```
>TIME 🕰️ 4:06pm
>DATE 📅 Dec 20
>BATT 🔋 60%
>TEMP 🌡️ 29°C
>STEP 👣 7377
>BEAT ❤️ 90bpm
>ACTV 🏃 475/30/9
>AXQ  📈 $2.42
>SYS  💻 wOS27.2.1
```

Inspired by [TermiWatch](https://github.com/kuglee/TermiWatch), rebuilt from scratch in SwiftUI with no third-party dependencies.

## Features

- **Terminal look**: monospace green labels, yellow values, black background
- **Your rows, your order**: add, remove and reorder up to 10 rows, or reset to the defaults
- **Several stocks**: up to 4 stock rows, each with its own ticker
- **Complications**: show your rows on the watch face, three per complication
- **Always on**: stays on screen, dimmed, when you lower your wrist
- **Live data**: refreshes when you raise your wrist and every five minutes while open
- **Honest values**: shows `--` when there is no data, never made-up numbers
- **Standalone**: a watch-only app with no iPhone companion app; it keeps working away from your phone

## Rows

| Row | Shows | Source |
|-----|-------|--------|
| `TIME` | Current time | Watch clock |
| `DATE` | Today's date | Watch clock |
| `BATT` | Battery level and charging state | Watch |
| `TEMP` | Current temperature | WeatherKit, using the watch's location |
| `STEP` | Steps today | HealthKit |
| `BEAT` | Latest heart rate | HealthKit |
| `ACTV` | Active calories / exercise minutes / stand hours today | HealthKit |
| Ticker, e.g. `AXQ` | Latest price | Yahoo Finance |
| `SYS` | watchOS version | Watch |

Each row appears at most once, except stocks.

## Using OldSkool

### Configure rows

**Long press anywhere** on the main screen to open Settings.

- **Reorder**: hold a row and drag it, or open the row and tap **Move up** or **Move down**
- **Remove**: swipe a row to the left, or open it and tap **Remove**
- **Add**: tap **Add row** and choose a type. Types already shown are not offered.
- **Add a stock**: choose **Stock** and enter a Yahoo Finance ticker, e.g. `AAPL`, or `BHP.AX` for ASX stocks
- **Change a ticker**: open the stock row and edit its ticker
- **Reset**: tap **Reset rows** at the bottom to go back to the default rows and order

Changes apply as soon as you close Settings. Removed rows stop fetching data.

### Complications

OldSkool's rows can sit on your watch face. Each rectangular complication shows three rows, in the order set in the app: **Rows 1–3**, **Rows 4–6** and **Rows 7–9**, plus **Row 10** for a tenth row. A round `>_` complication opens the app.

1. Long press the watch face and tap **Edit** (or add a new face, such as **Modular Duo**, which has two large slots).
2. Swipe to the complications screen, tap a large slot and choose **OldSkool > Rows 1–3**.
3. Choose a full-colour option for the face, if it has one, to keep the green and yellow.

`TIME` and `DATE` update every minute. Other rows update when OldSkool refreshes, either when you open it or in the background, so they can be up to an hour old.

### Always on

With OldSkool open, lowering your wrist dims the screen and keeps the rows visible. By default watchOS returns to the watch face after 2 minutes. To keep OldSkool up for longer:

1. On your iPhone, open the **Watch** app.
2. Go to **General > Return to Clock** (on some versions, **Clock > Return to Clock**).
3. Tap **OldSkool** and choose **After 1 hour**.

An hour is the longest watchOS allows. **Personal builds** (the Debug configuration, which is what Xcode's Run uses) also have an **Always on** switch in Settings. It keeps OldSkool on screen indefinitely by running a workout session: no workouts are saved, but the heart-rate sensor stays on, so it uses noticeably more battery. The first time, allow **Workouts** when Health asks. Release and App Store builds leave the switch out, because App Review rejects workout sessions in apps that are not for workouts.

### Permissions

On first launch OldSkool asks for:

- **Health**: steps, heart rate and activity. Without it, those rows show `--`.
- **Location**: for the local temperature. Without it, `TEMP` shows `?`.

You can change these later in the Watch's **Settings > Privacy & Security**. Health data never leaves the watch; see the [privacy policy](PRIVACY.md).

### Without your iPhone

OldSkool runs entirely on the watch. Health data, battery and location come from the watch itself. Weather and stock prices need an internet connection: through your iPhone when it is nearby, or the watch's own Wi-Fi or cellular when it is not. Offline, those rows keep their last values.

## Building from source

### Requirements

- An Apple Developer account (needed for HealthKit and WeatherKit)
- Xcode 27 or later. Xcode can only install on a watch running a watchOS version it supports, so update Xcode when your watch updates.
- An Apple Watch paired with an iPhone, or the watchOS simulator

The deployment target is watchOS 9. It has been tested on watchOS 27.2 on an Apple Watch Series 11.

### 1. Set up signing

1. Open `OldSkool.xcodeproj`.
2. Select the **OldSkool Watch App** target, then **Signing & Capabilities**, and choose your team. Change the bundle identifier from `io.gamu.OldSkool.watchkitapp` to one of your own if needed.
3. In [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/identifiers), open the app's identifier and enable **WeatherKit** on **both** the **Capabilities** and **App Services** tabs. Without App Services, Apple rejects weather requests and `TEMP` shows `?`. It can take up to 30 minutes to take effect.

### 2. Run in the simulator

Select the **OldSkool Watch App** scheme and an Apple Watch simulator, then **Product > Run**. Weather needs WeatherKit set up as above, and the simulator has no real health data, so those rows show `--`.

### 3. Run on your watch

1. Connect the paired iPhone to your Mac and unlock it.
2. On the watch, turn on **Settings > Privacy & Security > Developer Mode**. The watch restarts; confirm when asked.
3. In Xcode, open **Window > Devices and Simulators** and wait for the watch to finish preparing.
4. Choose your watch as the run destination and click **Run**. Keep the watch unlocked and on its charger; installs over Wi-Fi can take a few tries.

From the command line:

```bash
# Build and install (replace <watch-udid> with the ID from `xcrun devicectl list devices`)
xcodebuild -project OldSkool.xcodeproj -scheme "OldSkool Watch App" \
  -destination "id=<watch-udid>" -derivedDataPath build -allowProvisioningUpdates build
xcrun devicectl device install app --device <watch-udid> "build/Build/Products/Debug-watchos/OldSkool Watch App.app"
xcrun devicectl device process launch --device <watch-udid> io.gamu.OldSkool.watchkitapp

# Take a screenshot of the watch
xcrun devicectl device capture screenshot --device <watch-udid> --destination watch.png
```

### Tests

```bash
xcodebuild -project OldSkool.xcodeproj -scheme "OldSkool Watch App" \
  -destination "platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)" \
  -only-testing:"OldSkool Watch AppTests" test
```

### Recording the walkthrough

`walkthrough.gif` is recorded in the simulator with sample data. To record it again after changing the app (needs `brew install ffmpeg`):

```bash
Tools/record_walkthrough.sh
```

It runs `WalkthroughUITests`, which launches the app with `--demo` (Debug builds only: sample values, no permission prompts), records the simulator, and writes `walkthrough.gif`.

The App Store screenshots in `screenshots/` are taken the same way with `Tools/take_screenshots.sh` (`ScreenshotUITests`, 46mm simulator, without the Always on switch).

### Troubleshooting

| Problem | Fix |
|---------|-----|
| `TEMP` shows `?` | Enable WeatherKit under **App Services** as well as **Capabilities** (see step 1), or allow location access |
| "Could not support development" when installing | Your watchOS is newer than Xcode supports. Update Xcode. |
| "The operation failed because Developer Mode is disabled" | Turn on Developer Mode on the watch (step 3.2) |
| "Device was not, or could not be, unlocked" | Unlock the watch and try again |
| "This provisioning profile cannot be installed on this device" | Build with the watch as the destination so Xcode registers it, or use `-allowProvisioningUpdates` |

## Project structure

```
OldSkool Watch App/
├── ContentView.swift          Main terminal screen, refresh schedule
├── Models/                    Row protocol, row types, saved layout and its limits
├── Views/Settings/            Row list, add row, row editor
├── Views/Widgets/             One file per row type
└── Services/                  HealthKit, WeatherKit, stock prices, complication data
OldSkoolWidgets/               Complications (WidgetKit extension)
Shared/                        Theme and complication data, used by both targets
OldSkool Watch AppTests/       Unit tests (Swift Testing)
OldSkool Watch AppUITests/     Walkthrough recording, App Store screenshots
Tools/make_app_icon.py         Draws the app icon
Tools/record_walkthrough.sh    Records walkthrough.gif
Tools/take_screenshots.sh      Takes the App Store screenshots
```

## Credits

Inspired by [TermiWatch](https://github.com/kuglee/TermiWatch) by kuglee. Stock prices come from Yahoo Finance and weather from Apple Weather; both are credited in Settings > Data.

Releasing on the App Store: see [docs/APP_STORE.md](docs/APP_STORE.md).

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

Copyright (c) 2025 Nick Conolly
