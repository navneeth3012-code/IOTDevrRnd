# Wokwi Bulb Demo

This folder gives you a no-hardware Arduino simulation starter.

Flow:

`Codex/app idea -> Arduino sketch -> Wokwi simulation -> real hardware later`

## What it simulates

- `Arduino Uno`
- one virtual `relay output` represented by a yellow LED bulb
- one `manual override button`
- serial commands that act like app commands

## Files

- `wokwi_bulb_demo.ino`: Arduino C/C++ logic
- `diagram.json`: Wokwi wiring layout
- `wokwi.toml`: Wokwi build metadata for CLI/editor integrations

## How to use in Wokwi

1. Open `https://wokwi.com/`
2. Create a new Arduino Uno project
3. Replace the generated `sketch.ino` with this folder's `wokwi_bulb_demo.ino`
4. Replace the generated `diagram.json` with this folder's `diagram.json`
5. Start the simulator
6. Open the Serial Monitor

## Serial commands

- `ON`
- `OFF`
- `TOGGLE`
- `STATUS`

These commands simulate the app or cloud sending control messages to the Arduino.

## Manual testing

- Click the green button to simulate a local manual switch
- The yellow LED acts as the controlled bulb/load
- The Uno built-in LED mirrors the same state

## Real hardware path later

When you move to hardware, the normal replacement is:

- yellow LED -> relay module input/output flow
- Arduino Uno -> ESP32 or your final controller
- serial command -> Wi-Fi, Bluetooth, MQTT, HTTP, or local automation protocol
