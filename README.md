# Gait Frequency Learning

This project uses an adaptive frequency oscillator to learn how fast a person is walking, directly from accelerometer data and while the data is coming in. Along with the frequency, it also learns the amplitude, phase and offset of the walking signal.

To check that it works, I compared the frequency it learned with the main peak from an FFT of the same data.

## How it works

- The accelerometer data is resampled to 200 Hz
- A set of oscillators share one frequency, and each step nudges the frequency, phases and amplitudes so the learned signal gets closer to the real one
- Once it settles, the learned frequency is compared with the FFT result

## Files

- `Code/accel_data` is the Arduino code that records the accelerometer (KXTJ3-1057)
- `Code/Code.m` has the oscillator and the FFT check
- `Code/accel_data.csv` is the recorded data

AI for Robotics course project, BITS Pilani (September 2026)
