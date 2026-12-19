#include <Arduino.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

const int ADC_pin = 15;
int sensor_reading = 0;
float analog_voltage;

Adafruit_SSD1306 display = Adafruit_SSD1306(128, 64, &Wire, -1);

void setup()
{
  Serial.begin(115200);

  if (!display.begin(SSD1306_SWITCHCAPVCC, 0x3C))
  {
    Serial.println(F("SSD1306 allocation failed"));
    for (;;)
      ;
  }
  delay(2000);
  display.clearDisplay();
  display.setTextColor(WHITE);
}

void loop()
{
  display.setCursor(0, 0);
  display.setTextSize(1);
  display.clearDisplay();

  sensor_reading = analogRead(ADC_pin);
  Serial.print("ADC reading = ");
  Serial.println(sensor_reading);
  analog_voltage = sensor_reading * 3.3 / 4095;
  Serial.print("Volatge reading = ");
  Serial.println(analog_voltage);

  display.setTextSize(1);
  display.setCursor(0, 0);
  display.print("ADC reading: ");
  display.setTextSize(2);
  display.setCursor(0, 10);
  display.print(sensor_reading);

  display.setTextSize(1);
  display.setCursor(0, 35);
  display.print("Voltage: ");
  display.setTextSize(2);
  display.setCursor(0, 45);
  display.print(analog_voltage);
  display.print(" ");
  display.setTextSize(2);
  display.setCursor(60, 45);
  display.print("V");

  Serial.println();
  display.display();
  delay(1000);
}