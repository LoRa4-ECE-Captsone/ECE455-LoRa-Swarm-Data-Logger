/*
 * battery_voltage_example.ino
 * Reads the 6 V SLA battery voltage through the charger board's VBAT_SENSE divider.
 *
 * STATUS: EXAMPLE ONLY. This sketch has NOT been run on the hardware yet.
 *         The charger board was not connected to the node when this was written.
 *
 * Wiring:
 *   Charger board VBAT_SENSE (junction of R3 and R4)  ->  RAK19001 pin WB_A1
 *   Charger board ground                              ->  RAK19001 GND
 *
 * Divider: R2 + R3 = 20 kohm on top, R4 = 10 kohm on the bottom, so the pin sees Vbat / 3.
 *   7.5 V battery -> 2.5 V at the pin (below the 3.3 V limit of the WisBlock cores).
 *
 * Board support: RAKwireless WisBlock (RAK4631 or RAK11310). WB_A1 is defined by the board package.
 */

const float DIVIDER_RATIO = 3.0;     // (R2 + R3 + R4) / R4
const int   ADC_BITS      = 12;
const float ADC_COUNTS    = 4096.0;

#if defined(NRF52_SERIES)
  const float ADC_REF_VOLTS = 3.0;   // RAK4631: internal 3.0 V reference
#else
  const float ADC_REF_VOLTS = 3.3;   // RAK11310 (RP2040): 3.3 V reference
#endif

float readBatteryVolts() {
  long sum = 0;
  for (int i = 0; i < 16; i++) {     // average 16 samples to reduce noise
    sum += analogRead(WB_A1);
    delay(2);
  }
  float pinVolts = (sum / 16.0) * ADC_REF_VOLTS / ADC_COUNTS;
  return pinVolts * DIVIDER_RATIO;
}

void setup() {
  Serial.begin(115200);
#if defined(NRF52_SERIES)
  analogReference(AR_INTERNAL_3_0);
#endif
  analogReadResolution(ADC_BITS);
}

void loop() {
  float vbat = readBatteryVolts();
  Serial.print("Battery: ");
  Serial.print(vbat, 2);
  Serial.println(" V");
  // Rough guide for a resting 6 V SLA: 6.4 V full, 6.1 V about half, 5.9 V empty.
  delay(5000);
}
