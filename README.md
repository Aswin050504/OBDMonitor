# Real-Time Panic Acceleration Detection System
### Using OBD-II Sensor Data and Android

---

I built this project as part of my final year work. The idea came from wanting to do something actually useful — a lot of road accidents happen because of sudden aggressive driving and nobody really knows it's happening until it's too late. So I made an Android app that connects to the car's OBD port, reads live sensor data, and warns the driver the moment it detects panic acceleration.

---

## What it does

The app connects to an OBD-II board via Bluetooth. Once connected, it reads engine data 4 times every second — things like throttle position, engine load, RPM, and speed. It runs all of that through a detection algorithm I wrote, and if it notices the throttle is being pressed down too hard too fast, it fires an alert on the screen immediately. There are two levels — a yellow warning for aggressive driving and a red danger alert with vibration for full panic acceleration.

There's also a built-in simulator so you can test everything without needing the actual hardware plugged in. You just tap the PANIC button on screen and it simulates someone flooring the accelerator.

---

## Hardware I used

- **OBD Simulator-B-V1.5** — this is the main board with physical knobs for each sensor (RPM, speed, throttle, coolant temp etc.)
- **ELM327 Bluetooth dongle** — the small blue adapter that sits on top of the board and handles the Bluetooth connection to the phone

The board connects to the phone over classic Bluetooth using the SPP protocol, which is what all ELM327 adapters use.

---

## Tech stack

- **Language:** Kotlin
- **Platform:** Android
- **Bluetooth:** Classic Bluetooth SPP (Serial Port Profile)
- **OBD communication:** ELM327 AT command protocol
- **Charts:** MPAndroidChart library for the live throttle/load graph
- **Background work:** Kotlin Coroutines — polls data every 250ms without freezing the UI

---

## How the detection algorithm works

Every 250ms the app gets a fresh reading from the board. The algorithm looks at the last 2 throttle readings and calculates how fast the throttle changed — this is called the Rate of Change (ROC), measured in %/second.

The idea is that normal driving has a slow, gradual throttle change. Panic acceleration is when someone suddenly slams the pedal down — the throttle jumps from low to high very quickly, giving a high ROC. When that happens alongside high engine load, the alert fires.

| Alert | What triggers it |
|---|---|
| ⚠️ WARNING (orange) | Throttle ROC >= 15%/s and Engine Load >= 50% |
| 🚨 DANGER (red + vibration) | Throttle ROC >= 20%/s and Engine Load >= 60% and Speed >= 10 km/h |

There's also a secondary check — if RPM goes above 3500 and throttle is over 60% with a high ROC, it fires a danger alert even if speed is low. This catches rev-banging situations.

After an alert fires there's a 3 second cooldown so it doesn't spam the driver repeatedly.

---

## Project structure

```
app/src/main/java/com/obdmonitor/
│
├── bluetooth/
│   ├── BluetoothOBDManager.kt      handles the raw BT socket connection
│   └── ELM327Protocol.kt           sends AT commands and reads PID responses
│
├── service/
│   ├── OBDService.kt               background service, polls data every 250ms
│   └── OBDSimulator.kt             generates fake driving data for testing
│
├── algorithm/
│   └── PanicDetectionAlgorithm.kt  the main detection logic
│
├── ui/
│   ├── MainActivity.kt             splash screen
│   ├── DevicePickerActivity.kt     lists paired BT devices to connect
│   ├── DashboardActivity.kt        main screen with live readings and chart
│   ├── DashboardViewModel.kt       holds UI state across screen rotations
│   ├── HistoryActivity.kt          shows list of all past alerts
│   └── AlertHistoryAdapter.kt      RecyclerView adapter for the history list
│
├── model/
│   ├── OBDData.kt                  data class holding one sensor reading
│   └── AlertEvent.kt               data class for one alert event
│
└── utils/
    └── AlertRepository.kt          in-memory store for alert history
```

---

## Screenshots

### Normal driving — live readings coming in
The dashboard shows all 6 sensor values updating in real time with the throttle and engine load chart below.

![Normal Driving](normal_driving.jpeg)

### Aggressive mode — values climbing
Engine load jumps to 48.6% and the chart shows both lines rising together.

![Aggressive Mode](aggressive_mode.jpeg)

### WARNING alert fired
Orange banner appears at the top — "Aggressive driving detected." Shows the exact throttle, load, speed and ROC values that triggered it.

![Warning Alert](warning_alert.jpeg)

### After the alert
Values start coming back down, the chart shows the full spike and recovery pattern.

![After Alert](after_alert.jpeg)

---

## How to run it

**If you have the OBD hardware:**
1. Power on the OBD Simulator board
2. Pair the blue ELM327 dongle on your phone via Bluetooth — PIN is 1234
3. Install the APK on your Android phone
4. Open the app — it shows a device picker screen
5. Tap OBDII from the list
6. Dashboard opens with live real data from the board

**If you don't have the hardware:**
1. Install the APK
2. On the device picker screen, tap "Use Simulator"
3. Dashboard opens with simulated driving data
4. Tap AGGRESSIVE or PANIC buttons to test the alerts

---

## Evaluation Form

If you're a tester or evaluator, please fill in this short form after using the app. It covers the UI design and how easy everything is to understand.

👉 **[Click here to open the Evaluation Form]([YOUR_GOOGLE_FORM_LINK_HERE](https://docs.google.com/forms/d/e/1FAIpQLSclmYkLUvn1-bm-SIsy-Sn7qlo_oDsKRqj_nAgBTdW1Yf4lUQ/viewform?usp=dialog))**

---

