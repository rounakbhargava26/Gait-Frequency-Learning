#include <Wire.h>
#include "kxtj3-1057.h"

#define SDApin 24
#define SCLpin 25

float sampleRate = 200; // HZ - Samples per second - 0.781, 1.563, 3.125, 6.25,
// 12.5, 25, 50, 100, 200, 400, 800, 1600Hz
// Sample rates ≥ 400Hz force High Resolution mode on
uint8_t accelRange = 8; // Accelerometer range = 2, 4, 8, 16g
bool highRes = false; // High Resolution mode on/off

KXTJ3 accelerometer(0x0E); // Address can be 0x0E or 0x0F

bool started = false; // Flag: has user sent the start signal?
unsigned long startTime = 0; // Timestamp when recording began
const unsigned long DURATION = 120000; // 120 seconds in milliseconds

void setup()
{
Serial.begin(115200);
delay(1000); // wait until serial is open

// Initialize the I2C library
Wire.setSDA(SDApin);
Wire.setSCL(SCLpin);
Wire.begin();

// Check if sensor is connected and initialize
if (accelerometer.begin(sampleRate, accelRange, highRes) == IMU_SUCCESS) {
Serial.println("IMU initialized.");
}
else {
Serial.println("Failed to initialize IMU.");
while(true); // stop running sketch if failed
}

Serial.println("Ready. Send 'S' in Serial Monitor to start 120-second recording.");
}

void loop()
{
// Wait for start signal
if (!started) {
if (Serial.available() > 0) {
char cmd = Serial.read();
if (cmd == 'S' || cmd == 's') {
started = true;
startTime = millis();
Serial.println("Started! Recording for 120 seconds...");
}
}
return; // Do nothing until started
}

// Check if 120 seconds have elapsed
unsigned long elapsed = millis() - startTime;
if (elapsed >= DURATION) {
Serial.println("120 seconds complete. Recording stopped.");
Serial.println("Send 'S' again to restart.");
started = false; // Reset so user can start again
return;
}

// Print acceleration data with elapsed time
Serial.print("T: ");
Serial.print(elapsed / 1000.0, 1); // seconds elapsed
Serial.print("s\t");
Serial.print("X: ");
Serial.print(accelerometer.axisAccel(X), 3);
Serial.print("\t");
Serial.print("Y: ");
Serial.print(accelerometer.axisAccel(Y), 3);
Serial.print("\t");
Serial.print("Z: ");
Serial.println(accelerometer.axisAccel(Z), 3);
}