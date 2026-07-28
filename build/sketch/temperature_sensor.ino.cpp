#include <Arduino.h>
#line 1 "/Users/maddoxsciuchetti/Documents/Temperature Sensor/temperature_sensor/temperature_sensor.ino"
const int sensorPin = A0;
const float baselineTemp = 28.0;

#line 4 "/Users/maddoxsciuchetti/Documents/Temperature Sensor/temperature_sensor/temperature_sensor.ino"
void setup();
#line 13 "/Users/maddoxsciuchetti/Documents/Temperature Sensor/temperature_sensor/temperature_sensor.ino"
void loop();
#line 4 "/Users/maddoxsciuchetti/Documents/Temperature Sensor/temperature_sensor/temperature_sensor.ino"
void setup() {
  Serial.begin(9600);

  for (int pinNumber = 2; pinNumber < 5; pinNumber++) {
    pinMode(pinNumber, OUTPUT);
    digitalWrite(pinNumber, LOW);
  }
}

void loop() {
  int sensorVal = analogRead(sensorPin);
  Serial.print("Sensor Value: ");
  Serial.print(sensorVal);

  float voltage = (sensorVal / 1024.0) * 5.0;
  Serial.print(", Volts: ");
  Serial.print(voltage);

  float temperature = (voltage - 0.5) * 100.0;
  Serial.print(", degrees C: ");
  Serial.println(temperature);

  if (temperature < baselineTemp + 2) {
    digitalWrite(2, LOW);
    digitalWrite(3, LOW);
    digitalWrite(4, LOW);
  } else if (temperature < baselineTemp + 4) {
    digitalWrite(2, HIGH);
    digitalWrite(3, LOW);
    digitalWrite(4, LOW);
  } else if (temperature < baselineTemp + 6) {
    digitalWrite(2, HIGH);
    digitalWrite(3, HIGH);
    digitalWrite(4, LOW);
  } else {
    digitalWrite(2, HIGH);
    digitalWrite(3, HIGH);
    digitalWrite(4, HIGH);
  }

  delay(1);
}

