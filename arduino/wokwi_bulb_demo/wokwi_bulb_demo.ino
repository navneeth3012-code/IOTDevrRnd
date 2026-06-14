const int relayPin = 8;
const int statusLedPin = LED_BUILTIN;
const int manualButtonPin = 2;

bool bulbOn = false;
bool lastButtonReading = HIGH;
unsigned long lastDebounceTime = 0;
const unsigned long debounceDelayMs = 40;

void setBulbState(bool nextState) {
  bulbOn = nextState;
  digitalWrite(relayPin, bulbOn ? HIGH : LOW);
  digitalWrite(statusLedPin, bulbOn ? HIGH : LOW);

  Serial.print("Bulb state: ");
  Serial.println(bulbOn ? "ON" : "OFF");
}

void handleSerialCommand(String command) {
  command.trim();
  command.toUpperCase();

  if (command == "ON") {
    setBulbState(true);
    return;
  }

  if (command == "OFF") {
    setBulbState(false);
    return;
  }

  if (command == "TOGGLE") {
    setBulbState(!bulbOn);
    return;
  }

  if (command == "STATUS") {
    Serial.print("STATUS ");
    Serial.println(bulbOn ? "ON" : "OFF");
    return;
  }

  Serial.println("Unknown command. Use ON, OFF, TOGGLE, or STATUS.");
}

void setup() {
  pinMode(relayPin, OUTPUT);
  pinMode(statusLedPin, OUTPUT);
  pinMode(manualButtonPin, INPUT_PULLUP);

  Serial.begin(115200);
  while (!Serial) {
    ;  // Wait for the serial monitor in simulator-friendly environments.
  }

  setBulbState(false);
  Serial.println("Wokwi bulb demo ready.");
  Serial.println("Send ON, OFF, TOGGLE, or STATUS in Serial Monitor.");
}

void loop() {
  if (Serial.available() > 0) {
    String command = Serial.readStringUntil('\n');
    handleSerialCommand(command);
  }

  const bool reading = digitalRead(manualButtonPin);
  if (reading != lastButtonReading) {
    lastDebounceTime = millis();
    lastButtonReading = reading;
  }

  if (millis() - lastDebounceTime > debounceDelayMs && reading == LOW) {
    setBulbState(!bulbOn);
    while (digitalRead(manualButtonPin) == LOW) {
      delay(5);
    }
  }
}
