###### Author: Kazi Rasheeq -Ur- Rahman Niloy
###### Department: Electrical & Electronic Engineering (MAK-18)
###### University: Bangladesh Army International University of Science & Technology (BAIUST)

# Voice Noise Analyzer

A MATLAB-based Digital Signal Processing (DSP) application for analyzing unwanted noise in voice signals using time-domain and frequency-domain analysis.

## Overview

This project investigates how unwanted noise affects a voice signal and how the noise characteristics can be identified from its frequency spectrum.Basically first add voice signal added through mic or recorded file.Then add noise using voice noise or white noise or sin noise or both mixed . After all we need to analysis the both signal and compare and do the FFT to compare both signal representation in TIME & FREQUENCY Domain. 

The application allows a user to:

* Record or load a clean voice signal
* Generate, record, or load a noise signal
* Combine the voice and noise at a controllable level
* Compare clean and noisy signals in the time domain
* Calculate and visualize FFT-based frequency spectra
* Analyze spectral differences between clean and noisy signals
* Identify frequency regions associated with possible noise or interference
* Play back the clean, noise, and noisy signals

The project was developed as a practical application of fundamental DSP concepts including sampling, signal normalization, FFT, frequency-domain analysis, and spectral comparison.

## Motivation

Noise is an unavoidable part of many real-world audio and communication systems. Looking at a signal only in the time domain does not always make it easy to determine what type of interference is present.

This project uses frequency-domain analysis to make the characteristics of unwanted components more visible. By comparing the spectrum of a clean signal with that of the corresponding noisy signal, frequency regions with significant changes can be investigated.

## Main DSP Concepts

The project demonstrates:

* Time-domain signal representation
* Sampling frequency
* Signal normalization
* Additive noise
* White noise
* Sinusoidal interference
* Fast Fourier Transform (FFT)
* Magnitude spectrum
* Decibel representation
* Spectral comparison
* Broadband and narrowband noise characteristics
* Signal resampling

## System Workflow

```text
Clean Voice
     │
     ▼
Record / Load
     │
     ▼
Preprocessing
     │
     ├───────────────┐
     │               │
     ▼               ▼
Voice Signal      Noise Signal
                     │
              Generate / Record /
                    Load
                     │
                     ▼
              Noise Alignment
                     │
                     ▼
               Signal Mixing
                     │
                     ▼
              Clean + Noisy
                  Signals
                     │
          ┌──────────┴──────────┐
          ▼                     ▼
    Time-Domain             FFT Analysis
      Analysis                   │
                                ▼
                         Spectral Comparison
                                │
                                ▼
                       Noise Frequency Regions
```
## VOICE INPUT
Voice added through microphone!!. We can also add noise through recorded files.
<img width="1920" height="1032" alt="Capture" src="https://github.com/user-attachments/assets/9c4f5ef4-dc12-465e-9285-6864c69218e3" />

## Noise Generation

The application supports three synthetic noise options:

1. White noise
2. Sinusoidal noise
3. Combined white and sinusoidal noise
## WHITE NOISE
<img width="1920" height="1033" alt="3" src="https://github.com/user-attachments/assets/5fb5ee06-771f-43bc-9020-a73ccd516434" />

## SINUSOIDAL NOISE
<img width="1920" height="1031" alt="SINE" src="https://github.com/user-attachments/assets/68331eb8-3af4-40d5-a4d3-a718063b2715" />

## COMBINED WHITE & SINUSOIDAL NOISE
<img width="1920" height="1032" alt="4" src="https://github.com/user-attachments/assets/4cbc146f-7755-476d-8ef9-babc0b434893" />

For sinusoidal interference, the user can specify the tone frequency.

The generated noise is normalized before being mixed with the voice signal.

## Frequency-Domain Analysis

The application calculates the FFT of both the clean and noisy signals.

The magnitude spectra are converted to decibels and displayed for comparison.

A difference spectrum is also calculated:

```text
Difference Spectrum = Noisy Spectrum - Clean Spectrum
```

Frequency regions where the difference exceeds a statistical threshold are marked as potential noise-dominated regions.

The current implementation uses the mean and standard deviation of the spectral difference to define the detection threshold.

## Results

The application provides four main analysis views:

* Clean vs. noisy signal in the time domain
* Zoomed time-domain comparison
* Clean vs. noisy frequency spectra
* Difference spectrum showing potential noise components

## RESULT WITH BOTH FFT IN TIME & FREQUENCY DOMAIN
<img width="1920" height="1032" alt="6" src="https://github.com/user-attachments/assets/9ca39e5f-ee12-4be1-9128-35456c93c63c" />


A narrow spectral increase can indicate a localized interference component, while changes spread over a larger portion of the spectrum may indicate broadband noise.

## Technologies

* MATLAB
* MATLAB App Designer UI components
* FFT
* Digital Signal Processing
* Audio signal processing

## MATLAB Requirements

The project requires a MATLAB installation capable of running the App Designer UI components.

The signal resampling function uses MATLAB's `resample` function when available. A linear-interpolation fallback is included for environments where the Signal Processing Toolbox is unavailable.

## How to Run

1. Clone or download the repository.
2. Open MATLAB.
3. Add the project folder to the MATLAB path.
4. Open `voice_noise_analyzer_app.m`.
5. Run:

```matlab
voice_noise_analyzer_app
```

6. Load or record a voice signal.
7. Generate, record, or load a noise signal.
8. Select the desired noise mixing level.
9. Run the analysis.
10. Compare the time-domain and frequency-domain results.

## Limitations

The current version is intended primarily as an educational DSP analysis tool.

The noise detector identifies frequency regions with significant spectral differences, but it does not perform advanced source separation or automatic speech enhancement.

The detected frequency should therefore be interpreted as an indication of possible interference rather than a definitive classification of the noise source.

## Future Improvements

Possible extensions include:

* Automatic noise filtering
* Band-pass and notch filtering
* Signal-to-noise ratio (SNR) estimation
* Spectrogram-based analysis
* Short-Time Fourier Transform (STFT)
* Automatic noise classification
* Adaptive noise cancellation
* Quantitative comparison before and after filtering
* Voice-quality evaluation
* Real-time audio processing

## Author

**Kazi Rasheeq -Ur- Rahman Niloy**

Department:Electrical and Electronic Engineering (EEE)
University: Bangladesh Army International University of Science & Technology (BAIUST)
This project was developed as a Digital Signal Processing project to apply frequency-domain analysis to a practical audio-signal problem.
