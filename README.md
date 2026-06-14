# iotdev

Simple Flutter simulator for a home automation bulb control app.

Current goal:

`App -> MCU -> Relay -> Power -> Bulb`

You do not need real hardware yet. This project lets you test the app flow first using a simulator UI.

## What this app does now

- Simulates connecting a virtual MCU
- Simulates turning a bulb on and off
- Shows the bulb state visually

## Step by step

1. Make sure Flutter is installed.
2. Open this project in terminal.
3. Run:

```bash
flutter pub get
```

4. Check available devices:

```bash
flutter devices
```

5. Start the app on one device:

```bash
flutter run
```

If you want Chrome:

```bash
flutter run -d chrome
```

If you want macOS desktop:

```bash
flutter run -d macos
```

## How to test the simulator

1. Press `Connect`
2. Turn on `Bulb Power`
3. The bulb icon should glow
4. Turn it off again
5. Press `Disconnect`

This is enough to test your app-side logic before buying Arduino or relay hardware.

## Can this be done fully from CLI?

Yes.

Useful commands:

```bash
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

## Added Arduino simulator workflow

There is now a starter Arduino simulation folder at:

`arduino/wokwi_bulb_demo`

This gives you a practical no-hardware flow:

1. Build app ideas in Flutter or with Codex
2. Write Arduino logic in `arduino/wokwi_bulb_demo/wokwi_bulb_demo.ino`
3. Simulate the board and wiring in `Wokwi`
4. Move to real modules later

What is included:

- a simple Arduino Uno bulb-control sketch
- Wokwi wiring for a virtual bulb and manual button
- serial commands that simulate app/cloud control

Useful commands after Arduino core setup:

```bash
arduino-cli version
arduino-cli board list
arduino-cli compile --fqbn arduino:avr:uno arduino/wokwi_bulb_demo
```

Wokwi use:

1. Open `https://wokwi.com/`
2. Create an Arduino Uno project
3. Copy `arduino/wokwi_bulb_demo/wokwi_bulb_demo.ino`
4. Copy `arduino/wokwi_bulb_demo/diagram.json`
5. Start the simulator and use Serial Monitor

Serial test commands:

- `ON`
- `OFF`
- `TOGGLE`
- `STATUS`

## Later when you buy hardware

The next real setup will usually be:

1. Flutter app sends command
2. MCU receives command over Wi-Fi or Bluetooth
3. MCU drives relay
4. Relay switches AC bulb

Good beginner MCU choices:

- ESP32
- ESP8266

These are usually easier than a basic Arduino board for phone-controlled home automation, because Wi-Fi is built in.

## Important safety note

Do not connect mains AC power directly until you understand relay wiring and electrical safety. For first hardware testing, use low-voltage simulation or get help from someone experienced.
