# OldSkool

A retro terminal for your wrist: an Apple Watch app that shows the time, health, weather and stock prices as green-on-black command-line output.

OldSkool turns your watch into a terminal. Each line is a prompt, a short label and a value, like `>STEP 👣 7377`, in a monospaced font on a black screen. Choose which lines appear and in what order, from the time and date to battery, temperature, steps, heart rate, activity rings, stock prices and the watchOS version. Put them on your watch face as complications too.

**It runs entirely on the watch.** There is no iPhone companion app to install, and nothing to set up on the phone. Install OldSkool on the watch, set it up there, and it keeps working when your iPhone is out of range: health data, battery and location come from the watch itself, and weather and stock prices load over the watch's own Wi-Fi or cellular connection.

<p>
  <img src="oldskool.png" alt="OldSkool on Apple Watch" width="260">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="walkthrough.gif" alt="Opening Settings, moving the heart rate row up and adding a System row" width="260">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="icon.png" alt="The OldSkool app icon: a green > prompt and a white cursor" width="260">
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
- **Always on**: dims instead of disappearing when you lower your wrist, for up to an hour (see [Always on](#always-on))
- **Live data**: refreshes when you raise your wrist and every five minutes while open
- **Private**: no account, no analytics, no ads; health data never leaves the watch
- **Honest values**: shows `--` when there is no data, never made-up numbers
- **Standalone**: a watch-only app with no iPhone companion app; it keeps working away from your phone

## Rows

| Row | Shows | Example | Source |
|-----|-------|---------|--------|
| `TIME` | Current time, in the watch's 12- or 24-hour format | `4:06 pm`, `16:06` | Watch clock |
| `DATE` | Today's date | `Dec 06` | Watch clock |
| `BATT` | Battery level, and whether it is charging | `60%`, `85% (charging)` | Watch |
| `TEMP` | Current temperature, in your region's unit | `29°C` | Apple Weather, using the watch's location |
| `STEP` | Steps today | `7377` | Health |
| `BEAT` | Latest heart rate | `90bpm` | Health |
| `ACTV` | Active calories / exercise minutes / stand hours today | `475/30/9` | Health |
| Ticker, e.g. `AXQ` | Latest price | `$2.42` | Yahoo Finance |
| `SYS` | watchOS version | `wOS27.2.1` | Watch |

Each row appears at most once, except stocks (up to four). A stock's label is its ticker up to the first dot, cut to four letters: `AXQ.AX` shows as `AXQ`. Prices have two decimals and are in the exchange's own currency (Australian dollars for `.AX` tickers), always shown with `$`.

### Reading the screen

| You see | It means |
|---------|----------|
| `...` | Loading |
| `--` | No data: Health access not allowed, nothing recorded today yet, or a stock price that could not be loaded (unknown ticker or no connection) |
| `?` | The weather request failed: no connection, no location access, or WeatherKit not set up (see [Troubleshooting](#troubleshooting)) |
| Dimmed rows | Your wrist is down; raise it to brighten and refresh |

OldSkool never fills in made-up numbers. Weather and stock prices are fetched at most once every five minutes; a row that has not loaded tries again after a minute.

## Using OldSkool

### Configure rows

**Long press anywhere** on the main screen to open Settings.

- **Reorder**: hold a row and drag it, or open the row and tap **Move up** or **Move down**
- **Remove**: swipe a row to the left, or open it and tap **Remove**
- **Add**: tap **Add row** and choose a type. Types already shown are not offered, and **Add row** is unavailable once you have 10 rows.
- **Add a stock**: choose **Stock** and enter a Yahoo Finance ticker, e.g. `AAPL`, or `BHP.AX` for ASX stocks (search [Yahoo Finance](https://finance.yahoo.com) if unsure). Up to four.
- **Change a ticker**: open the stock row and edit its ticker
- **Reset**: tap **Reset rows** at the bottom to go back to the default rows and order

The count under the list shows how many of the 10 rows you are using. Changes apply straight away, and removed rows stop fetching data.

### Complications

OldSkool's rows can sit on your watch face. Each rectangular complication shows three rows, in the order set in the app: **Rows 1–3**, **Rows 4–6** and **Rows 7–9**, plus **Row 10** for a tenth row. A round `>_` complication, listed as **OldSkool**, just opens the app. The rectangular ones also work in the **Smart Stack**: turn the Digital Crown on the watch face, then hold the stack and tap **+** to add one.

1. Long press the watch face and tap **Edit** (or add a new face, such as **Modular Duo**, which has two large slots).
2. Swipe to the complications screen, tap a large slot and choose **OldSkool > Rows 1–3**.
3. Choose a full-colour option for the face, if it has one, to keep the green and yellow.

`TIME` and `DATE` update every minute. Other rows update when OldSkool refreshes, either when you open it or in the background, so they can be up to an hour old. A complication with no rows to show, because you have fewer rows or OldSkool has not run yet, shows `>_` and a hint such as `Add rows 4+ in OldSkool`.

### Always on

With OldSkool open, lowering your wrist dims the screen and keeps the rows visible. By default watchOS returns to the watch face after 2 minutes. To keep OldSkool up for longer:

1. On your iPhone, open the **Watch** app.
2. Go to **General > Return to Clock** (on some versions, **Clock > Return to Clock**).
3. Tap **OldSkool** and choose **After 1 hour**.

An hour is the longest watchOS allows. **Personal builds** (the Debug configuration, which is what Xcode's Run uses) also have an **Always on** switch in Settings. It keeps OldSkool on screen indefinitely by running a workout session: no workouts are saved, but the heart-rate sensor stays on, so it uses noticeably more battery. The first time, allow **Workouts** when Health asks. Release and App Store builds leave the switch out, because App Review rejects workout sessions in apps that are not for workouts. Personal builds also log the battery level once a minute to `Documents/battery.csv` in the app's container, for comparing battery use with the switch on and off.

### Permissions

On first launch OldSkool asks for:

- **Health**: steps, heart rate and activity. Without it, those rows show `--`.
- **Location**: for the local temperature. Without it, `TEMP` shows `?`.

You can change these later in the Watch's **Settings > Privacy & Security**.

### Privacy

OldSkool has no account, analytics, ads or server of its own, and collects nothing.

- **Health data** is read on the watch and shown on screen. It never leaves the watch, and OldSkool never writes to Health.
- **Location** is used at low accuracy (about a kilometre) and sent to Apple Weather only to get the temperature.
- **Stock tickers** are sent to Yahoo Finance to get prices, along with your IP address, as with any web request.
- **Settings** stay on the watch.

### Without your iPhone

OldSkool runs entirely on the watch. Health data, battery and location come from the watch itself. Weather and stock prices need an internet connection: through your iPhone when it is nearby, or the watch's own Wi-Fi or cellular when it is not. With no connection at all, `TEMP` shows `?` and stocks show `--` until it returns.

## Building from source

### Requirements

- An Apple Developer account (needed for HealthKit and WeatherKit)
- Xcode 27 or later. Xcode can only install on a watch running a watchOS version it supports, so update Xcode when your watch updates.
- An Apple Watch paired with an iPhone, or the watchOS simulator

The deployment target is watchOS 9. It has been tested on watchOS 27.2 on an Apple Watch Series 11.

### Make shortcuts

A `Makefile` wraps the commands below. Run `make` to list them:

| Command | Does |
|---------|------|
| `make build` | Build for the simulator (Debug) |
| `make release` | Build the Release configuration for devices, as the App Store gets it |
| `make install` | Build the personal build, install it on your watch and launch it. Uses the first paired watch, or `make install WATCH=<udid>`; retries if the watch is briefly unreachable |
| `make test` | Unit tests in the simulator |
| `make ui-test` | UI tests in the simulator (not the walkthrough recording) |
| `make check` | `build` then `test` |
| `make gif` | Record `walkthrough.gif` (needs ffmpeg) |
| `make icon` | Redraw the app icon and `icon.png` (needs Pillow) |
| `make clean` | Remove the `build` folder |

Tests use the Apple Watch Series 11 (46mm) simulator; choose another with `SIMULATOR="Apple Watch Series 10 (46mm)"`. Signing still has to be set up first (step 1).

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

From the command line (or just `make install`):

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

`make test`, or:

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

### Troubleshooting

Using the app:

| Problem | Fix |
|---------|-----|
| OldSkool goes back to the watch face after a couple of minutes | Set **Return to Clock** to 1 hour for OldSkool (see [Always on](#always-on)) |
| `STEP`, `BEAT` or `ACTV` show `--` | Allow Health access in the Watch's **Settings > Privacy & Security > Health > OldSkool**, or wear the watch for a while so there is data today |
| A stock shows `--` | Check the ticker on [Yahoo Finance](https://finance.yahoo.com); ASX stocks need `.AX`. Stocks also need an internet connection. |
| Complications show old values | Open OldSkool once; watchOS decides how often it refreshes in the background |
| Settings will not open | Press and hold anywhere on the main screen for about a second |

Building and installing:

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
└── Services/                  HealthKit, WeatherKit, stock prices, complication data;
                               Always on and battery log (personal builds), sample data (--demo)
OldSkoolWidgets/               Complications (WidgetKit extension)
Shared/                        Theme and complication data, used by both targets
OldSkool Watch AppTests/       Unit tests (Swift Testing)
OldSkool Watch AppUITests/     Walkthrough recording
Tools/make_app_icon.py         Draws the app icon
Tools/make_icon_card.py        Draws icon.png for this README
Tools/install_on_watch.sh      Builds and installs on your watch (make install)
Tools/record_walkthrough.sh    Records walkthrough.gif
Makefile                       Shortcuts: run make for the list
```

## Credits

Inspired by [TermiWatch](https://github.com/kuglee/TermiWatch) by kuglee. Stock prices come from Yahoo Finance and weather from Apple Weather.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

Copyright (c) 2025 Nick Conolly
