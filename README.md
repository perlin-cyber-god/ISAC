# Communication Systems — ECE Knowledge Base

A continuously maintained reference connecting physical signals, sampling, data converters, quantization, digital telephony, and modern mixed-signal systems. Read Chapters 1–2 for intuition, Chapters 3–5 for mathematical and circuit foundations, and Chapters 6–8 for systems integration. Worked examples are theoretical calculations, not measured results.

**Created:** 2026-11-07. **Scope:** undergraduate ECE, with selected advanced extensions. The existing MATLAB programs and other projects in this directory are independent artifacts; this document does not claim to have validated them.

<!-- TOC:START -->
- [Conventions and Learning Map](#conventions-and-learning-map)
- [Chapter 1 — Evolution of Communication Systems](#chapter-1--evolution-of-communication-systems)
  - [1.1 Telegraph, Telephone, and Electrical Voice](#11-telegraph-telephone-and-electrical-voice)
  - [1.2 Why Exchanges Were Necessary](#12-why-exchanges-were-necessary)
  - [1.3 Long-Distance Analog Transmission and Noise](#13-long-distance-analog-transmission-and-noise)
  - [1.4 Digital Regeneration: The Three Rs](#14-digital-regeneration-the-three-rs)
  - [1.5 Multiplexing, PCM, and Milestones](#15-multiplexing-pcm-and-milestones)
  - [Lesson 1.7 — Companding and Speech Coding](#lesson-17--companding-and-speech-coding)
  - [Lesson 1.8 — DPCM, Delta Modulation and ADPCM](#lesson-18--dpcm-delta-modulation-and-adpcm)
  - [Lesson 1.9 — Pulse Modulation](#lesson-19--pulse-modulation)
  - [Lesson 1.10 — Line Coding and Clock Recovery](#lesson-110--line-coding-and-clock-recovery)
- [Chapter 2 — Audio Signals and Analog Transmission](#chapter-2--audio-signals-and-analog-transmission)
  - [2.1 Acoustic Pressure, Frequency, Amplitude, and Phase](#21-acoustic-pressure-frequency-amplitude-and-phase)
  - [2.2 Microphones: Converting Motion to Electricity](#22-microphones-converting-motion-to-electricity)
  - [2.3 Voltage, Current, and Transmission Lines](#23-voltage-current-and-transmission-lines)
  - [2.4 Noise, Distortion, SNR, and Decibels](#24-noise-distortion-snr-and-decibels)
  - [2.5 Why Traditional Telephone Speech Uses About 300–3400 Hz](#25-why-traditional-telephone-speech-uses-about-3003400-hz)
- [Mathematical Foundations for Digital Communication and DSP](#mathematical-foundations-for-digital-communication-and-dsp)
  - [MF.1 Complex Numbers, Geometry, and Euler's Formula](#mf1-complex-numbers-geometry-and-eulers-formula)
  - [MF.2 Sinusoids, Sampling, and Positive and Negative Frequencies](#mf2-sinusoids-sampling-and-positive-and-negative-frequencies)
  - [MF.3 Fourier Series and the Continuous-Time Fourier Transform](#mf3-fourier-series-and-the-continuous-time-fourier-transform)
  - [MF.4 DTFT, DFT, FFT, Bins, and Leakage](#mf4-dtft-dft-fft-bins-and-leakage)
  - [MF.5 Fourier Analysis in Audio, Receivers, and Radar](#mf5-fourier-analysis-in-audio-receivers-and-radar)
  - [MF.6 Bilateral Z-Transform, Complex z, and the ROC](#mf6-bilateral-z-transform-complex-z-and-the-roc)
  - [MF.7 Delay Theorem, Linearity, and Initial Conditions](#mf7-delay-theorem-linearity-and-initial-conditions)
  - [MF.8 LTI Filters, Convolution, Poles, Zeros, and Stability](#mf8-lti-filters-convolution-poles-zeros-and-stability)
  - [MF.9 Three Practical Filters Derived Completely](#mf9-three-practical-filters-derived-completely)
  - [MF.10 Sigma-Delta Noise Shaping, PDM, and CIC Filters](#mf10-sigma-delta-noise-shaping-pdm-and-cic-filters)
  - [MF.11 From Delay Equations to Synthesizable FPGA Logic](#mf11-from-delay-equations-to-synthesizable-fpga-logic)
  - [MF.12 MATLAB Laboratory and Interpretation Guide](#mf12-matlab-laboratory-and-interpretation-guide)
  - [MF.13 Mathematical Notation Cheat Sheet](#mf13-mathematical-notation-cheat-sheet)
  - [MF.14 Solved Numerical and Conceptual Problems](#mf14-solved-numerical-and-conceptual-problems)
  - [MF.15 Misconceptions, Formula Sheet, and Physical Summary](#mf15-misconceptions-formula-sheet-and-physical-summary)
- [Chapter 3 — Sampling Theory](#chapter-3--sampling-theory)
  - [3.1 Physical Sampling and Signal Domains](#31-physical-sampling-and-signal-domains)
  - [3.2 Sampling Theorem, History, and Boundary Conditions](#32-sampling-theorem-history-and-boundary-conditions)
  - [3.3 Ideal Impulse Sampling and Spectral Replication](#33-ideal-impulse-sampling-and-spectral-replication)
  - [3.4 Aliasing, Frequency Equivalence, and Folding](#34-aliasing-frequency-equivalence-and-folding)
  - [3.5 Worked Aliasing and Telephone Examples](#35-worked-aliasing-and-telephone-examples)
  - [3.6 Natural Sampling, Flat-Top Sampling, and Hold Response](#36-natural-sampling-flat-top-sampling-and-hold-response)
  - [3.7 Sample-and-Hold Circuit and Acquisition](#37-sample-and-hold-circuit-and-acquisition)
  - [3.8 Anti-Aliasing and Reconstruction Filters](#38-anti-aliasing-and-reconstruction-filters)
  - [3.9 Undersampling and Bandpass Sampling](#39-undersampling-and-bandpass-sampling)
  - [3.10 Oversampling, Adaptive and Nonuniform Sampling](#310-oversampling-adaptive-and-nonuniform-sampling)
  - [3.11 Sampling Jitter and Application Consequences](#311-sampling-jitter-and-application-consequences)
  - [3.12 MATLAB Sampling and Reconstruction Experiments](#312-matlab-sampling-and-reconstruction-experiments)
- [Chapter 4 — Analog-to-Digital Conversion](#chapter-4--analog-to-digital-conversion)
  - [4.1 From Voltage to a Binary Word](#41-from-voltage-to-a-binary-word)
  - [4.2 Comparator Circuits: How a Decision Happens](#42-comparator-circuits-how-a-decision-happens)
  - [4.3 Acquisition, Thermal Sampling Noise, and Timing](#43-acquisition-thermal-sampling-noise-and-timing)
  - [4.4 Flash ADC](#44-flash-adc)
  - [4.5 SAR ADC: Binary Search in Hardware](#45-sar-adc-binary-search-in-hardware)
  - [4.6 Pipeline ADC](#46-pipeline-adc)
  - [4.7 Sigma-Delta ADC](#47-sigma-delta-adc)
  - [4.8 Other ADC Architectures and Differential Inputs](#48-other-adc-architectures-and-differential-inputs)
  - [4.9 ADC Performance: Static Errors](#49-adc-performance-static-errors)
  - [4.10 ADC Performance: Dynamic Errors and Figures of Merit](#410-adc-performance-dynamic-errors-and-figures-of-merit)
  - [4.11 Architecture Comparison and Practical Selection](#411-architecture-comparison-and-practical-selection)
- [Chapter 5 — Quantization](#chapter-5--quantization)
  - [5.1 Why Quantization Is Necessary](#51-why-quantization-is-necessary)
  - [5.2 Levels, Bits, and Bit Rate](#52-levels-bits-and-bit-rate)
  - [5.3 Uniform, Nonuniform, Midrise, and Midtread Quantizers](#53-uniform-nonuniform-midrise-and-midtread-quantizers)
  - [5.4 Complete Uniform Quantization Example](#54-complete-uniform-quantization-example)
  - [5.5 Quantization Error and Mean-Square Error Derivation](#55-quantization-error-and-mean-square-error-derivation)
  - [5.6 Derivation of $6.02N+1.76$ dB](#56-derivation-of-602n176-db)
  - [5.7 When the Noise Model Fails](#57-when-the-noise-model-fails)
  - [5.8 Dither and Noise Shaping](#58-dither-and-noise-shaping)
  - [5.9 Nonuniform, Adaptive, and Lloyd–Max Quantization](#59-nonuniform-adaptive-and-lloydmax-quantization)
  - [5.10 Speech, Audio, and Fixed-Point DSP](#510-speech-audio-and-fixed-point-dsp)
  - [5.11 MATLAB Quantizer and SQNR Experiment](#511-matlab-quantizer-and-sqnr-experiment)
  - [5.12 Granular Distortion, Overload, and Signal Dynamic Range](#512-granular-distortion-overload-and-signal-dynamic-range)
  - [5.13 Modern Quantization Applications and Neural Networks](#513-modern-quantization-applications-and-neural-networks)
- [Chapter 6 — PCM and Digital Telephony](#chapter-6--pcm-and-digital-telephony)
  - [6.1 PCM Transmitter and Receiver](#61-pcm-transmitter-and-receiver)
  - [6.2 G.711, 8 kHz, 8 Bits, and DS0](#62-g711-8-khz-8-bits-and-ds0)
  - [6.3 T1/DS1 Rate Derivation](#63-t1ds1-rate-derivation)
  - [6.4 E1 Rate Derivation](#64-e1-rate-derivation)
  - [6.5 PCM Tradeoffs and Revision](#65-pcm-tradeoffs-and-revision)
- [Chapter 7 — Companding and Audio Processing (Foundational Overview)](#chapter-7--companding-and-audio-processing-foundational-overview)
  - [7.1 Why Speech Motivates Nonuniform Quantization](#71-why-speech-motivates-nonuniform-quantization)
  - [7.2 μ-Law and A-Law](#72-μ-law-and-a-law)
  - [7.3 Companding versus AGC and Dynamic-Range Compression](#73-companding-versus-agc-and-dynamic-range-compression)
  - [7.4 PCM, DPCM, and Predictive Coding](#74-pcm-dpcm-and-predictive-coding)
    - [Lesson 1.8: Correlation and Linear Prediction](#lesson-18-correlation-and-linear-prediction)
    - [Closed-Loop DPCM Operation and Worked Sequence](#closed-loop-dpcm-operation-and-worked-sequence)
  - [7.5 Delta Modulation and Adaptive Delta Modulation](#75-delta-modulation-and-adaptive-delta-modulation)
    - [One-Bit Staircase, Slope Overload, and Granular Noise](#one-bit-staircase-slope-overload-and-granular-noise)
    - [Adaptive Delta Modulation and Step Control](#adaptive-delta-modulation-and-step-control)
  - [7.6 ADPCM, G.726, and Rate–Error Tradeoffs](#76-adpcm-g726-and-rateerror-tradeoffs)
    - [Adaptive Residual Coding and G.726](#adaptive-residual-coding-and-g726)
  - [7.7 G.711 Segments, Codewords, and Practical Encoding](#77-g711-segments-codewords-and-practical-encoding)
  - [7.8 Idealized MATLAB Comparison and Modern Applications](#78-idealized-matlab-comparison-and-modern-applications)
  - [7.9 Common Misconceptions and Revision](#79-common-misconceptions-and-revision)
  - [7.10 Predictive Coding Laboratory, Comparison, and Applications](#710-predictive-coding-laboratory-comparison-and-applications)
- [Chapter 8 — Modern Engineering Connections](#chapter-8--modern-engineering-connections)
  - [8.1 Microcontrollers and IoT Sensing](#81-microcontrollers-and-iot-sensing)
  - [8.2 FPGA Signal Processing](#82-fpga-signal-processing)
  - [8.3 Audio Codecs, Smartphones, and MEMS Microphones](#83-audio-codecs-smartphones-and-mems-microphones)
  - [8.4 SDR and Communication Receivers](#84-sdr-and-communication-receivers)
  - [8.5 Radar Receivers](#85-radar-receivers)
  - [8.6 Digital Oscilloscopes](#86-digital-oscilloscopes)
  - [8.7 Modern Mixed-Signal IC Design](#87-modern-mixed-signal-ic-design)
- [Chapter 9 — Pulse Modulation (Lesson 1.9)](#chapter-9--pulse-modulation-lesson-19)
  - [9.1 Motivation, Classification, and Signal Domains](#91-motivation-classification-and-signal-domains)
  - [9.2 PAM: Natural Sampling, Flat Tops, and Circuits](#92-pam-natural-sampling-flat-tops-and-circuits)
  - [9.3 PAM-4 and High-Speed Digital Signaling](#93-pam-4-and-high-speed-digital-signaling)
  - [9.4 PWM: Duty Cycle, Average Voltage, and Analog Generation](#94-pwm-duty-cycle-average-voltage-and-analog-generation)
  - [9.5 Microcontroller PWM and Switching Applications](#95-microcontroller-pwm-and-switching-applications)
  - [9.6 PPM: Displacement, M-ary Symbols, and Synchronization](#96-ppm-displacement-m-ary-symbols-and-synchronization)
  - [9.7 PCM: Samples, Quantizer Indices, and Codewords](#97-pcm-samples-quantizer-indices-and-codewords)
  - [9.8 PDM, Sigma-Delta Feedback, and MEMS Microphones](#98-pdm-sigma-delta-feedback-and-mems-microphones)
  - [9.9 Oversampling, Digital Low-Pass Filtering, and Decimation](#99-oversampling-digital-low-pass-filtering-and-decimation)
  - [9.10 CIC Decimators: Derivation, FPGA Arithmetic, and Droop](#910-cic-decimators-derivation-fpga-arithmetic-and-droop)
  - [9.11 Comparison and Educational MATLAB Laboratory](#911-comparison-and-educational-matlab-laboratory)
- [Chapter 10 — Line Coding and Clock Recovery (Lesson 1.10)](#chapter-10--line-coding-and-clock-recovery-lesson-110)
  - [10.1 From Binary Information to a Physical Link](#101-from-binary-information-to-a-physical-link)
  - [10.2 Mean Voltage, DC, Baseline Wander, and Channel Constraints](#102-mean-voltage-dc-baseline-wander-and-channel-constraints)
  - [10.3 Unipolar NRZ and Polar NRZ-L](#103-unipolar-nrz-and-polar-nrz-l)
  - [10.4 NRZ-I: Encoding Transitions with State](#104-nrz-i-encoding-transitions-with-state)
  - [10.5 Return-to-Zero: Unipolar and Polar](#105-return-to-zero-unipolar-and-polar)
  - [10.6 Bipolar AMI and Deliberate Violations](#106-bipolar-ami-and-deliberate-violations)
  - [10.7 HDB3: Four-Zero Substitution and Mark Parity](#107-hdb3-four-zero-substitution-and-mark-parity)
  - [10.8 B8ZS: Eight-Zero Substitution and Polarity Tracking](#108-b8zs-eight-zero-substitution-and-polarity-tracking)
  - [10.9 Manchester: Mid-Bit Timing and the IEEE Convention](#109-manchester-mid-bit-timing-and-the-ieee-convention)
  - [10.10 Differential Manchester and Polarity Inversion](#1010-differential-manchester-and-polarity-inversion)
  - [10.11 Recovering Clocks from Transitions](#1011-recovering-clocks-from-transitions)
  - [10.12 Rectangular Pulses, PSD, and Bandwidth Derivations](#1012-rectangular-pulses-psd-and-bandwidth-derivations)
  - [10.13 Modern Engineering Connections and FPGA Architecture](#1013-modern-engineering-connections-and-fpga-architecture)
  - [10.14 Comparison and MATLAB Laboratory](#1014-comparison-and-matlab-laboratory)
  - [10.15 Exam Questions with Worked Answers](#1015-exam-questions-with-worked-answers)
  - [10.16 Concise Equation Sheet and Common Misconceptions](#1016-concise-equation-sheet-and-common-misconceptions)
  - [10.17 One-Page Revision Summary](#1017-one-page-revision-summary)
- [Key Equation Reference](#key-equation-reference)
- [References and Further Reading](#references-and-further-reading)
- [Topics Pending Detailed Study](#topics-pending-detailed-study)
- [Documentation Maintenance Workflow](#documentation-maintenance-workflow)
- [Documentation Update Log](#documentation-update-log)
<!-- TOC:END -->

## Conventions and Learning Map

- $t$ is continuous time in seconds; $n$ is an integer sample index. $f$ is frequency in Hz; $\omega=2\pi f$ is angular frequency in rad/s. Discrete-time angular frequency $\Omega=2\pi f/F_s$ is in rad/sample.
- $F_s$ is samples/s, $T_s=1/F_s$ is seconds/sample, $B$ is one-sided low-pass signal bandwidth in Hz, $N$ is bits/sample, and $M$ is number of quantization levels. The symbol $N$ in the telephone connection formula is instead number of users, explicitly stated there.
- Fourier transform convention: $X(f)=\int_{-\infty}^{\infty}x(t)e^{-j2\pi ft}\,dt$. Normalized $\operatorname{sinc}(u)=\sin(\pi u)/(\pi u)$, with value 1 at zero.
- Unless stated otherwise, voltage ratios use equal reference impedances; all logarithms in dB formulas are base 10. $\ln$ denotes natural logarithm.
- An ideal unipolar **floor-code ADC model** is used for Flash/SAR examples: $0\le V_{in}<V_{ref}$, $M=2^N$, $\Delta=V_{ref}/M$, and $k=\lfloor V_{in}/\Delta\rfloor$, clipped to $0\ldots M-1$. Its trial DAC produces $k\Delta$. A receiver may reconstruct the bin center $(k+1/2)\Delta$; that is distinct from the trial DAC voltage. Other ADCs use half-LSB-shifted transitions: always read the transfer function.
- Quantization noise derivations use a centered, nonoverloaded quantizer and an explicitly stated statistical error model. They do not imply that every floor-code ADC's lower-edge output has zero-mean error.
- “Ideal” excludes offset, noise, bandwidth limits, reference error, jitter, and nonlinearity. Real specifications are conditional on input frequency, sample rate, temperature, supplies, and measurement bandwidth.

The physical chain is: pressure → voltage → band limiting → sampling → quantization → encoding → transport → decoding → reconstruction → pressure. Sampling discretizes **time**; quantization discretizes **amplitude**; encoding assigns symbols to the quantizer indices.

## Chapter 1 — Evolution of Communication Systems

### 1.1 Telegraph, Telephone, and Electrical Voice

A telegraph transmits discrete symbols by controlled electrical states: a switch changes current, and a remote electromagnet or detector indicates a symbol. Nineteenth-century telegraph networks demonstrated long-distance electrical communication before practical voice telephony. Telegraph symbols are discrete, but historical lines were physical analog channels with resistance, capacitance, interference, and pulse spreading.

A telephone transmits continuously varying speech. A microphone converts acoustic pressure variation to electrical voltage or current; a receiver converts electrical energy back into diaphragm motion. Bell's 1876 telephone patent is a historical milestone, not a claim that one person invented every component of telephony. Early systems used local power sources, carbon transmitters, and electromagnetic receivers; later exchanges supplied loop current over a two-wire subscriber loop.

```mermaid
flowchart LR
    S[Speech pressure] --> M[Microphone]
    M --> L[Subscriber loop]
    L --> X[Telephone exchange]
    X --> T[Trunk and remote exchange]
    T --> R[Receiver diaphragm]
    R --> A[Sound pressure]
```

A two-wire loop can carry DC power, signaling, and two-way audio. A hybrid separates transmit and receive paths when connecting a two-wire loop to a four-wire transmission system; imperfect balance produces echo. A microphone does not digitize speech merely because its output is electrical.

### 1.2 Why Exchanges Were Necessary

A dedicated wire pair between every pair of users requires a fully connected graph. For $N$ users, each has $N-1$ possible partners. Counting each connection twice gives

$$L=\frac{N(N-1)}{2}.$$

For 10 users, $L=45$; for 1,000 users, $L=499{,}500$. Cable cost, maintenance, and routing grow approximately quadratically. A central exchange needs approximately $N$ subscriber access links, plus switching resources and shared trunks. Its internal switching capacity is not free: many simultaneous calls still need enough paths, ports, or time slots.

Manual switchboards connected requested callers; electromechanical and then electronic switches automated setup. In **circuit switching**, a path or periodic channel allocation is reserved for a call's duration. This provides predictable service but wastes capacity during silence. Traffic engineering exploits the fact that not everyone calls at once; too few trunks cause blocking. Packet switching shares links in smaller units and handles bursty traffic efficiently but introduces queues, variable delay, and loss unless managed.

### 1.3 Long-Distance Analog Transmission and Noise

Wire loss and frequency-dependent phase shift weaken and distort speech. Loading coils historically reduced certain cable losses by altering inductance, with bandwidth tradeoffs. Amplifiers and equalizers extended useful distance. An analog repeater boosts the desired waveform **and** noise already mixed with it, and adds its own noise.

For a simplified chain where each span attenuates power by $a<1$, each amplifier restores gain $1/a$, and each stage adds equal output-referred noise $P_n$, the final signal power is restored but accumulated noise is approximately $K P_n$ after $K$ independent stages. Real cascades require gain-referred noise analysis and may have unequal contributions; coherent interference and nonlinear distortion do not follow this simple addition.

For example, a restored $1\,\mathrm{mW}$ signal with $1\,\mathrm{\mu W}$ added per stage has 30 dB SNR after one stage and 20 dB after ten stages under these assumptions. Increasing gain alone does not restore SNR.

### 1.4 Digital Regeneration: The Three Rs

Digital transmission represents information by a finite symbol alphabet. A receiver can decide which symbol was sent and generate a fresh waveform rather than amplify every analog imperfection.

```mermaid
flowchart LR
    A[Analog waveform] --> B[Loss and noise]
    B --> C[Amplifier and equalizer]
    C --> D[Signal plus accumulated noise]
    E[Digital symbols] --> F[Loss and noise]
    F --> G[Equalizer and decision]
    G --> H[Clock recovery and new pulses]
```

```mermaid
flowchart LR
    I[Distorted pulses] --> A[Re-amplify and equalize]
    A --> S[Re-shape with symbol decisions]
    S --> T[Re-time using recovered clock]
    T --> O[Regenerated pulses]
```

**Re-amplification** restores levels; **re-shaping** restores standard pulse shapes through decisions; **re-timing** aligns decisions and outgoing symbols to recovered timing. A wrong decision is regenerated as a wrong symbol. Therefore digital links still require adequate SNR, timing margin, line coding, and sometimes error correction. For independent low per-span bit error probability $p$, the chance of at least one error across $K$ spans is approximately $Kp$ when $Kp\ll1$; exact end-to-end bit error depends on coding and possible repeated flips.

### 1.5 Multiplexing, PCM, and Milestones

**FDM**, frequency-division multiplexing, gives channels separate frequency bands, often using carrier modulation and guard bands. **TDM**, time-division multiplexing, gives channels separate time slots on a shared link. Analog sampled waveforms can be time multiplexed; TDM is not inherently binary. PCM encodes quantized samples as codewords, making digital TDM natural.

| Period or milestone | Engineering significance and tradeoff |
|---|---|
| Nineteenth-century telegraph networks | Discrete signaling over long wires; limited symbol speed and manual operation |
| 1876 telephone patent milestone | Electrical voice; real-time analog bandwidth and transmission quality became central |
| Late nineteenth and early twentieth centuries | Exchanges, automatic switching, loading, and amplification made networks larger and longer |
| 1920s Nyquist transmission studies | Connected signaling rate, bandwidth, and pulse structure; not identical to the later general sampling theorem |
| Reeves's PCM work in the 1930s | Proposed amplitude quantization and coded samples to enable noise-resistant transmission; fast electronics were then expensive |
| Bell Labs PCM demonstrations and publications in the 1940s | Showed practical coded telephony; a 1947 primary publication describes contemporary systems |
| Shannon, 1948–1949 | Information theory and sampling exposition clarified limits and reconstruction; PCM predates these publications |
| 1960s onward | Semiconductor PCM/TDM systems and digital exchanges made regeneration economical |
| Modern networks | Digital radio, optical transport, packet voice, and integrated codecs combine sampling, coding, synchronization, and switching |

The [Bell Labs 1947 PCM publication](https://www.nokia.com/bell-labs/publications-and-media/publications/telephony-by-pulse-code-modulation/) supplies primary historical context; [Shannon's 1948 paper](https://www.nokia.com/bell-labs/publications-and-media/publications/a-mathematical-theory-of-communication/) establishes the information-theoretic milestone.

**Engineering comparison:** analog transmission can be simple and low latency, but repeated amplification cannot remove accumulated noise. Digital conversion adds quantization, bandwidth demand, clocks, and processing, but permits regeneration, compression, encryption, error control, and flexible switching.

**Revision:** exchanges solve connectivity growth; multiplexing shares trunks; PCM digitizes amplitude; regeneration makes long digital chains practical without guaranteeing error-free operation.

### Lesson 1.7 — Companding and Speech Coding

The full lesson expands the existing [Chapter 7](#chapter-7--companding-and-audio-processing-foundational-overview), preserving its section anchors. Follow Sections 7.1–7.9 for the derivations, laws, practical G.711 distinction, predictive coding introduction, MATLAB experiment, and revision. Prerequisites: [sampling](#chapter-3--sampling-theory), [ADCs](#chapter-4--analog-to-digital-conversion), and [quantization](#chapter-5--quantization). Lesson numbering follows the study sequence; chapter numbering follows subject organization.

### Lesson 1.8 — DPCM, Delta Modulation and ADPCM

Continue in [Sections 7.4–7.6](#74-pcm-dpcm-and-predictive-coding) for correlation, prediction, DPCM, DM/ADM, and ADPCM, then [Section 7.10](#710-predictive-coding-laboratory-comparison-and-applications) for the laboratory and comparison. Lesson numbers follow the study sequence within the existing subject chapters.

### Lesson 1.9 — Pulse Modulation

Continue in [Chapter 9](#chapter-9--pulse-modulation-lesson-19) for PAM, PWM, PPM, PCM, PDM, decimation, CIC filters, comparisons, and the MATLAB laboratory. Shared sampling, ADC, quantization, and PCM foundations remain in their existing chapters.

### Lesson 1.10 — Line Coding and Clock Recovery

Continue in [Chapter 10](#chapter-10--line-coding-and-clock-recovery-lesson-110) for physical bit representation, NRZ/RZ/AMI, HDB3/B8ZS, Manchester variants, spectra, clock recovery, modern links, and the MATLAB laboratory. Prerequisites include the existing mathematical foundations and pulse-modulation lesson.

## Chapter 2 — Audio Signals and Analog Transmission

### 2.1 Acoustic Pressure, Frequency, Amplitude, and Phase

Sound is a propagating mechanical disturbance. Acoustic pressure $p(t)$ is the small departure from ambient pressure, in pascals. For a sinusoid,

$$p(t)=P\cos(2\pi f_0t+\phi),\qquad p_{rms}=P/\sqrt2.$$

Amplitude $P$ determines pressure excursion; frequency $f_0$ determines oscillations/s; phase $\phi$ determines position within a cycle relative to a reference. In a uniform medium, wavelength $\lambda=c/f_0$, where $c$ is sound speed. Using an illustrative $c=343\,\mathrm{m/s}$, a 1 kHz tone has wavelength $0.343\,\mathrm m$; sound speed depends on temperature and medium.

Speech is nonstationary. Voiced sounds contain a time-varying fundamental and harmonics shaped by vocal-tract resonances (formants); unvoiced sounds contain broadband turbulent components. Intelligibility depends on temporal and spectral cues, not merely a single “voice frequency.” A periodic approximation is

$$p(t)=a_0+\sum_{m=1}^{\infty}A_m\cos(2\pi m f_0t+\phi_m).$$

The Fourier transform generalizes the series to nonperiodic signals. A 100 Hz fundamental with strong harmonics near 1–3 kHz explains why a channel can preserve intelligibility even when the fundamental is attenuated, while losing naturalness and speaker cues.

### 2.2 Microphones: Converting Motion to Electricity

**Carbon microphone.** A diaphragm changes the pressure on carbon granules, changing their resistance. With a DC bias source, this resistance variation modulates current. For voltage bias $V_b$ and total resistance $R_0+\delta R(t)$,

$$i(t)=\frac{V_b}{R_0+\delta R(t)}\approx\frac{V_b}{R_0}-\frac{V_b}{R_0^2}\delta R(t),\quad |\delta R|\ll R_0.$$

For $V_b=3$ V, $R_0=300\,\Omega$, and a $3\,\Omega$ increase, current falls from 10 mA to approximately 9.9 mA. This is a biased transducer: the voice controls electrical energy from the supply. Carbon units provided useful signal levels but had noise, distortion, and aging.

**Capacitive microphone.** A conductive diaphragm and backplate form $C=\epsilon A/d$. A small displacement $\delta d$ changes capacitance approximately by $\delta C/C=-\delta d/d$. A polarized capsule with a high-impedance readout converts this change to voltage or charge. Under approximately constant charge, $V=Q/C$; under voltage bias, current is $i=V_b\,dC/dt$. Electret capsules supply a persistent polarization charge but still commonly need power for the buffer transistor.

**MEMS microphone.** A micromachined diaphragm and backplate often use the same capacitive principle, integrated with an ASIC. Analog MEMS devices output an analog signal. Digital MEMS devices include conversion electronics and may output PDM or PCM through a defined interface. Small size does not eliminate acoustic port response, self-noise, overload limits, supply coupling, or clock requirements.

As an illustrative sensitivity calculation, $10\,\mathrm{mV/Pa}$ with $0.2\,\mathrm{Pa}_{rms}$ input produces $2\,\mathrm{mV}_{rms}$ before amplification. A gain of 100 gives $0.2\,\mathrm{V}_{rms}$ if the amplifier remains linear. This is an assumed sensitivity, not a product specification.

### 2.3 Voltage, Current, and Transmission Lines

Voltage is potential difference; current is charge flow. A microphone signal may be modeled as a Thevenin voltage source with source impedance or a Norton current source with parallel impedance. Loads change delivered amplitude: with $V_s=10$ mV, source resistance $1\,\mathrm{k\Omega}$ and load $9\,\mathrm{k\Omega}$, the load gets $9$ mV.

Distributed transmission lines have per-unit-length resistance $R$ in $\Omega/\mathrm m$, inductance $L$ in H/m, shunt conductance $G$ in S/m, and capacitance $C$ in F/m. For sinusoidal steady state, Kirchhoff's laws applied to a short segment give

$$\frac{dV}{dz}=-(R+j\omega L)I,\qquad \frac{dI}{dz}=-(G+j\omega C)V.$$

Differentiation produces $d^2V/dz^2=\gamma^2 V$, with

$$\gamma=\alpha+j\beta=\sqrt{(R+j\omega L)(G+j\omega C)},\qquad Z_0=\sqrt{\frac{R+j\omega L}{G+j\omega C}}.$$

A forward wave is $V(z)=V(0)e^{-\alpha z}e^{-j\beta z}$. Attenuation $\alpha$ is in Np/m; phase constant $\beta$ is rad/m. Frequency-dependent $\alpha$ produces amplitude distortion, and nonlinear phase versus frequency produces dispersion. For a low-loss line, $R\ll\omega L$ and $G\ll\omega C$:

$$Z_0\approx\sqrt{L/C},\qquad \alpha\approx\frac R2\sqrt{C/L}+\frac G2\sqrt{L/C}.$$

Do not apply this approximation blindly to a low-frequency RC-dominated subscriber cable. Mismatches cause reflections with $\Gamma=(Z_L-Z_0)/(Z_L+Z_0)$.

If $\alpha=0.01$ Np/km over 20 km, voltage ratio is $e^{-0.2}=0.819$ and matched power ratio is $e^{-0.4}=0.670$. Loss is $8.686\alpha\ell=1.737$ dB. Length units must match those used for $\alpha$.

### 2.4 Noise, Distortion, SNR, and Decibels

Noise is unwanted random variation; distortion is alteration associated with the system's response, such as clipping or frequency-dependent gain. Thermal resistor noise, under the classical white-noise approximation, has mean-square open-circuit voltage

$$v_n^2=4k_BTRB,$$

where $k_B$ is Boltzmann's constant, $T$ kelvin, $R$ ohms, and $B$ equivalent noise bandwidth. Real filters use noise bandwidth, not always their nominal cutoff.

$$\mathrm{SNR}=P_s/P_n,\qquad \mathrm{SNR}_{dB}=10\log_{10}(P_s/P_n).$$

For equal impedances, $P\propto V_{rms}^2$, so a voltage ratio becomes $20\log_{10}(V_s/V_n)$. With unequal impedances, use powers explicitly. dB expresses a ratio; dBm is power relative to 1 mW. Sound pressure level uses $20\log_{10}(p_{rms}/20\,\mathrm{\mu Pa})$ in air and is a different reference quantity.

Example: $V_s=0.2\,\mathrm{V}_{rms}$ and $V_n=2\,\mathrm{mV}_{rms}$ across the same resistance give 40 dB SNR. If gain doubles both signal and noise, SNR stays 40 dB. Clipping may reduce SINAD even when measured random noise is small.

### 2.5 Why Traditional Telephone Speech Uses About 300–3400 Hz

This approximate passband is a historical intelligibility/cost compromise. Removing low frequencies reduces hum, handling noise, and transmission burden; limiting high frequencies allows more channels per trunk and simpler equipment. Speech is not naturally confined to this band, and modern wideband voice carries additional information.

The highest retained frequency is approximately 3.4 kHz, not merely the bandwidth difference $3400-300=3100$ Hz. Ordinary low-pass sampling therefore needs more than 6.8 ksample/s, with additional space for a real filter transition. An 8 ksample/s system has a 4 kHz Nyquist boundary and about 600 Hz between 3.4 and 4 kHz. Filter requirements still depend on allowable alias energy. Narrowband telephone quality should not be confused with high-fidelity audio.

**Revision:** sound pressure moves a transducer; bias and amplification produce a usable electrical signal; line parameters govern loss and dispersion; bandwidth limitation makes economical telephony possible but removes information.

## Mathematical Foundations for Digital Communication and DSP

This chapter bridges the physical signals in Chapters 1–2 and the sampling, converter, coding, and DSP systems that follow. Its sections use the prefix **MF** so existing chapter numbers and links remain intact. Read progressively: complex arithmetic → sinusoids → Fourier analysis → Z-transforms → filters → noise shaping and hardware. Calculations assume ideal arithmetic unless a finite-width implementation is explicitly discussed.

### MF.1 Complex Numbers, Geometry, and Euler's Formula

A real number locates a point on a number line: positive, negative, or zero. Real numbers alone cannot solve $q^2=-1$, because the square of a real number is nonnegative. Introduce $j$ with $j^2=-1$ and extend a number to $q=a+jb$, where $a,b$ are real. Electrical engineers conventionally write $j$ because $i$ commonly denotes electric current. Both $i$ and $j$ denote the same mathematical imaginary unit in their respective conventions. “Imaginary” does not mean useless or unphysical: the two coordinates can encode measurable in-phase and quadrature components.

In Cartesian representation, $\Re\{q\}=a$ is the horizontal coordinate and $\Im\{q\}=b$ is the vertical coordinate. Notice that the imaginary **part** is $b$, not $jb$. The complex plane is a two-dimensional coordinate system, not an extra physical spatial direction.

```mermaid
flowchart LR
    O[Origin: 0 plus j0] -->|Horizontal component a = 3| A[Point: 3 plus j0]
    A -->|Vertical component b = 4| Q[Point q: 3 plus j4]
    O -->|Vector: length 5 at 53.13 degrees| Q
```

This is a geometric construction diagram; the MATLAB complex-plane plot supplies metric axes. By the Pythagorean theorem and trigonometry,

$$r=|q|=\sqrt{a^2+b^2},\qquad \theta=\arg q=\operatorname{atan2}(b,a),$$

$$a=r\cos\theta,\qquad b=r\sin\theta,\qquad q=r(\cos\theta+j\sin\theta).$$

Use `atan2`, which identifies the quadrant; $\tan^{-1}(b/a)$ alone cannot distinguish opposite vectors and fails at $a=0$. Angles differing by $2\pi k$ represent the same nonzero complex number. Zero has magnitude zero and no defined phase. Degrees are convenient for sketches; exponential arguments use radians, with $180^\circ=\pi$ rad.

**Worked example:** $q=3+j4$ has $r=5$ and $\theta=\operatorname{atan2}(4,3)=0.927295$ rad $=53.1301^\circ$. Its conjugate $q^*=3-j4$ is reflection in the real axis; $qq^*=a^2+b^2=25$. For $q\ne0$, $1/q=q^*/|q|^2=(3-j4)/25$.

Addition combines coordinates:

$$(a+jb)+(c+jd)=(a+c)+j(b+d).$$

For example, $(3+j4)+(1-j2)=4+j2$. Multiplication distributes normally, but $j^2=-1$:

$$(a+jb)(c+jd)=(ac-bd)+j(ad+bc).$$

Multiplying $3+j4$ by $j$ gives $-4+j3$: magnitude stays 5 and phase increases by $90^\circ$. Multiplying by 2 additionally doubles length. More generally, using the angle-addition identities,

$$\begin{aligned}
&r_1(\cos\theta_1+j\sin\theta_1)r_2(\cos\theta_2+j\sin\theta_2)\\
&=r_1r_2\bigl[\cos(\theta_1+\theta_2)+j\sin(\theta_1+\theta_2)\bigr].
\end{aligned}$$

Thus complex multiplication scales by the magnitude of the multiplier and rotates by its angle. Division divides magnitudes and subtracts angles.

**Euler's formula from power series.** Start with $e^v=\sum_{m=0}^{\infty}v^m/m!$. Substitute $v=j\theta$ and group the even and odd powers; this regrouping is valid because the exponential series converges absolutely:

$$\begin{aligned}
e^{j\theta}
&=\left(1-\frac{\theta^2}{2!}+\frac{\theta^4}{4!}-\cdots\right)
+j\left(\theta-\frac{\theta^3}{3!}+\frac{\theta^5}{5!}-\cdots\right)\\
&=\cos\theta+j\sin\theta.
\end{aligned}$$

Therefore $q=re^{j\theta}$ is polar/exponential representation, $q^*=re^{-j\theta}$, and $e^{j\pi}=-1$. A rotating phasor $Ae^{j(\omega t+\phi)}$ has fixed length $A$ and rotating angle; its real projection is a cosine. In sinusoidal steady-state circuit analysis, the constant **phasor** $Ae^{j\phi}$ suppresses the common time factor $e^{j\omega t}$. This chapter uses peak amplitudes; some circuit texts use RMS phasors, which differ by $\sqrt2$.

### MF.2 Sinusoids, Sampling, and Positive and Negative Frequencies

For $x(t)=A\cos(2\pi f_0t+\phi)=A\cos(\omega_0t+\phi)$, $A$ is peak amplitude, $f_0$ is cycles/s (Hz), $\omega_0=2\pi f_0$ is rad/s, and $\phi$ is phase in radians. The period is $T_0=1/f_0$ for $f_0>0$. Sine is a shifted cosine: $\sin\theta=\cos(\theta-\pi/2)$. A phase difference $\Delta\phi$ corresponds to a time shift only after specifying frequency: $x(t-\tau)$ has phase $\phi-\omega_0\tau$.

Sampling at $t=nT_s=n/F_s$ gives

$$x[n]=A\cos\left(\frac{2\pi f_0}{F_s}n+\phi\right)=A\cos(\Omega_0n+\phi),\qquad \Omega_0=\frac{\omega_0}{F_s}=\frac{2\pi f_0}{F_s}.$$

Here $\Omega_0$ is **radians per sample**; $f_0/F_s$ is cycles/sample. The sample index $n$ has no unit of seconds. We reserve lowercase $\omega$ for continuous-time rad/s and uppercase $\Omega$ for discrete-time rad/sample, consistent with the existing notes. A source that writes $z=re^{j\omega}$ for a discrete-time system is using its $\omega$ for our $\Omega$; it is not substituting rad/s directly into $z$.

**Complete 1 kHz at 8 kHz example.** Let $x(t)=\cos(2\pi1000t)$ V and $F_s=8000$ samples/s. Then

$$T_s=125\,\mu\mathrm{s},\quad T_0=1\,\mathrm{ms},\quad \omega_0=2000\pi\ \mathrm{rad/s},\quad \Omega_0=\pi/4\ \mathrm{rad/sample},\quad x[n]=\cos(\pi n/4).$$

| $n$ | Time (ms) | Phasor angle | $x[n]$ (V) |
|---|---|---|---|
| 0 | 0 | 0 | 1 |
| 1 | 0.125 | $\pi/4$ | $\sqrt2/2\approx0.707107$ |
| 2 | 0.250 | $\pi/2$ | 0 |
| 3 | 0.375 | $3\pi/4$ | $-\sqrt2/2$ |
| 4 | 0.500 | $\pi$ | −1 |
| 5 | 0.625 | $5\pi/4$ | $-\sqrt2/2$ |
| 6 | 0.750 | $3\pi/2$ | 0 |
| 7 | 0.875 | $7\pi/4$ | $\sqrt2/2$ |
| 8 | 1.000 | $2\pi$ | 1 |

There are eight samples per cycle, and the next cycle repeats. For a sine of the same amplitude and zero phase, the samples instead begin $0,\sqrt2/2,1,\sqrt2/2,0,-\sqrt2/2,-1,-\sqrt2/2$. Sampling does not imply amplitude quantization; the [ADC](#chapter-4--analog-to-digital-conversion) and [quantizer](#chapter-5--quantization) perform additional operations.

Adding and subtracting Euler's two signs gives

$$\cos\theta=\frac{e^{j\theta}+e^{-j\theta}}2,\qquad \sin\theta=\frac{e^{j\theta}-e^{-j\theta}}{2j}.$$

A real cosine is the sum of equal counter-rotating complex exponentials. Positive frequency rotates counterclockwise under our $e^{+j\omega t}$ convention; negative frequency rotates clockwise. It is a direction of complex phase progression, not negative energy. Real signals have conjugate-symmetric spectra; complex I/Q signals need not. A complex baseband receiver can distinguish rotation directions that a real cosine combines.

Complex exponentials simplify calculus because differentiation multiplies $e^{j\omega t}$ by $j\omega$. They simplify delays because $e^{j\Omega(n-d)}=e^{-j\Omega d}e^{j\Omega n}$. An LTI filter therefore scales and rotates each frequency component without changing its frequency; the multiplier is its frequency response.

Finally, $e^{j(\Omega+2\pi k)n}=e^{j\Omega n}$ for integer $k,n$. Discrete-time frequency is periodic modulo $2\pi$; frequencies separated by $kF_s$ alias after sampling. The 1 kHz example alone cannot exclude 9 kHz without analog band constraints. See [Sections 3.2–3.4](#32-sampling-theorem-history-and-boundary-conditions) for reconstruction and aliasing limits.

### MF.3 Fourier Series and the Continuous-Time Fourier Transform

**Fourier series** decomposes a periodic waveform into harmonically spaced rotating vectors. For period $T_0$ and $f_0=1/T_0$,

$$x(t)=\sum_{k=-\infty}^{\infty}c_k e^{j2\pi kf_0t}.$$

To find $c_m$, multiply by $e^{-j2\pi mf_0t}$ and integrate over one period. The basis functions are orthogonal:

$$\int_0^{T_0}e^{j2\pi(k-m)t/T_0}\,dt=
\begin{cases}T_0,&k=m,\\0,&k\ne m.\end{cases}$$

For $k\ne m$, the antiderivative evaluates to $T_0(e^{j2\pi(k-m)}-1)/(j2\pi(k-m))=0$. Thus all terms except $k=m$ disappear:

$$c_m=\frac1{T_0}\int_0^{T_0}x(t)e^{-j2\pi mf_0t}\,dt.$$

The coefficient magnitude is the strength of that complex harmonic and its angle gives relative phase. For $x(t)=2\cos(2\pi f_0t+\pi/3)$ V, Euler's formula gives $c_1=e^{j\pi/3}$ V, $c_{-1}=e^{-j\pi/3}$ V, all others zero. Each two-sided coefficient has magnitude 1 V; the real cosine peak is 2 V. Under standard regularity conditions the series converges to the waveform at continuity points and to the midpoint of a jump at a discontinuity.

**CTFT** handles general continuous-time waveforms with a continuous frequency axis:

$$X(f)=\int_{-\infty}^{\infty}x(t)e^{-j2\pi ft}\,dt,\qquad x(t)=\int_{-\infty}^{\infty}X(f)e^{j2\pi ft}\,df.$$

One route from the series to the transform is to extend a finite waveform periodically with a very long period $T$. Its harmonic spacing is $\Delta f=1/T$, and its coefficient is $c_k=X_T(k/T)/T=X_T(k\Delta f)\Delta f$. Substituting into the series gives a sum of $X_T(k\Delta f)e^{j2\pi k\Delta f t}\Delta f$. As $T\to\infty$, with suitable integrability/convergence assumptions, the sum becomes the inverse integral and $X_T$ tends to $X$. This explains the continuous frequency axis and the normalization.

For a centered rectangular voltage pulse of height $A$ and duration $\tau$,

$$\begin{aligned}
X(f)&=A\int_{-\tau/2}^{\tau/2}e^{-j2\pi ft}\,dt\\
&=A\frac{e^{j\pi f\tau}-e^{-j\pi f\tau}}{j2\pi f}
=A\tau\frac{\sin(\pi f\tau)}{\pi f\tau}
=A\tau\operatorname{sinc}(f\tau).
\end{aligned}$$

The value at $f=0$ is the limit $A\tau$, equal to pulse area. Short pulses have widely spaced spectral zeros, expressing the time/bandwidth tradeoff. If $x$ is in volts, $X(f)$ has units V·s with this convention. It is not automatically a power spectrum.

An infinite-duration cosine is not absolutely integrable; its CTFT is interpreted with delta distributions:

$$A\cos(2\pi f_0t+\phi)\ \longleftrightarrow\ \frac A2e^{j\phi}\delta(f-f_0)+\frac A2e^{-j\phi}\delta(f+f_0).$$

Magnitude spectra show component strengths; phase spectra show alignment. Time delay produces a phase ramp: substituting $u=t-\tau$ into the CTFT integral gives $\mathcal F\{x(t-\tau)\}=e^{-j2\pi f\tau}X(f)$. Magnitude alone therefore cannot locate a pulse in time. Phase is undefined at a true spectral zero and unreliable where magnitude is dominated by noise.

### MF.4 DTFT, DFT, FFT, Bins, and Leakage

For a discrete-time sequence, the **DTFT** is

$$X_d(e^{j\Omega})=\sum_{n=-\infty}^{\infty}x[n]e^{-j\Omega n},\qquad
x[n]=\frac1{2\pi}\int_{-\pi}^{\pi}X_d(e^{j\Omega})e^{j\Omega n}\,d\Omega.$$

The inverse follows from $\frac1{2\pi}\int_{-\pi}^{\pi}e^{j\Omega(n-m)}d\Omega=\delta[n-m]$. Its frequency variable is continuous, even though time is discrete, and it is $2\pi$ periodic. Absolute summability guarantees ordinary continuous DTFT convergence; some signals require weaker or distributional interpretations.

For physical samples $x[n]=x_c(nT_s)$, the ideal impulse-sampling spectrum and DTFT are linked by

$$X_d(e^{j2\pi f/F_s})=X_s(f)=F_s\sum_{\ell=-\infty}^{\infty}X_c(f-\ell F_s).$$

This equality uses the impulse-weight convention in [Section 3.3](#33-ideal-impulse-sampling-and-spectral-replication); finite-height DAC pulses add a hold response. Sampling causes spectral repetition. Overlap of those repetitions causes irreversible aliasing unless additional prior structure applies.

A computer holds a finite record. For $N_F$ samples $x[0],\ldots,x[N_F-1]$, the **DFT** is

$$X[k]=\sum_{n=0}^{N_F-1}x[n]e^{-j2\pi kn/N_F},\qquad k=0,\ldots,N_F-1.$$

It samples the DTFT of the finite, zero-extended record at $\Omega_k=2\pi k/N_F$. Equivalently, it supplies coefficients for the periodic extension of that record. To derive its inverse, substitute the forward definition and use the finite geometric sum:

$$\frac1{N_F}\sum_{k=0}^{N_F-1}e^{j2\pi k(n-m)/N_F}
=\begin{cases}1,&n=m\pmod {N_F},\\0,&\text{otherwise}.\end{cases}$$

For unequal indices modulo $N_F$, the sum is $(1-q^{N_F})/[N_F(1-q)]=0$ with $q=e^{j2\pi(n-m)/N_F}\ne1$. Therefore

$$x[n]=\frac1{N_F}\sum_{k=0}^{N_F-1}X[k]e^{j2\pi kn/N_F}.$$

The **FFT is an algorithm for computing the DFT**, not another transform or a different spectrum. Direct DFT evaluation needs order $N_F^2$ arithmetic operations; common FFT factorizations reduce this to order $N_F\log N_F$. MATLAB `fft` returns the unnormalized forward DFT; `ifft` includes $1/N_F$, as specified in the [MathWorks FFT reference](https://www.mathworks.com/help/matlab/ref/fft.html).

For a full record of $N_F$ actual samples, the bin spacing is

$$\Delta f=\frac{F_s}{N_F}=\frac1{T_{obs}},\qquad T_{obs}=\frac{N_F}{F_s}.$$

The last sample occurs at $(N_F-1)/F_s$, but the periodic DFT record spans $N_F$ sample intervals. In unshifted ordering, $k=0$ is DC; bins above $N_F/2$ represent negative frequencies $(k-N_F)F_s/N_F$. For even $N_F$, bin $N_F/2$ is Nyquist and can be labeled $+F_s/2$ or $-F_s/2$ because these coincide on the sampled grid. `fftshift` reorders bins around zero; it does not change the transform.

**Amplitude and phase calibration.** For a bin-centered real cosine $A\cos(2\pi k_0n/N_F+\phi)$, away from DC/Nyquist, $X[k_0]=(AN_F/2)e^{j\phi}$ and $X[N_F-k_0]=(AN_F/2)e^{-j\phi}$. Thus $|X|/N_F$ is a two-sided amplitude spectrum, and $2|X[k_0]|/N_F=A$ is the one-sided peak amplitude. Do not double DC or the even-length Nyquist bin. Do not double a general complex I/Q spectrum. For $F_s=8$ kHz, $N_F=64$, and the zero-phase 1 kHz, 1 V cosine, $\Delta f=125$ Hz, $k_0=8$, and bins 8 and 56 each have magnitude 32; the one-sided peak is 1 V and positive-frequency phase is zero. An isolated coherent windowed tone instead needs window coherent gain $\sum_n w[n]$ in place of $N_F$ for amplitude calibration.

**Leakage derivation.** Taking a finite record multiplies the infinite signal by a window. For a rectangular length-$N_F$ window and a complex tone $e^{j\Omega_0n}$, its DFT is

$$\begin{aligned}
X[k]&=\sum_{n=0}^{N_F-1}e^{j\delta_k n}
=\frac{1-e^{jN_F\delta_k}}{1-e^{j\delta_k}}\\
&=e^{j(N_F-1)\delta_k/2}\frac{\sin(N_F\delta_k/2)}{\sin(\delta_k/2)},\qquad
\delta_k=\Omega_0-\frac{2\pi k}{N_F}.
\end{aligned}$$

At $\delta_k=0$, use the limit $N_F$. A bin-centered tone has zero values at other DFT bins; a noninteger number of cycles generally spreads energy across bins. Tapered windows reduce distant sidelobes but broaden the main lobe and alter amplitude/noise calibration. **Leakage is not aliasing:** leakage comes from finite observation/windowing; aliasing comes from indistinguishable sampled frequencies. Zero padding increases the density of spectral evaluation points to $F_s/N_{FFT}$ but does not extend the acquired observation or resolve arbitrarily close tones. Practical resolving ability depends on window main-lobe width, record duration, SNR, and relative amplitudes, not bin spacing alone.

For energy bookkeeping under this DFT convention, orthogonality also gives Parseval's relation $\sum_n|x[n]|^2=(1/N_F)\sum_k|X[k]|^2$. A PSD needs further rate/window normalization and has units such as V²/Hz; it is distinct from an amplitude plot.

### MF.5 Fourier Analysis in Audio, Receivers, and Radar

| System | What rotates or oscillates | What the FFT reveals | Interpretation to preserve |
|---|---|---|---|
| Audio | Microphone voltage versus time | Pitch harmonics, interference, and noise distribution | Longer records improve frequency discrimination but smear changing events; magnitude and phase describe different features |
| Communication receiver | Complex I/Q baseband samples | Occupied bands, frequency offset, OFDM subcarrier values | Multiply by $e^{-j\Omega_c n}$ to translate a component at $\Omega_c$ to DC; low-pass filter before rate reduction |
| FMCW radar, fast time | Beat signal within each chirp | Beat-frequency bins associated with range | Convert frequency using chirp slope and account for Doppler coupling and windowing |
| Radar, slow time | Complex phase across chirps for a selected range bin | Doppler bins associated with radial velocity | Sample rate here is chirp repetition rate, not ADC sample rate; preserve phase coherence |

For complex mixing, $Ae^{j\Omega_0n}e^{-j\Omega_cn}=Ae^{j(\Omega_0-\Omega_c)n}$. This algebra explains receiver frequency translation. Analog image rejection, front-end overload, and sampled aliases still need engineering analysis; see [SDR receivers](#84-sdr-and-communication-receivers).

For stationary-target FMCW under [Section 8.5's model](#85-radar-receivers), $f_b=S\tau=2SR/c$. A range FFT with bin spacing $F_s/N_F$ maps to spacing $\Delta R_{bin}=cF_s/(2SN_F)$. With $F_s=2$ MHz, $N_F=256$, $S=10^{12}$ Hz/s, and $c=3\times10^8$ m/s, $\Delta f=7812.5$ Hz and $\Delta R_{bin}=1.171875$ m. A full rectangular 128 μs chirp sweeps 128 MHz, so the ideal $c/(2B_{chirp})$ equals 1.171875 m here. Zero padding creates finer plotted range bins without changing physical range resolution. Different dwell time, swept bandwidth, and windows break a simplistic equality between displayed bins and resolving power.

For a monostatic Doppler example, $f_D=2v/\lambda$. If chirp repetition rate is 1 kHz and 64 chirps are coherently processed, slow-time bin spacing is $1000/64=15.625$ Hz. At $\lambda=0.03$ m this gives velocity-bin spacing $\lambda\Delta f_D/2=0.234375$ m/s. The signed unaliased Doppler interval is approximately $[-500,500)$ Hz, giving velocity interval $[-7.5,7.5)$ m/s under this simple model; real waveform ambiguities require further analysis.

### MF.6 Bilateral Z-Transform, Complex z, and the ROC

Begin with the **bilateral Z-transform**:

$$\boxed{X(z)=\sum_{n=-\infty}^{\infty}x[n]z^{-n}.}$$

It turns delays and recurrences into algebra and can represent exponentially growing or decaying sequences whose ordinary DTFT may fail to converge. The complex variable is $z=re^{j\Omega}$ with $r>0$ away from the origin. Substitution shows its meaning:

$$X(re^{j\Omega})=\sum_n \bigl(x[n]r^{-n}\bigr)e^{-j\Omega n}.$$

It is the DTFT of an exponentially weighted sequence. The angle tests oscillation rate; the radius changes exponential weighting. For right-sided sequences $r>1$ suppresses later terms, while for negative-time terms the effect reverses. On the **unit circle**, $r=1$, the weighting disappears:

$$X(z)\big|_{z=e^{j\Omega}}=X_d(e^{j\Omega}),$$

provided the DTFT exists in the stated sense. Including the unit circle in the absolute-convergence region guarantees this ordinary evaluation. Evaluating a rational expression on that circle when its ROC excludes it does not give the DTFT of the specified sequence.

```mermaid
flowchart TD
    Z[Complex z-plane point] --> R[Radius r: exponential weighting]
    Z --> A[Angle Omega: rad per sample]
    R --> U[Unit circle: r equals 1]
    A --> U
    U --> F[DTFT when convergence permits]
    ROC[ROC selects where the series converges] --> F
```

On the unit circle, $z=1$ represents DC, $z=-1$ represents Nyquist ($\Omega=\pi$), and $z=j$ represents $\Omega=\pi/2$, or $F_s/4$. Traversing the circle once spans one complete $2\pi$ period of discrete-time frequency.

The **region of convergence (ROC)** is the set where $\sum_n|x[n]z^{-n}|$ is finite. It is generally an annulus centered at zero, possibly extending to zero or infinity. Poles cannot lie in the ROC. The algebraic expression **and ROC together** specify a transform pair; the same rational expression can describe different time sequences.

A two-sided pure sinusoid illustrates a limit: for $x[n]=e^{j\Omega_0n}$ extending over all integers, the nonnegative-time tail needs $r>1$ for absolute convergence, while the negative-time tail needs $r<1$. There is no common ordinary ROC. Its DTFT can still be defined using periodic delta distributions. The Z-transform therefore generalizes many ordinary DTFTs without making every infinite sequence absolutely transformable.

Let $u[n]=1$ for $n\ge0$ and 0 otherwise, and $a\ne0$. For $x[n]=a^n u[n]$,

$$X(z)=\sum_{n=0}^{\infty}(az^{-1})^n=\frac1{1-az^{-1}},\qquad |az^{-1}|<1\ \Rightarrow\ |z|>|a|.$$

The geometric sum follows by multiplying the sum by $1-az^{-1}$; its tail vanishes only under that condition. Conversely, the left-sided sequence $-a^n u[-n-1]$ has

$$-\sum_{n=-\infty}^{-1}a^nz^{-n}=-\sum_{m=1}^{\infty}(z/a)^m
=-\frac{z/a}{1-z/a}=\frac1{1-az^{-1}},\qquad |z|<|a|.$$

For $a=0.8$, the right-sided ROC contains the unit circle; the left-sided ROC does not. The right-sided impulse response is causal and stable; the left-sided sequence grows toward negative infinity and is not absolutely summable. For $a=1.2$, the causal sequence is unstable, while the left-sided realization is stable but noncausal. A rational formula alone cannot establish both causality and stability. See [Julius O. Smith's Z-transform introduction](https://www.dsprelated.com/freebooks/filters/Z_Transform.html) for complementary transform notation.

### MF.7 Delay Theorem, Linearity, and Initial Conditions

To prove the one-sample delay property, define $v[n]=x[n-1]$ and start with the bilateral definition, without assuming $x[n]=0$ at negative indices:

$$V(z)=\sum_{n=-\infty}^{\infty}x[n-1]z^{-n}.$$

Set $m=n-1$, hence $n=m+1$. A shift of an infinite integer index still spans every integer, so the limits remain $-\infty$ and $+\infty$:

$$\begin{aligned}
V(z)&=\sum_{m=-\infty}^{\infty}x[m]z^{-(m+1)}\\
&=z^{-1}\sum_{m=-\infty}^{\infty}x[m]z^{-m}\\
&=z^{-1}X(z).
\end{aligned}$$

Thus $x[n-1]\leftrightarrow z^{-1}X(z)$. Replacing 1 by integer $d$ proves $x[n-d]\leftrightarrow z^{-d}X(z)$; ROC is unchanged except possible inclusion/exclusion at zero or infinity. **$z^{-1}$ means one sample of delay, and $z^{-2}$ two samples**, not one or two seconds. Physical delay is $dT_s=d/F_s$. At 8 ksample/s, these are 125 μs and 250 μs; at 48 ksample/s, they are about 20.8333 μs and 41.6667 μs. Positive powers represent advances and generally need future data for arbitrary real-time input.

Linearity follows by distributing the sum:

$$\mathcal Z\{\alpha x[n]+\beta v[n]\}=\sum_n(\alpha x[n]+\beta v[n])z^{-n}=\alpha X(z)+\beta V(z).$$

Its guaranteed ROC includes the intersection of the individual ROCs; cancellation can enlarge it. All transform operations here are used where the sums converge appropriately.

**Unilateral convention.** Define explicitly

$$X_+(z)=\sum_{n=0}^{\infty}x[n]z^{-n}.$$

Then the delay sum begins at $m=-1$, not $-\infty$:

$$\begin{aligned}
\sum_{n=0}^{\infty}x[n-1]z^{-n}
&=z^{-1}\sum_{m=-1}^{\infty}x[m]z^{-m}\\
&=x[-1]+z^{-1}X_+(z).
\end{aligned}$$

The $x[-1]$ term is the initial stored value. A two-sample delay gives $x[-2]+x[-1]z^{-1}+z^{-2}X_+(z)$. For a one-sample advance, summation from $n=0$ instead yields $\mathcal Z_+\{x[n+1]\}=z(X_+(z)-x[0])$. Textbooks using a different unilateral start must adjust these boundary terms.

For $y[n]=ay[n-1]+x[n]$ applied at $n\ge0$, unilateral transformation gives

$$Y_+=a(y[-1]+z^{-1}Y_+)+X_+,\qquad
Y_+=\frac{X_+}{1-az^{-1}}+\frac{ay[-1]}{1-az^{-1}}.$$

The first term is the zero-state response; the second is the initial-condition response. If $x[n]=0$ and $y[-1]=2$ with $a=0.8$, then $y[0]=1.6$, $y[1]=1.28$, and generally $y[n]=2(0.8)^{n+1}$. A transfer function describes the zero-state system, not arbitrary initial energy. Bilateral shifting has no missing boundary term because it transforms the entire sequence; imposing a recurrence only for $n\ge0$ requires accounting for its startup rather than extending it blindly to all integers.

### MF.8 LTI Filters, Convolution, Poles, Zeros, and Stability

A system is linear if it obeys superposition and time-invariant if delaying its input delays its output by the same amount. Let $\delta[n]$ be 1 at $n=0$ and 0 elsewhere. Any sequence decomposes as $x[n]=\sum_k x[k]\delta[n-k]$. If $h[n]$ is the zero-state output to $\delta[n]$, linearity and time invariance give convolution:

$$y[n]=\sum_k x[k]h[n-k].$$

Taking the bilateral transform and setting $m=n-k$ gives

$$\begin{aligned}
Y(z)&=\sum_n\sum_k x[k]h[n-k]z^{-n}\\
&=\sum_k x[k]z^{-k}\sum_m h[m]z^{-m}=X(z)H(z),
\end{aligned}$$

where convergence justifies interchanging sums. Consequently $H(z)=\mathcal Z\{h[n]\}$ and $Y=HX$ for zero-state operation. The notation $H=Y/X$ is a formal input/output relation where division is meaningful; a spectral zero of a particular input does not make the system undefined.

For the general difference equation

$$y[n]+\sum_{i=1}^{P}a_i y[n-i]=\sum_{k=0}^{Q}b_k x[n-k],$$

zero-state transformation and factoring give

$$Y(z)\left(1+\sum_{i=1}^{P}a_i z^{-i}\right)=X(z)\sum_{k=0}^{Q}b_k z^{-k},\qquad
H(z)=\frac{\sum_{k=0}^{Q}b_k z^{-k}}{1+\sum_{i=1}^{P}a_i z^{-i}}.$$

An **FIR** has finite-length impulse response, for example $H(z)=b_0+b_1z^{-1}+\cdots+b_Qz^{-Q}$ for a causal finite tapped-delay filter. An **IIR** has an infinite-length impulse response, commonly produced by feedback. Feedback can cancel algebraically to an FIR in special cases; classify by the resulting impulse response rather than syntax alone. A fixed-coefficient finite FIR with finite tap values is BIBO stable.

A **zero** is a root of the reduced numerator, and a **pole** a root of the reduced denominator, expressed consistently in $z$. For example, $1/(1-az^{-1})=z/(z-a)$ has a pole at $a$ and, for $a\ne0$, a zero at the origin. A delay FIR can have poles at zero when written in positive powers of $z$; these are compatible with stability. Exact canceled factors disappear from the reduced input/output transfer, but hidden internal modes and finite-precision cancellation still require care.

For an LTI system, **causality** means $h[n]=0$ for $n<0$. A causal rational transfer has a right-sided impulse response, an ROC outside the outermost pole, and must not require input advances. **BIBO stability** means every bounded input produces bounded zero-state output. A sufficient and necessary condition for a discrete-time LTI convolution system is

$$\sum_n|h[n]|<\infty.$$

Sufficiency follows from $|y[n]|\le\sup_k|x[k]|\sum_m|h[m]|$; necessity can be shown by choosing bounded input phases/signs to align the impulse-response terms at a selected output. Thus the ROC of a stable system contains the unit circle. For a **causal rational** system in reduced form, BIBO stability requires all poles strictly inside the unit circle. Without the causal assumption, pole locations alone do not select the ROC.

A stable filter's frequency response is $H(e^{j\Omega})$. Substituting $x[n]=e^{j\Omega n}$ directly into convolution gives

$$y[n]=\sum_k h[k]e^{j\Omega(n-k)}=H(e^{j\Omega})e^{j\Omega n}.$$

Its magnitude is sinusoidal gain and its phase is sinusoidal phase shift. A pole near the unit circle can produce slow decay or resonant gain; a zero on that circle rejects its corresponding frequency. A phase-derived group delay $-d\arg H(e^{j\Omega})/d\Omega$ has units samples where phase is smooth and magnitude nonzero.

### MF.9 Three Practical Filters Derived Completely

**Two-tap moving average.** Start from

$$y[n]=0.5x[n]+0.5x[n-1].$$

By linearity and the bilateral delay property,

$$Y(z)=0.5X(z)+0.5z^{-1}X(z),\qquad H(z)=0.5(1+z^{-1}),\qquad h[n]=0.5\delta[n]+0.5\delta[n-1].$$

On the unit circle, factor out the midpoint phase:

$$\begin{aligned}
H(e^{j\Omega})&=\tfrac12(1+e^{-j\Omega})\\
&=\tfrac12 e^{-j\Omega/2}(e^{j\Omega/2}+e^{-j\Omega/2})\\
&=e^{-j\Omega/2}\cos(\Omega/2).
\end{aligned}$$

For $-\pi<\Omega<\pi$, $\cos(\Omega/2)>0$, so magnitude is $\cos(\Omega/2)$ and phase is $-\Omega/2$. At $\Omega=\pm\pi$, magnitude is zero and phase undefined. DC passes with gain 1; alternating samples at Nyquist cancel exactly; halfway to Nyquist ($\Omega=\pi/2$) gain is $1/\sqrt2$, or −3.0103 dB. It is a simple low-pass with weak stopband selectivity, not an ideal anti-alias filter. At $F_s=8$ kHz and $f=1$ kHz, $\Omega=\pi/4$, gain is $\cos(\pi/8)=0.923880$, phase is $-\pi/8=-22.5^\circ$, and steady-state output is $0.923880\cos(\pi n/4-\pi/8)$ V for a 1 V input. Group delay is half a sample (62.5 μs here), although computation uses only present and previous samples; this describes waveform phase alignment, not a fractional physical register. Its zero is $z=-1$ and its $z$-rational form $(z+1)/(2z)$ has a delay pole at zero.

**First-order IIR.** For

$$y[n]=0.8y[n-1]+x[n],$$

zero-state transformation gives $Y=0.8z^{-1}Y+X$, hence

$$H(z)=\frac1{1-0.8z^{-1}}=\frac z{z-0.8}.$$

The pole is $z=0.8$ and the zero is at $z=0$. Select the causal ROC $|z|>0.8$, then expand the geometric series:

$$H(z)=\sum_{n=0}^{\infty}(0.8)^nz^{-n},\qquad h[n]=(0.8)^nu[n].$$

The first impulse-response samples are $1,0.8,0.64,0.512,\ldots$. Their absolute sum is $1/(1-0.8)=5$, proving BIBO stability. The gain is not normalized to one:

$$|H(e^{j\Omega})|=\frac1{\sqrt{(1-0.8\cos\Omega)^2+(0.8\sin\Omega)^2}}=\frac1{\sqrt{1.64-1.6\cos\Omega}}.$$

DC gain is 5, Nyquist gain is $1/1.8=0.555556$, and a unit step starting from rest gives $y[n]=\sum_{k=0}^n0.8^k=5(1-0.8^{n+1})$. To make a unity-DC smoothing filter, change the input coefficient to 0.2; do not silently assume this scaling in the given recurrence. Transient decay time constant in samples is $-1/\ln0.8\approx4.48142$.

**Digital accumulator.** For

$$y[n]=y[n-1]+x[n],$$

zero-state transformation gives $Y=z^{-1}Y+X$, so

$$H(z)=\frac1{1-z^{-1}}=\frac z{z-1},\qquad h[n]=u[n],\qquad \mathrm{ROC}: |z|>1.$$

It adds each new input to a stored running sum. Its pole is on the unit circle at 1. It is causal but not BIBO stable: bounded unit input produces $y[n]=n+1$, and $\sum_n|h[n]|$ diverges. The expression $1/(1-e^{-j\Omega})$ is a formal sinusoidal gain away from DC, not an ordinary absolutely convergent DTFT of $u[n]$ on the whole circle. Initial conditions also contribute a persistent constant.

In finite-width hardware, a running sum either wraps modulo $2^B$, saturates, or must be reset/scaled before overflow. For signed 16-bit state, repeated $+1$ reaches 32767 and the next modular addition wraps to −32768. Saturation prevents wrap but makes the mapping nonlinear; wrap is also not real-valued LTI arithmetic. CIC structures can deliberately exploit consistent modular arithmetic, as discussed below. An accumulator is not the continuous-time integrator $1/s$; multiplying the recurrence input by $T_s$ produces a rectangular-rule approximation to physical integration, with stated scale and numerical limitations.

### MF.10 Sigma-Delta Noise Shaping, PDM, and CIC Filters

Use exactly the first-order teaching timing in [Section 4.7](#47-sigma-delta-adc):

$$u[n]=u[n-1]+x[n]-y[n-1],\qquad y[n]=u[n]+e[n].$$

Here $e[n]$ is quantizer output minus quantizer input, not the opposite error convention sometimes used in reconstruction examples. The additive representation is an analysis model; $e$ need not be independent, white, or signal-independent. With zero initial conditions,

$$(1-z^{-1})U=X-z^{-1}Y,\qquad U=Y-E.$$

Substitute the second relation into the first and expand every term:

$$\begin{aligned}
(1-z^{-1})(Y-E)&=X-z^{-1}Y,\\
Y-z^{-1}Y-E+z^{-1}E&=X-z^{-1}Y,\\
Y&=X+(1-z^{-1})E.
\end{aligned}$$

Thus $\mathrm{STF}(z)=1$ and $\mathrm{NTF}(z)=1-z^{-1}$ for this convention. The noise path is a first difference: slowly varying error terms tend to cancel. On the unit circle,

$$\begin{aligned}
1-e^{-j\Omega}&=e^{-j\Omega/2}(e^{j\Omega/2}-e^{-j\Omega/2})\\
&=2j e^{-j\Omega/2}\sin(\Omega/2),\\
|\mathrm{NTF}(e^{j\Omega})|&=2|\sin(\Omega/2)|\approx|\Omega|\quad (|\Omega|\ll1).
\end{aligned}$$

The zero at $z=1$ rejects DC error; low-frequency noise is suppressed in this idealized linear model while high-frequency error is amplified (magnitude 2 at Nyquist). It moves error power in frequency rather than erasing it. Digital low-pass filtering must remove out-of-band shaped noise **before** decimation. The integrated noise depends on PSD, bandwidth, OSR, and actual loop behavior. The existing [noise-power derivation](#471-noise-shaping-derivation-and-scaling) states the white-error approximation; nonlinear overload, idle tones, stability, and analog imperfections can invalidate predictions. The bounded-state density argument and conversion chain are in [PDM](#98-pdm-sigma-delta-feedback-and-mems-microphones) and [decimation](#99-oversampling-digital-low-pass-filtering-and-decimation).

For the requested CIC notation,

$$H(z)=\left[\frac{1-z^{-RM}}{1-z^{-1}}\right]^K,$$

$R$ is the integer decimation factor, $M$ is the comb's differential delay in **output samples**, and $K$ is the number of integrator stages and also the number of comb stages. This section's $M$ is not a quantizer level count. The mapping to [Section 9.10](#910-cic-decimators-derivation-fpga-arithmetic-and-droop) is $M=d$ and $K=L$.

An integrator contributes $1/(1-z^{-1})$. A comb at the lower rate contributes $1-z_o^{-M}$, subtracting a value $M$ output samples earlier. Moving that comb ahead of the downsampler replaces its delay by $RM$ input samples, so its input-rate equivalent is $1-z^{-RM}$. For one pair, set $q=z^{-1}$ and telescope:

$$(1-q)(1+q+\cdots+q^{RM-1})=1-q^{RM},$$

$$\frac{1-z^{-RM}}{1-z^{-1}}=\sum_{\ell=0}^{RM-1}z^{-\ell}.$$

Thus a pair equals a length-$RM$ moving **sum**, and $K$ pairs correspond to $K$ cascaded moving sums followed by downsampling. Division by $(RM)^K$ normalizes its DC gain to 1. The apparent DC singularity cancels in the combined finite polynomial. Individual accumulators remain unbounded for DC in unlimited arithmetic; their implementation needs compatible widths and wrap behavior for CIC cancellation.

```mermaid
flowchart LR
    X[Input samples at Fin] --> I[K accumulator stages]
    I --> D[Keep every R-th sample]
    D --> C[K comb stages: M output-sample delays]
    C --> G[Normalize by RM to power K]
    G --> F[Compensation and further filtering if needed]
    F --> Y[Output at Fin divided by R]
```

$H(z)$ is the **equivalent input-rate prefilter**, not a single-rate transfer function for the entire rate-changing system. For $R=4,M=1,K=1$, $H=1+z^{-1}+z^{-2}+z^{-3}$: sum four inputs and then retain the chosen output phase. For $R=64,M=1,K=3$, DC gain is $64^3=262144$; the gain, passband droop, alias rejection, and accumulator-width requirements are already quantified in Lesson 1.9. A compensation FIR cannot recover information already aliased by an inadequate earlier decimation filter.

**Coding connection.** PCM encodes quantized sample values; its waveform can then be analyzed by Fourier tools. DPCM instead encodes a prediction residual. With an ideal previous-sample predictor, before quantization, $e_p[n]=x[n]-x[n-1]$ has $E_p(z)=(1-z^{-1})X(z)$, which emphasizes rapid changes. Actual lossy closed-loop DPCM predicts from reconstructed history; this simple open-loop identity alone does not characterize its quantization feedback. See [Lesson 1.8](#74-pcm-dpcm-and-predictive-coding), [PCM](#61-pcm-transmitter-and-receiver), and [quantization error](#55-quantization-error-and-mean-square-error-derivation).

### MF.11 From Delay Equations to Synthesizable FPGA Logic

A unit delay stores the previous **accepted sample**. A constant gain maps to a multiplier, shifts/adds, or a DSP block depending on coefficient and synthesis. Addition maps to adders; feedback stores previous output/state and creates a recursive filter. The mathematical delay unit is one sample, not necessarily one FPGA clock edge.

```mermaid
flowchart LR
    X[Current x] --> A[Gain one half]
    X --> D[Delay register: enable on valid]
    D --> B[Gain one half]
    A --> S[Adder]
    B --> S
    S --> Y[Moving-average output]
```

At a 100 MHz FPGA clock, a sample-valid pulse every 12500 cycles represents 8 ksample/s. An enabled sample-delay register therefore holds a sample for 125 μs, even though clock edges are 10 ns apart. With irregular valid pulses, $z^{-1}$ still refers to the previous accepted event, but there is no single physical $F_s$ unless the events represent an underlying uniform sampling grid. If downstream backpressure exists, state should advance on `valid && ready`; the examples below assume every asserted `in_valid` is accepted.

The following complete Verilog-2001 modules are also stored in [communication_examples/dsp_foundations_hw.v](communication_examples/dsp_foundations_hw.v). Reset is synchronous and active high. `out_valid` is registered; it marks the output produced after the edge that accepts an input. The output holds its value across invalid cycles. Nonblocking assignments make right-hand sides use the **old** register values.

```verilog
module sample_delay (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    reg signed [15:0] previous;
    always @(posedge clk) begin
        if (rst) begin
            previous <= 16'sd0; y <= 16'sd0; out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin y <= previous; previous <= x; end
        end
    end
endmodule

module moving_average2 (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    reg signed [15:0] previous;
    wire signed [16:0] wide_sum;
    wire signed [16:0] averaged;
    assign wide_sum = {x[15], x} + {previous[15], previous};
    assign averaged = wide_sum >>> 1;
    always @(posedge clk) begin
        if (rst) begin
            previous <= 16'sd0; y <= 16'sd0; out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                y <= averaged[15:0];
                previous <= x;
            end
        end
    end
endmodule

module accumulator16 (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    always @(posedge clk) begin
        if (rst) begin y <= 16'sd0; out_valid <= 1'b0; end
        else begin
            out_valid <= in_valid;
            if (in_valid) y <= y + x;
        end
    end
endmodule
```

The extra bit `averaged[16]` is a redundant sign bit after halving this bounded sum and is intentionally omitted from the stored result. The moving average first sign-extends both inputs to 17 bits so adding two signed 16-bit extrema cannot overflow. `wide_sum` is signed, so `>>> 1` preserves sign. Taking the shifted result as 16 bits is safe for this average's range, but odd sums round toward negative infinity: $(0+(-1))/2$ becomes −1, not an exact −0.5. Quantization makes it an approximation to the real-valued linear equation. Rounding-to-nearest would need an explicit tie rule. Averaging two numbers independently shifted right can lose an extra LSB, so widen and sum before shifting.

The accumulator intentionally wraps in 16 bits; it demonstrates a recurrence, not an unlimited-precision integrator. Products generally need the sum of operand widths; fixed-point fractional bits add during multiplication and must be rescaled before storing. Replacing 0.8 by a finite binary coefficient moves the IIR pole, changes DC gain, and can introduce limit cycles after rounding. State growth, saturation, rounding bias, reset, overflow, and pipeline alignment must be designed together. The mathematical $H(z)$ assumes exact arithmetic and does not capture all of those nonlinear effects. Pipelining can improve timing but changes latency, and adding a register inside a feedback path changes its recurrence unless the architecture is adjusted. Manufacturer synthesis mapping guidance is in [AMD UG949](https://docs.amd.com/r/2024.1-English/ug949-vivado-design-methodology/Coding-for-Optimal-DSP-and-Arithmetic-Inference); no device-specific timing closure is claimed here.

### MF.12 MATLAB Laboratory and Interpretation Guide

Run the requested [communication_examples/dsp_mathematical_foundations.m](communication_examples/dsp_mathematical_foundations.m) from the project root:

```matlab
run('communication_examples/dsp_mathematical_foundations.m')
```

The script uses base MATLAB for complex-plane geometry, rotating exponentials, 1 kHz/8 kHz sampling, coherent FFT magnitude/phase, leakage and windowing, moving-average filtering, FIR/IIR impulse responses, explicit frequency-response evaluation, pole-zero geometry, and first-order NTF magnitude. Separate named figures identify units. Phase is masked at negligible FFT magnitudes rather than interpreting arbitrary numerical angles. The script plots a manual pole-zero diagram using `roots`; if `zplane` is available and licensed, it additionally uses that toolbox display. FFT normalization and window coherent gain are explicit.

These are deterministic educational calculations. The accumulator impulse response is shown only for a finite record and does not establish stability. The NTF plot is a linearized response evaluation, not a nonlinear sigma-delta converter simulation or a measured noise PSD. Execution and rendering status are recorded in the update log; do not infer successful simulation from the existence of code.

### MF.13 Mathematical Notation Cheat Sheet

| Symbol or operation | Meaning | Unit or caution |
|---|---|---|
| $j,\ j^2=-1$ | Imaginary unit | Use `1j` in MATLAB to avoid an overwritten variable |
| $a+jb=re^{j\theta}$ | Cartesian/polar complex number | $a,b$ share units; $\theta$ is radians |
| $q^*,\ \Re q,\ \Im q$ | Conjugate, real part, imaginary part | $\Im(a+jb)=b$ |
| $\lvert q\rvert ,\arg q$ | Magnitude and phase | Phase undefined at zero; `atan2` handles quadrant |
| $t,n,k,m$ | Time, sample index, frequency-bin index, auxiliary index | $t$ in seconds; integer indices otherwise |
| $F_s,T_s=1/F_s$ | Sample rate and interval | samples/s and s/sample |
| $f,\omega=2\pi f$ | Continuous-time frequency | Hz and rad/s |
| $\Omega=2\pi f/F_s$ | Discrete-time frequency | rad/sample, periodic modulo $2\pi$ |
| $\phi,\theta$ | Initial phase or complex angle | Radians unless degrees stated |
| $\delta(t),\delta[n]$ | Dirac impulse and Kronecker impulse | Distribution versus unit sequence sample |
| $u[n]$ | Unit step sequence in MF.6–MF.9 | Distinct from sigma-delta state $u[n]$ in MF.10 |
| $x(t),x[n],h[n]$ | Waveform, sequence, impulse response | Domain and scaling must be specified |
| $c_k,X(f),X_d(e^{j\Omega}),X[k]$ | Fourier-series coefficient, CTFT, DTFT, DFT | Distinct domains/normalizations |
| $N_F,N_{FFT}$ | Actual record count and transform length | Zero padding changes the latter only |
| $\Delta f=F_s/N_{FFT}$ | DFT evaluation-grid spacing | Actual resolving ability also depends on record/window |
| $z=re^{j\Omega},\ X(z),\ X_+(z)$ | Complex variable, bilateral/unilateral transforms | Always state ROC and unilateral starting index |
| $z^{-d}$ | Delay by $d$ samples | Physical delay $d/F_s$ for uniform rate |
| $H(z),H(e^{j\Omega})$ | Transfer function, frequency response | Zero-state system; unit-circle convergence matters |
| $*,\ \sum,\ \int$ | Convolution, discrete sum, continuous integral | Conjugation is a superscript star here |
| $E,\mathrm{STF},\mathrm{NTF}$ | Quantizer-error transform and signal/noise transfers | Error sign and loop timing must be stated |
| $R,M,K$ in MF.10 | CIC decimation, low-rate differential delay, order | Equivalent to $R,d,L$ in Lesson 1.9 |
| $20\log_{10}\lvert H\rvert $ | Amplitude gain in dB | Power ratios instead use $10\log_{10}$ |
| $\operatorname{sinc}(v)$ | $\sin(\pi v)/(\pi v)$, value 1 at zero | Normalized sinc convention |

### MF.14 Solved Numerical and Conceptual Problems

1. **Magnitude and quadrant.** For $q=-3+j4$, $|q|=\sqrt{9+16}=5$. Since the point is in quadrant II, $\arg q=\pi-\tan^{-1}(4/3)=2.214297$ rad $=126.8699^\circ$. Using only $\tan^{-1}(-4/3)$ would choose the wrong quadrant.

2. **Rotation and scaling.** Multiply $q=1+j$ by $2e^{j\pi/2}=2j$. Cartesian multiplication gives $2j+2j^2=-2+j2$. Polar magnitude changes from $\sqrt2$ to $2\sqrt2$ and phase from $45^\circ$ to $135^\circ$, demonstrating the same result geometrically.

3. **Conjugation and power-like magnitude.** For $q=2-j3$, $qq^*=(2-j3)(2+j3)=4+9=13$ and $|q|=\sqrt{13}$. This is squared complex magnitude, not automatically physical watts; impedance and peak/RMS conventions are still needed.

4. **Sample a phased sinusoid.** For $x(t)=2\cos(2\pi1000t+\pi/6)$ V at 8 ksample/s, $x[n]=2\cos(\pi n/4+\pi/6)$. Thus $x[0]=\sqrt3\approx1.732051$ V and $x[1]=2\cos(5\pi/12)\approx0.517638$ V. The phase advances by $\pi/4$ per sample regardless of the initial phase.

5. **Negative frequency and aliasing.** A sampled 7 kHz complex tone at 8 ksample/s has $\Omega=7\pi/4\equiv-\pi/4\pmod{2\pi}$, so it rotates like a −1 kHz complex tone. Its real cosine equals the +1 kHz zero-phase cosine because $\cos(-\theta)=\cos\theta$; the complex sequences retain the rotation sign.

6. **DFT bin and amplitude.** A 1 V, 1 kHz cosine in a 64-sample, 8 ksample/s record completes $1000\times64/8000=8$ cycles. Its positive bin is $k=8$, negative bin 56, and each raw DFT magnitude is $64/2=32$. Doubling the positive magnitude after dividing by 64 recovers 1 V.

7. **Observation versus zero padding.** A 256-sample record at 8 ksample/s spans 32 ms and has 31.25 Hz unpadded bin spacing. Padding to 1024 points gives 7.8125 Hz plotted spacing but still only 32 ms of observation. It does not create four times the physical resolving power.

8. **Physical delay.** $H(z)=z^{-2}$ delays by two samples. At 8 ksample/s, $\tau=2/8000=250$ μs. At 48 ksample/s, $\tau=41.6667$ μs. At 1 kHz with the first rate, phase is $-2\Omega=-\pi/2$, while gain stays one.

9. **Moving average on an impulse and a tone.** With zero history, impulse input produces $h[0]=0.5$, $h[1]=0.5$, all later values zero. For a 1 kHz tone at 8 ksample/s, $|H|=\cos(\pi/8)=0.923880$ and phase $=-\pi/8$. A Nyquist sequence $(-1)^n$ yields zero after the initial boundary transient because adjacent samples cancel.

10. **IIR pole, stability, and step.** For $y[n]=0.8y[n-1]+x[n]$, the causal pole is 0.8, inside the unit circle. A unit step gives $y[0]=1$, $y[1]=1.8$, $y[2]=2.44$ and limit 5. For an impulse, the first three outputs are $1,0.8,0.64$; these are different tests.

11. **Initial conditions.** For the same IIR, zero input and $y[-1]=2$ give $Y_+=1.6/(1-0.8z^{-1})$. Inverting the geometric series yields $y[n]=1.6(0.8)^n u[n]$, beginning 1.6 and 1.28. Omitting the unilateral boundary term would incorrectly predict zero output.

12. **Accumulator counterexample to BIBO stability.** If $x[n]=1$ for $n\ge0$ and $y[-1]=0$, induction gives $y[n]=n+1$. The input is bounded by 1 and output grows without bound. A 16-bit wraparound changes this physical implementation but does not make the ideal accumulator BIBO stable.

13. **Noise shaping near DC.** At $\Omega=0.01$ rad/sample, $|\mathrm{NTF}|=2\sin(0.005)\approx0.009999958$, about −40.00004 dB in amplitude. At Nyquist it is 2, or +6.0206 dB. The model suppresses low-frequency error while increasing higher-frequency error; a noise PSD is multiplied by $|\mathrm{NTF}|^2$.

14. **CIC moving sum.** With $R=4,M=1,K=1$, $H=(1-z^{-4})/(1-z^{-1})=1+z^{-1}+z^{-2}+z^{-3}$. DC input 1 gives sum 4 after fill; divide by 4 for a moving average. Decimating an input at 192 ksample/s by 4 gives 48 ksample/s. The decimator phase determines which group is selected, and filtering must meet alias requirements.

15. **ROC chooses the sequence.** $X=z/(z-0.8)$ with $|z|>0.8$ corresponds to $0.8^nu[n]$, causal and stable. With $|z|<0.8$, it corresponds to $-0.8^nu[-n-1]$, noncausal and unstable. The rational expression and pole are identical, but only the first ROC contains the unit circle.

16. **Fixed-width average.** Inputs 32767 and 32767 sum to 65534, which does not fit signed 16 bits. Sign-extend and use 17 bits, then divide by 2 to obtain 32767 safely. Inputs 0 and −1 sum to −1; arithmetic shifting by one gives −1, illustrating rounding error relative to exact −0.5.

### MF.15 Misconceptions, Formula Sheet, and Physical Summary

| Misconception | Correct interpretation |
|---|---|
| Imaginary numbers describe unreal signals | Complex coordinates describe amplitude/phase and I/Q components; real physical outputs can be their projections |
| Hz and rad/sample are interchangeable | Convert using $\Omega=2\pi f/F_s$ and state the sample rate |
| Negative frequencies are negative energy | They denote opposite complex rotation; real-signal spectra pair conjugates |
| A DTFT is discrete in frequency | Discrete time leads to periodic continuous frequency; the DFT selects a finite grid |
| The FFT is a separate transform | It is a fast algorithm for the DFT |
| More zero padding always separates nearby tones | It samples the same finite-record spectrum more densely |
| Every FFT phase value is meaningful | Phase at zero magnitude is undefined and near-noise phase can be unreliable |
| $z^{-1}$ means one second | It means one sample, or one enabled sample event in hardware |
| Substituting $z=e^{j\Omega}$ always gives a valid DTFT | The sequence's ROC/convergence conditions must permit that interpretation |
| A rational denominator determines causality | ROC and realizability matter; the same rational expression can have different sequences |
| A stable pole plot guarantees all internal behavior | Hidden canceled modes, quantized coefficients, overflow, and nonlinear arithmetic can change implementation behavior |
| An accumulator is a stable low-pass because it averages | It sums without normalization and has an unbounded step response |
| Sigma-delta removes all quantization noise | The ideal NTF shapes it; filtering and decimation determine retained in-band error |
| Correct decimation rate guarantees correct signal recovery | Each rate reduction also needs an adequate anti-alias response |

**Concise examination formula sheet.** These equations use the chapter's transform signs and scaling; ROC and initial-condition qualifications remain part of the answer.

| Task | Formula |
|---|---|
| Complex geometry | $\lvert a+jb\rvert =\sqrt{a^2+b^2}$; $\theta=\operatorname{atan2}(b,a)$; $q^*=a-jb$ |
| Euler and real projections | $e^{j\theta}=\cos\theta+j\sin\theta$; $\cos\theta=(e^{j\theta}+e^{-j\theta})/2$ |
| Sampled frequency | $T_s=1/F_s$; $\omega=2\pi f$; $\Omega=2\pi f/F_s$ |
| Fourier series | $c_k=T_0^{-1}\int_0^{T_0}x(t)e^{-j2\pi kt/T_0}dt$ |
| CTFT pair | $X(f)=\int x(t)e^{-j2\pi ft}dt$; $x(t)=\int X(f)e^{j2\pi ft}df$ |
| DTFT pair | $X_d(e^{j\Omega})=\sum_nx[n]e^{-j\Omega n}$; $x[n]=(2\pi)^{-1}\int_{-\pi}^{\pi}X_d e^{j\Omega n}d\Omega$ |
| DFT pair | $X[k]=\sum_{n=0}^{N_F-1}x[n]e^{-j2\pi kn/N_F}$; $x[n]=N_F^{-1}\sum_kX[k]e^{j2\pi kn/N_F}$ |
| Bin spacing | $\Delta f=F_s/N_{FFT}$; true-record duration $T_{obs}=N_F/F_s$ |
| Bilateral Z-transform | $X(z)=\sum_{n=-\infty}^{\infty}x[n]z^{-n}$ with ROC |
| Bilateral delay | $x[n-d]\leftrightarrow z^{-d}X(z)$; $\tau=d/F_s$ |
| Unilateral one-sample delay | $\mathcal Z_+\{x[n-1]\}=x[-1]+z^{-1}X_+(z)$ |
| LTI convolution and transfer | $y[n]=\sum_kh[k]x[n-k]$; $Y=HX$ at zero state |
| BIBO stability | $\sum_n\lvert h[n]\rvert <\infty$; causal rational poles strictly within $\lvert z\rvert =1$ |
| Moving average | $H=(1+z^{-1})/2$; $H(e^{j\Omega})=e^{-j\Omega/2}\cos(\Omega/2)$ |
| First-order IIR | $H=1/(1-az^{-1})$; causal $h[n]=a^nu[n]$, stable if $\lvert a\rvert <1$ |
| Accumulator | $H=1/(1-z^{-1})$; causal ROC $\lvert z\rvert >1$, not BIBO stable |
| First-order sigma-delta NTF | $1-z^{-1}$; magnitude $2\lvert \sin(\Omega/2)\rvert $ |
| CIC input-rate prefilter | $H=[(1-z^{-RM})/(1-z^{-1})]^K$; gain $(RM)^K$; $F_{out}=F_{in}/R$ |

Fourier transforms describe **which oscillations** are present and how their amplitudes and phases change through a system. The Z-transform adds exponential weighting and an ROC, letting us derive delays, recurrences, transients, and stability before restricting to the unit circle. Physical DSP hardware executes those recurrences with sampled data, registers, arithmetic, and valid timing; finite precision and clocking determine how closely implementation follows the ideal equations. These are complementary views of the same signal chain, from [sampling](#chapter-3--sampling-theory) and [ADCs](#chapter-4--analog-to-digital-conversion) through [PCM](#chapter-6--pcm-and-digital-telephony), [predictive coding](#74-pcm-dpcm-and-predictive-coding), and [pulse modulation](#chapter-9--pulse-modulation-lesson-19).

## Chapter 3 — Sampling Theory

### 3.1 Physical Sampling and Signal Domains

A continuous-time signal $x(t)$ is defined at every real time. A sampled sequence $x[n]=x(nT_s)$ is defined only at integer indices. Its values may still be real numbers with unlimited precision: discrete time does not imply quantized amplitude.

A physical sampler connects an input to a storage element during an acquisition interval, then isolates it. A clock determines when the stored value represents the input. Real switches have on-resistance and inject charge; capacitors have thermal noise and leakage. The ideal point sample is a mathematical limit, not a physically infinitely short pulse.

```mermaid
flowchart LR
    X[Continuous voltage x t] --> S[Sampler at clock instants]
    C[Clock Fs] --> S
    S --> V[Held analog samples]
    V --> Q[Quantizer]
    Q --> E[Binary encoder]
```

At $F_s=8{,}000$ samples/s, $T_s=125\,\mathrm{\mu s}$. A 1 kHz sinusoid advances $2\pi/8=\pi/4$ radians each sample. Its period contains eight samples; a 1.1 kHz tone need not have an integer number of samples per cycle.

### 3.2 Sampling Theorem, History, and Boundary Conditions

For a signal strictly bandlimited to $|f|\le B$, ideal uniform samples permit exact reconstruction when $F_s>2B$. The infimum $2B$ is the **Nyquist rate** of that signal. The **Nyquist frequency** of a sampler is $F_s/2$. These are different quantities.

At exact equality, boundary components can be ambiguous. For example, $\sin(2\pi(F_s/2)n/F_s)=\sin(\pi n)=0$. A phase-bearing tone at the boundary can disappear. Strict inequality and a practical transition band avoid this degeneracy. The theorem assumes a suitable bandlimited signal class and ideal timing; it does not say that any waveform can be recovered from two samples per arbitrary visible cycle.

Sampling theory developed through work associated with Whittaker, Kotelnikov, Shannon, and others; Nyquist's earlier transmission work supplied related bandwidth/rate ideas. Shannon's 1949 *Communication in the Presence of Noise* is a classic sampling exposition. Attribution to “Nyquist–Shannon” is conventional shorthand, not a complete history.

### 3.3 Ideal Impulse Sampling and Spectral Replication

Define a periodic impulse train

$$p(t)=\sum_{n=-\infty}^{\infty}\delta(t-nT_s).$$

Its Fourier series coefficients are all $1/T_s$: integrate one impulse over one period and divide by $T_s$. Therefore, in the distribution sense,

$$p(t)=\frac1{T_s}\sum_{k=-\infty}^{\infty}e^{j2\pi kF_st},\qquad P(f)=\frac1{T_s}\sum_{k=-\infty}^{\infty}\delta(f-kF_s).$$

Multiplication by the train gives

$$x_s(t)=x(t)p(t)=\sum_n x(nT_s)\delta(t-nT_s).$$

Since time multiplication becomes frequency convolution,

$$X_s(f)=X(f)*P(f)=\frac1{T_s}\sum_k X(f-kF_s).$$

Thus every original spectrum is replicated at integer multiples of $F_s$. A low-pass spectrum occupies $[-B,B]$; its nearest positive replica starts at $F_s-B$. Avoiding overlap requires $B<F_s-B$, or $F_s>2B$. This is the spectral reason for the sampling theorem.

The impulse weights are sample values. The impulsive representation has scaling units distinct from a finite-height voltage pulse train; its $1/T_s$ spectral factor is essential for reconstruction gain.

### 3.4 Aliasing, Frequency Equivalence, and Folding

For a complex sinusoid,

$$x[n]=e^{j2\pi f_0n/F_s}.$$

Adding an integer multiple $kF_s$ changes the exponent by $j2\pi kn$, whose exponential is one. Hence $f_0$ and $f_0+kF_s$ give identical sequences. Discrete-time frequency is periodic modulo $2\pi$.

For real cosines, $\cos(-\theta)=\cos\theta$, so positive and negative frequencies also fold together. A signed representative is

$$f_{signed}=\left((f_0+F_s/2)\bmod F_s\right)-F_s/2,$$

and the apparent cosine frequency is $f_a=|f_{signed}|\in[0,F_s/2]$. Equivalently choose integer $k$ so $|f_0-kF_s|\le F_s/2$. Keep track of phase: a sine at a folded negative frequency changes sign, and a cosine with phase $\phi$ becomes one with phase $-\phi$ when its frequency sign is reversed.

A useful explicit identity is

$$A\cos\left(2\pi\frac{(F_s-f)n}{F_s}+\phi\right)=A\cos\left(2\pi\frac{fn}{F_s}-\phi\right).$$

The analog input cannot be uniquely inferred without prior band constraints. Once unwanted spectra overlap through sampling, a digital filter cannot separate arbitrary components occupying the same discrete-time frequency.

### 3.5 Worked Aliasing and Telephone Examples

**Example 1: 1 kHz sampled at 8 kHz.** For $x(t)=\cos(2\pi1000t)$,

$$x[n]=\cos(\pi n/4).$$

The first eight values are $1,\sqrt2/2,0,-\sqrt2/2,-1,-\sqrt2/2,0,\sqrt2/2$. The tone is inside the first Nyquist zone. It could still have arisen from 7, 9, 15 kHz, etc., if no analog-band information were available.

**Example 2: 7 kHz sampled at 8 kHz.** Since $7000=8000-1000$,

$$\cos(2\pi7000n/8000)=\cos(2\pi1000n/8000).$$

It aliases to 1 kHz and produces exactly the same cosine samples as Example 1. A zero-phase 7 kHz sine instead produces the negative of the 1 kHz sine samples.

**Example 3: 6 kHz sampled at 8 kHz.** Subtracting 8 kHz gives signed frequency $-2$ kHz, so the apparent cosine frequency is 2 kHz. Samples are $1,0,-1,0,1,0,-1,0$. The analog tone's original frequency is lost without bandpass knowledge.

**Example 4: telephone sampling.** A 3.4 kHz band edge sampled at 8 kHz has $\Omega=0.85\pi$ rad/sample. Its nearest replicated lower edge is $8000-3400=4600$ Hz, leaving a spectral gap between 3400 and 4600 Hz. A 5 kHz interferer aliases to 3 kHz, inside the speech band; it must be suppressed before conversion. Choosing 8 kHz does not automatically remove this interferer.

**Example 5: sigma-delta oversampling.** For audio bandwidth $B=20$ kHz and modulator clock $F_m=2.56$ MHz,

$$\mathrm{OSR}=F_m/(2B)=2{,}560{,}000/40{,}000=64.$$

Decimating to 40 ksample/s would put the desired band edge exactly at Nyquist, leaving no practical filter transition. A 50:1 decimation gives 51.2 ksample/s and a 25.6 kHz output Nyquist frequency; modulator OSR remains 64, while output-rate-to-Nyquist-rate ratio is 1.28. OSR is not always the decimation factor.

### 3.6 Natural Sampling, Flat-Top Sampling, and Hold Response

**Natural sampling** multiplies $x(t)$ by a periodic finite-width gate. During each open gate, the pulse top follows the input. For centered rectangular gates of width $\tau$ and duty factor $D=\tau/T_s$, Fourier-series coefficients are $c_k=D\operatorname{sinc}(kD)$, giving

$$X_{nat}(f)=\sum_k c_kX(f-kF_s).$$

The central replica is scaled by $D$; each other replica has its own coefficient. A time shift of the gate adds phase factors.

**Flat-top sampling** takes a value and holds it constant for duration $\tau$. With causal hold pulse $h_\tau(t)=1$ on $[0,\tau)$,

$$x_{flat}(t)=\sum_n x[n]h_\tau(t-nT_s),$$

$$H_\tau(f)=\tau\operatorname{sinc}(f\tau)e^{-j\pi f\tau},\qquad X_{flat}(f)=H_\tau(f)X_s(f).$$

The sinc envelope attenuates high frequencies: the **aperture effect** of the finite output pulse. It is not the same as clock jitter. For zero-order hold (ZOH), $\tau=T_s$, and normalized baseband gain is $\operatorname{sinc}(f/F_s)$, with delay $T_s/2$. At $f=F_s/4$, gain is approximately 0.9003, or −0.912 dB.

An integrating sampler that averages the input over an aperture also applies a sinc response, but by a different physical operation. An ordinary track-and-hold tracks before its final aperture instant and then holds; do not assume it performs a perfect rectangular average.

### 3.7 Sample-and-Hold Circuit and Acquisition

```mermaid
flowchart LR
    V[Input buffer] --> S[Clocked analog switch]
    S --> C[Hold capacitor node]
    C --> B[High impedance buffer]
    B --> A[ADC conversion core]
    K[Track and hold clock] --> S
```

During track, the capacitor charges toward the input through source resistance and switch resistance. During hold, the switch opens and the ADC evaluates approximately constant voltage. The buffer prevents conversion loads from rapidly discharging the capacitor. In many SAR ADCs, the capacitor array itself is both sampler and DAC, so no separate visible hold amplifier is required.

For a first-order acquisition network, error after a step is $\epsilon(t)=\epsilon_0e^{-t/(R_{eq}C)}$. Requiring a full-scale step to settle below half an LSB gives

$$e^{-t_{acq}/RC}<2^{-(N+1)},\qquad t_{acq}>(N+1)\ln2\,RC.$$

For 12 bits, $R=1\,\mathrm{k\Omega}$, $C=20$ pF, $RC=20$ ns and the ideal minimum is about 180 ns. Real amplifier settling, switch nonlinearity, parasitics, and multiplexed-channel steps require more margin.

### 3.8 Anti-Aliasing and Reconstruction Filters

```mermaid
flowchart LR
    A[Analog source] --> P[Protection and gain]
    P --> F[Analog anti-alias filter]
    F --> H[Track and hold]
    H --> D[ADC]
    D --> G[Digital processing]
```

The anti-alias filter limits analog energy that would fold into the useful band. Its stopband requirement comes from worst-case interference and the permitted aliased error, not just the nominal signal bandwidth. For example, reducing a 1 V interferer below 100 μV requires at least $20\log_{10}(10^4)=80$ dB attenuation at that interferer's frequency. Filter noise, ADC linearity, and headroom must also be budgeted.

An ideal reconstruction low-pass filter selects one replica of impulse samples. If its passband gain is $T_s$ over $|f|<F_s/2$, its impulse response is $\operatorname{sinc}(t/T_s)$. Therefore

$$x(t)=\sum_{n=-\infty}^{\infty}x[n]\operatorname{sinc}\left(\frac{t-nT_s}{T_s}\right).$$

At a sample instant, all sinc terms except the matching one vanish. Exact recovery needs infinite extent and ideal bandlimiting. Real FIR interpolation filters approximate it with finite delay and ripple.

A DAC commonly produces a ZOH waveform. The analog **reconstruction/anti-imaging filter** suppresses images; equalization may compensate passband hold droop. Connecting sample points by straight lines is first-order interpolation, not exact sinc interpolation. Anti-aliasing acts before sampling; anti-imaging acts after waveform generation.

### 3.9 Undersampling and Bandpass Sampling

“Undersampling” often means sampling below twice the highest analog frequency. It is destructive for arbitrary low-pass content, but intentional bandpass sampling can preserve a known isolated band when replicas do not overlap.

For a real signal supported on $[f_L,f_H]$ and its negative-frequency mirror, a common family of permissible ideal rates is

$$\frac{2f_H}{m}\le F_s\le\frac{2f_L}{m-1},$$

where integer $m\ge2$ must yield a nonempty interval; $m=1$ gives ordinary $F_s\ge2f_H$. A candidate $m$ cannot exceed $\lfloor f_H/(f_H-f_L)\rfloor$. Strict margins are necessary at boundaries. These conditions assume exactly known band edges, adequate analog input bandwidth, and rejection of all other Nyquist zones. They follow by fitting the positive-frequency band inside one Nyquist zone: require $(m-1)F_s/2\le f_L$ and $f_H\le mF_s/2$, then solve both inequalities for $F_s$. Adjacent zones fold with alternating orientation.

Example: a 70–80 MHz band has bandwidth 10 MHz. For $m=4$, $40\le F_s\le46.667$ MHz. Choose 44 MHz. Subtracting $2F_s=88$ MHz maps 70–80 MHz to −18 to −8 MHz, appearing at 8–18 MHz with spectral inversion. The sampler's input front end still needs to handle 80 MHz, and jitter performance is determined by the original RF frequency. Merely choosing $F_s>2(f_H-f_L)$ is necessary in this simple real-band setting but not sufficient for every band placement.

### 3.10 Oversampling, Adaptive and Nonuniform Sampling

For a low-pass bandwidth $B$, define $\mathrm{OSR}=F_s/(2B)$. Oversampling gives a wider analog filter transition and, after digital filtering, can lower in-band white quantization noise. With fixed total quantization noise spread uniformly across the Nyquist band,

$$P_{q,in}\approx\frac{\Delta^2}{12\,\mathrm{OSR}}.$$

Doubling rate improves this model's in-band SQNR by 3.01 dB. It does not reduce reference drift or coherent distortion, and may increase power and data bandwidth. Sigma-delta adds noise shaping for a steeper improvement under suitable conditions.

**Adaptive sampling** changes sample rate using signal activity, estimated bandwidth, or energy constraints. It needs a valid reconstruction model, transition policy, timestamps, and an analog anti-alias strategy at every operating rate.

**Nonuniform sampling** uses unequal time intervals $t_n$. The data are $(t_n,x(t_n))$, not just an ordinary uniformly spaced sequence. Recovery depends on sample density, gaps, signal class, and conditioning; the elementary uniform-grid sinc formula cannot simply be reused.

**Event-driven sampling** takes samples when an event occurs. **Level-crossing sampling** records when a signal crosses prescribed amplitude levels, sometimes with crossing direction. Slowly changing signals generate fewer events, useful for IoT sensing, but time quantization, comparator noise, chatter, missing high-frequency behavior, and timestamp overhead matter. Hysteresis reduces chatter while changing the measurement rule. Event sparsity alone is no proof of recoverability.

### 3.11 Sampling Jitter and Application Consequences

Let actual sample time be $nT_s+\delta t_n$. A first-order expansion gives error $e_j[n]\approx x'(nT_s)\delta t_n$. For a sine of amplitude $A$, frequency $f_{in}$, independent zero-mean timing jitter of rms $\sigma_t$, and small $2\pi f_{in}\sigma_t$,

$$e_{j,rms}\approx\frac{A2\pi f_{in}\sigma_t}{\sqrt2},\qquad \mathrm{SNR}_{j}\approx-20\log_{10}(2\pi f_{in}\sigma_t).$$

At 10 MHz and 1 ps rms jitter, the limit is approximately 84.0 dB. At 100 MHz with the same jitter, it is 64.0 dB. Independent clock and aperture jitter combine by root-sum-square; correlated or periodic jitter can create spurs instead of white noise.

Audio prioritizes in-band noise, linearity, and latency. Radar needs coherent timing and bandwidth. SDR may intentionally sample IF bands and requires strong blocker rejection. IoT may trade rate and precision for energy, but must still account for aliases from sensor and environmental interference.

### 3.12 MATLAB Sampling and Reconstruction Experiments

This self-contained example uses analytic sinusoids and finite sinc interpolation. No measured performance is implied. The sinc computation is explicit and does not require MATLAB's toolbox `sinc` function.

```matlab
Fs = 8000; n = 0:31; ts = n/Fs;
t = linspace(0,ts(end),4000);
f = [1000 7000 6000];
figure;
for k = 1:3
    subplot(3,1,k);
    plot(t,cos(2*pi*f(k)*t)); hold on;
    stem(ts,cos(2*pi*f(k)*ts),'filled'); grid on;
    title(sprintf('%g Hz sampled at %g Hz',f(k),Fs));
    xlabel('Time (s)'); ylabel('Amplitude');
end
x1 = cos(2*pi*1000*ts); x7 = cos(2*pi*7000*ts);
assert(max(abs(x1-x7)) < 1e-10);
% Finite sum: errors near record edges are expected.
u = t(:)*Fs - n;
K = ones(size(u)); nz = abs(u) > 1e-12;
K(nz) = sin(pi*u(nz))./(pi*u(nz));
xr = K*x1(:);
figure; plot(t,xr,t,cos(2*pi*1000*t),'--'); grid on;
legend('Finite sinc sum','Original 1 kHz'); xlabel('Time (s)');
```

For FFT experiments, record length determines bin spacing $\Delta f=F_s/L$, not the analog anti-alias bandwidth. Windowing reduces leakage but changes amplitude scaling and equivalent noise bandwidth. Zero-padding interpolates spectral display; it does not recover lost analog information or improve true frequency resolution.

**Misconceptions:** sampling does not measure average voltage unless the sampler is designed to integrate; raising bit depth cannot undo aliases; two samples/cycle at the exact boundary can be degenerate; bandpass sampling does not relax analog input bandwidth or high-frequency jitter requirements.

**Revision:** clocked observation creates periodic spectral replicas; filters and rate selection prevent their overlap; reconstruction selects and interpolates one valid band; timing and hold circuits limit real performance.

## Chapter 4 — Analog-to-Digital Conversion

### 4.1 From Voltage to a Binary Word

An ADC converts a voltage interval into a finite index. A typical chain acquires the voltage, compares it with reference-derived thresholds, identifies a bin, and encodes that bin in binary. Physical digital outputs are also voltages, interpreted using logic thresholds; “digital” describes the information representation.

For $N$ bits there are $2^N$ possible codewords. For an ideal unipolar span $V_{FS}=V_{max}-V_{min}$,

$$\Delta=\frac{V_{FS}}{2^N},\qquad k=\operatorname{clip}\left(\left\lfloor\frac{V_{in}-V_{min}}{\Delta}\right\rfloor,0,2^N-1\right).$$

The largest lower-edge DAC level is $V_{min}+(2^N-1)\Delta$, not $V_{max}$. The full-scale endpoint is a range boundary, not an additional code. Formulas using $V_{FS}/(2^N-1)$ describe a different endpoint-mapped convention and must not be silently substituted.

A reference establishes the scale. A 12-bit, 3.3 V span has $\Delta=805.664\,\mathrm{\mu V}$. A 10 mV reference shift changes every code's physical voltage mapping; a small LSB does not guarantee accurate voltage measurement.

Bipolar converters may output offset binary or two's-complement codes. The digital representation and actual analog range are separate specifications. Exceeding the input or reference limits does not produce a meaningful “extra bit” and can exceed absolute maximum ratings.

### 4.2 Comparator Circuits: How a Decision Happens

An ideal comparator outputs one logic state when $V_+>V_-$ and the other when $V_+<V_-$. A transistor differential input pair steers a bias current according to differential voltage. Its load turns current difference into voltage difference; additional gain increases this small signal.

A clocked regenerative latch uses positive feedback, typically cross-coupled transistor stages. During reset, internal nodes are prepared; during evaluation, a small imbalance grows approximately as

$$v_d(t)\approx v_d(0)e^{t/\tau_{reg}}$$

until saturation produces a logic decision. Near zero differential input, resolution takes longer and may become metastable. This is why a real comparator has finite decision time and error probability; it does not perform an infinitely precise comparison.

Input-device mismatch produces **offset**: the switching point is displaced from zero differential voltage. Thermal and flicker noise produce uncertain decisions. A preamplifier can reduce latch kickback and input-referred latch noise, at the cost of power and delay. Clocked latch switching can inject charge back into the source, disturbing a high-impedance input or reference. Hysteresis helps noisy threshold detectors but is not automatically desirable in a precision ADC because it changes conversion thresholds depending on history.

### 4.3 Acquisition, Thermal Sampling Noise, and Timing

The hold capacitor's sampled thermal-noise variance is approximately

$$\sigma_v^2=k_BT/C$$

for a simple fully settled switched-resistor capacitor. At 300 K and $C=10$ pF, rms noise is approximately $20.4\,\mathrm{\mu V}$. Larger capacitance lowers this noise but demands more charge, driver current, and settling time. This formula is a starting point; differential topology and circuit noise gains affect the total.

A droop estimate during hold is $\Delta V=I_{leak}t_{hold}/C$. With 1 nA, 10 μs, and 100 pF, droop is 100 μV. Charge injection and dielectric absorption add other errors. Acquisition follows the RC derivation in Section 3.7; an amplifier must also settle linearly and after overload.

**Aperture delay** is the fixed time between a clock reference and the effective sample instant. **Aperture jitter** is variation in that delay. Fixed delay can often be calibrated; random variation becomes frequency-dependent error.

**Conversion time** is the time needed to determine a code after acquisition. **Throughput** is completed samples/s; **latency** is delay from a particular sample to its output word. A nonoverlapping SAR might require $T_{sample}\ge t_{acq}+t_{conv}$; a pipeline can accept new samples while earlier samples are still being processed. A digital interface can impose another throughput limit.

### 4.4 Flash ADC

Flash conversion arose from the need to make all threshold decisions at once rather than sequentially.

```mermaid
flowchart LR
    R[Reference] --> L[Resistor ladder thresholds]
    L --> C[Parallel comparator bank]
    V[Input and optional track hold] --> C
    C --> T[Thermometer code]
    T --> E[Bubble correction and encoder]
    E --> O[Binary output]
```

An $N$-bit flash ADC uses $2^N-1$ internal thresholds and comparators in the elementary full-flash architecture. A ladder of $2^N$ equal resistor segments between ground and $V_{ref}$ produces $j\Delta$, $j=1,\ldots,2^N-1$. Comparator $j$ asserts when $V_{in}\ge j\Delta$. Ordering outputs from lowest to highest threshold produces a string of ones followed by zeros: a thermometer code. An encoder maps the count/location of crossed thresholds to binary. An ideal priority encoder finds the highest asserted threshold; real ADCs often correct isolated “bubbles” caused by skew or noise before encoding.

**Complete 3-bit example:** let $V_{ref}=8$ V and $\Delta=1$ V. These are explanatory values, not a suggested IC supply.

| Comparator threshold | $V_{in}=5.3$ V exceeds threshold? |
|---|---|
| 1 V | 1 |
| 2 V | 1 |
| 3 V | 1 |
| 4 V | 1 |
| 5 V | 1 |
| 6 V | 0 |
| 7 V | 0 |

Thermometer code is `1111100`, binary output `101`, decimal 5. The code covers $5\le V_{in}<6$ V; lower-edge DAC reconstruction is 5 V, midpoint reconstruction is 5.5 V. At exactly 6 V the ideal greater-than-or-equal convention outputs 6, but noise makes exact-boundary behavior uncertain in hardware.

| Input interval (V) | Thermometer code, low threshold first | Binary |
|---|---|---|
| $[0,1)$ | 0000000 | 000 |
| $[1,2)$ | 1000000 | 001 |
| $[2,3)$ | 1100000 | 010 |
| $[3,4)$ | 1110000 | 011 |
| $[4,5)$ | 1111000 | 100 |
| $[5,6)$ | 1111100 | 101 |
| $[6,7)$ | 1111110 | 110 |
| $[7,8)$ | 1111111 | 111 |

Parallelism gives low conversion latency, but comparator count grows exponentially: 8 bits requires 255, 12 bits requires 4,095. Input capacitance, reference-ladder loading, comparator offset, matching, and power become difficult. Flash is useful for very fast modest-resolution conversion and as a sub-ADC inside pipeline stages. It is not automatically the fastest complete system if input settling and output encoding dominate.

### 4.5 SAR ADC: Binary Search in Hardware

A successive-approximation ADC trades parallel comparators for sequential decisions. A track-and-hold captures the input; a DAC generates trial voltages; one comparator reports above/below; SAR logic retains or clears each trial bit from MSB to LSB.

```mermaid
flowchart LR
    V[Input] --> H[Sample and hold]
    H --> C[Comparator]
    D[Trial DAC] --> C
    C --> S[SAR logic and register]
    S --> D
    R[Reference] --> D
    S --> O[Final binary word]
    K[Conversion clock] --> S
```

For each bit $b$ from $N-1$ down to 0, try $k_{trial}=k+2^b$. If $V_{in}\ge k_{trial}\Delta$, keep it; otherwise discard it. After $N$ decisions, the integer satisfies $k\Delta\le V_{in}<(k+1)\Delta$, so $k=\lfloor V_{in}/\Delta\rfloor$ for an unsaturated ideal converter.

**Capacitive DAC principle.** Binary-weighted capacitors can both sample input charge and redistribute it to reference/ground. A conventional array contains weights $C,2C,\ldots,2^{N-1}C$ plus a dummy unit so the total is $2^NC$. With the top node isolated, charge conservation makes switching a bottom plate of capacitance $C_i$ change top-node voltage by magnitude $C_iV_{ref}/C_{total}$. Polarity depends on topology and switching sequence. Sequential switching implements binary trial steps. Real split arrays and monotonic switching can reduce capacitance or reference-switching energy but need appropriate bridge matching and calibration.

#### 4.5.1 Eight-Bit, 5 V, 2.73 V Worked Conversion

Assume the floor-code unipolar model, ideal DAC and comparator, held $V_{in}=2.73$ V, and $V_{ref}=5$ V.

$$\Delta=5/256=0.01953125\ \mathrm V,\qquad V_{in}/\Delta=139.776.$$

| Step | Trial bit | Trial binary | Trial decimal | DAC trial voltage (V) | Decision | Retained code |
|---|---|---|---:|---:|---|---|
| 1 | $b_7$ | 10000000 | 128 | 2.50000000 | Input above; keep | 10000000 |
| 2 | $b_6$ | 11000000 | 192 | 3.75000000 | Input below; reject | 10000000 |
| 3 | $b_5$ | 10100000 | 160 | 3.12500000 | Input below; reject | 10000000 |
| 4 | $b_4$ | 10010000 | 144 | 2.81250000 | Input below; reject | 10000000 |
| 5 | $b_3$ | 10001000 | 136 | 2.65625000 | Input above; keep | 10001000 |
| 6 | $b_2$ | 10001100 | 140 | 2.73437500 | Input below; reject | 10001000 |
| 7 | $b_1$ | 10001010 | 138 | 2.69531250 | Input above; keep | 10001010 |
| 8 | $b_0$ | 10001011 | 139 | 2.71484375 | Input above; keep | 10001011 |

Final code is **139 decimal = `10001011` binary**. The input lies in $[139\Delta,140\Delta)=[2.71484375,2.734375)$ V. The lower-edge DAC is 2.71484375 V and has error $V_{DAC}-V_{in}=-15.15625$ mV. Midpoint reconstruction is 2.724609375 V, with error −5.390625 mV, within $\pm\Delta/2$.

Rounding $139.776$ to 140 would implement a different transfer rule. Thus “why not 140?” is answered by the stated threshold model, not by an arithmetic discrepancy.

```matlab
N = 8; Vref = 5; Vin = 2.73; Delta = Vref/2^N;
code = 0;
for b = N-1:-1:0
    trial = code + 2^b;
    if Vin >= trial*Delta
        code = trial;
    end
end
assert(code == 139);
disp(dec2bin(code,N));  % 10001011
```

#### 4.5.2 SAR Timing, Strengths, and Limits

Each trial requires DAC settling, comparator decision, and logic propagation. Eight decisions do not imply exactly eight external clock periods for every device: acquisition, internal asynchronous timing, and data transfer depend on implementation. A 12-bit ADC using a 20 MHz decision clock would need at least $12/20\,\mathrm{MHz}=0.6\,\mathrm{\mu s}$ for those decisions alone. With 0.4 μs nonoverlapping acquisition, the simplified throughput ceiling is 1 Msample/s before other overhead.

SAR suits microcontrollers, instrumentation, multiplexed sensors, and low-latency control. It provides good energy efficiency and moderate-to-high resolution without pipeline delay. Source impedance, capacitor matching, reference settling after bit switching, and comparator noise limit performance. Increasing SAR clock without ensuring settling can corrupt codes even if the serial output still looks valid.

### 4.6 Pipeline ADC

Pipeline converters divide the problem among stages so that different samples occupy different stages simultaneously.

```mermaid
flowchart LR
    I[Sampled input] --> Q[Coarse sub ADC]
    Q --> D[Local DAC]
    I --> S[Subtract DAC estimate]
    D --> S
    S --> G[Residue gain]
    G --> N[Next stage and later stages]
    Q --> A[Delay align coarse bits]
    N --> C[Digital correction]
    A --> C
    C --> O[Output words]
```

For an ideal stage resolving $b$ bits over a normalized interval, a conceptual residue is

$$r_i=2^b\left(v_i-D_i/2^b\right),$$

with code $D_i$ and input $v_i\in[0,1)$. The residue expands the unresolved fractional part to full range for the next stage. A multiplying DAC (MDAC), often a switched-capacitor circuit, performs subtraction and gain. Real redundant stages use different code ranges and gains; the formula above describes a simple nonredundant teaching model.

Example: a two-stage 2-bit-per-stage ideal converter has $v=0.70$. First code $D_1=\lfloor4v\rfloor=2$, reconstructed value 0.5, and residue $r=4(0.70-0.5)=0.8$. Second code $D_2=\lfloor4r\rfloor=3$. Combined code $4D_1+D_2=11$ (`1011`), matching $\lfloor16(0.70)\rfloor$. Lower-edge reconstruction is $11/16=0.6875$.

After pipeline fill, one sample per stage cycle can emerge even though an individual sample takes several cycles. A simplified five-stage pipeline at 100 MHz has about five cycles, or 50 ns, of stage latency and potentially 100 Msample/s throughput; actual alignment and output registers may add delay.

**Digital correction** uses overlapping decision ranges to tolerate some sub-ADC comparator errors, provided residue remains within the following stage's range. A “1.5-bit stage” commonly has three decisions and interstage gain two; it does not contribute 1.5 independent binary output bits per stage. Correction does not automatically remove amplifier gain error, nonlinear settling, or DAC mismatch. Calibration addresses selected additional errors.

Pipelines fit broadband receivers, imaging, and instruments where sustained speed matters more than minimal latency. Their challenges are residue-amplifier linearity, capacitor matching, clocking, power, and calibration.

### 4.7 Sigma-Delta ADC

A sigma-delta ADC exchanges high internal sample rate and digital filtering for high in-band precision. Its essential ideas are **oversampling** and **feedback noise shaping**; an oversampled conventional ADC is not automatically sigma-delta.

```mermaid
flowchart LR
    X[Analog input] --> S[Subtract feedback]
    S --> I[Integrator or loop filter]
    I --> Q[Clocked quantizer]
    Q --> B[High rate bit or multibit stream]
    Q --> D[Feedback DAC]
    D -->|Negative input| S
    B --> L[Digital low pass filter]
    L --> R[Decimate]
    R --> P[Lower rate PCM words]
```

For a first-order discrete-time teaching model, normalize input and DAC output to consistent units and define

$$u[n]=u[n-1]+x[n]-y[n-1],\qquad y[n]=u[n]+e[n].$$

Here $e[n]$ is the difference between actual quantizer output and input. Treating it as an additive disturbance is a useful linearized model, not a proof that it is independent white noise. Taking Z-transforms with zero initial conditions:

$$(1-z^{-1})U(z)=X(z)-z^{-1}Y(z),$$

$$Y(z)=U(z)+E(z).$$

Substitution gives

$$Y(z)=X(z)+(1-z^{-1})E(z).$$

Thus this timing convention has signal transfer function $\mathrm{STF}(z)=1$ and noise transfer function $\mathrm{NTF}(z)=1-z^{-1}$. Other loop timing conventions include a signal delay. On the unit circle $z=e^{j\Omega}$,

$$|\mathrm{NTF}(e^{j\Omega})|=2|\sin(\Omega/2)|\approx|\Omega|\quad\text{near DC}.$$

The DC zero suppresses low-frequency quantization error and raises high-frequency noise. Filtering removes that out-of-band noise before rate reduction. Total broadband noise need not decrease.

#### 4.7.1 Noise-Shaping Derivation and Scaling

Assume quantizer error variance $\sigma_e^2=\Delta^2/12$ with flat discrete-time PSD $\sigma_e^2$ over $[-\pi,\pi]$, and ideal filtering to $|\Omega|<\pi/\mathrm{OSR}$. Then

$$P_{in}=\frac{\sigma_e^2}{2\pi}\int_{-\pi/\mathrm{OSR}}^{\pi/\mathrm{OSR}}|1-e^{-j\Omega}|^2\,d\Omega.$$

For large OSR, replace the squared magnitude by $\Omega^2$:

$$P_{in}\approx\sigma_e^2\frac{\pi^2}{3\,\mathrm{OSR}^3}.$$

A first-order ideal loop therefore improves in-band noise power by approximately 9 dB per doubling of OSR. For order $L$ with ideal $\mathrm{NTF}\approx(1-z^{-1})^L$,

$$P_{in}\approx\sigma_e^2\frac{\pi^{2L}}{(2L+1)\,\mathrm{OSR}^{2L+1}}.$$

This yields approximately $3.01(2L+1)$ dB per doubling. Higher order increases stability and overload challenges; arbitrary quantizer range or input amplitude can invalidate the model. One-bit loops can show idle tones and limit cycles, especially for DC inputs. Integrator leakage, finite gain, thermal noise, clock jitter, and feedback-DAC behavior limit real resolution. See [Analog Devices MT-022](https://www.analog.com/media/en/training-seminars/tutorials/MT-022.pdf) for a circuit-oriented introduction; the equations here specify their own simplified timing model.

#### 4.7.2 PDM, PCM, and Decimation

In a bipolar one-bit stream with DAC levels $\pm V_D$, the long-term average is approximately $V_D(2p-1)$, where $p$ is the fraction of positive outputs, provided loop states remain bounded and the input is sufficiently slow for the averaging interval. For a 0.2 V DC input and $V_D=1$ V, expected density is approximately $p=0.6$.

This is pulse-density modulation (PDM), not a sequence of independently accurate one-bit amplitude estimates. A digital filter estimates the desired baseband signal from many bits and produces multibit PCM samples. It must attenuate shaped noise above the new Nyquist band **before** downsampling. A multirate chain may use CIC/sinc filters followed by FIR compensation and further decimation. Digital filter delay affects latency; not every output word is an independent instantaneous analog measurement.

Audio ADCs, digital microphones, precision sensors, and metrology use sigma-delta architectures. Multibit quantizers reduce internal quantization error but require accurate feedback DAC levels, often aided by dynamic element matching. Continuous-time and discrete-time loop implementations have different aliasing and jitter sensitivities; neither removes the need to analyze analog out-of-band inputs.

### 4.8 Other ADC Architectures and Differential Inputs

**Counter/ramp ADC.** Reset a binary counter; increment it while a DAC ramps upward; stop when the DAC crosses the held input. Worst-case count is roughly $2^N$ clocks, with input-dependent latency. It is simple but slow. A 10-bit counter at 1 MHz needs roughly 1.024 ms worst case, ignoring overhead.

**Tracking ADC.** An up/down counter adjusts the DAC toward the input one step per clock. It follows slow changes without restarting, but maximum trackable slope is roughly $\Delta f_{clk}$ V/s. Fast input steps require many cycles and can produce large lag error.

**Integrating ADC.** Converts an integral or average into a measured time/count. It favors precision and interference rejection over bandwidth. A single-slope converter's timing depends on slope calibration and component drift.

**Dual-slope ADC.** Integrate unknown $V_{in}$ for fixed time $T_{int}$ through $R$ into $C$, giving $\Delta V_o=-V_{in}T_{int}/(RC)$. Then apply an opposite-polarity known reference and time return to zero:

$$|V_{in}|T_{int}=V_{ref}T_{deint},\qquad |V_{in}|=V_{ref}\frac{T_{deint}}{T_{int}}.$$

Ideally $R$ and $C$ cancel. With $T_{int}=20$ ms, $V_{ref}=1$ V, and $T_{deint}=7.5$ ms, input magnitude is 0.375 V. Integrating over exactly one 50 Hz period cancels ideal 50 Hz sine interference; 100 ms covers integer cycles of both 50 and 60 Hz. Frequency drift, incomplete settling, comparator error, leakage, and reference error remain. Digital multimeters often exploit integrating conversion.

**Time-interleaved ADC.** $K$ parallel converters sample staggered phases, each at $F_s/K$, for aggregate $F_s$. Gain mismatch, offset mismatch, and timing skew create periodic errors and spurs. A two-channel offset mismatch produces a component near $F_s/2$; timing skew causes errors that grow with input slope. Calibration and precise clocks are essential.

**Differential-input ADC.** Measures $V_d=V_+-V_-$ while requiring allowed common-mode voltage $V_{CM}=(V_++V_-)/2$. It can reject common-mode interference and permit symmetric drive, but each pin must remain in its legal range. For $V_+=1.8$ V and $V_-=1.2$ V, $V_d=0.6$ V and $V_{CM}=1.5$ V. “Differential” describes two simultaneous analog nodes; **DPCM** encodes differences between predicted and current samples in time. These concepts are independent.

### 4.9 ADC Performance: Static Errors

**Resolution** is code granularity. **Accuracy** is closeness to the correct physical value under specified conditions. A 16-bit word can contain much less than 16 bits of useful measurement accuracy.

- **Offset error:** shift in transfer transitions relative to ideal after applying the selected convention.
- **Gain error:** slope/span error after offset correction. Reference tolerance often contributes.
- **DNL:** code-bin width error. If transition voltages are $T_k$ and $T_{k+1}$, $\mathrm{DNL}_k=(T_{k+1}-T_k)/\Delta-1$ in LSB.
- **INL:** deviation of transitions from an ideal straight line, after an explicitly chosen endpoint or best-fit correction. Different INL definitions can give different values.
- **Missing code:** a bin has zero or negative effective width in a monotonic threshold model; a DNL of −1 LSB corresponds to zero width. Positive DNL widens a bin, not automatically a missing code.

Example: with ideal $\Delta=1$ mV, an actual bin width 1.2 mV has DNL $+0.2$ LSB. A 3 mV transition departure from the chosen fitted line gives INL $+3$ LSB. Neither value alone specifies rms noise or spectral distortion.

### 4.10 ADC Performance: Dynamic Errors and Figures of Merit

Quantization noise is only one contribution. Thermal input noise, sampling $kT/C$ noise, amplifier noise, comparator noise, reference noise, and jitter may dominate. Reference noise often scales with input code; a noisy reference modulates conversion gain. Input bandwidth concerns analog tracking capability and is distinct from permitted alias-free signal bandwidth.

| Metric | Meaning and conditions |
|---|---|
| SNR | Fundamental signal power divided by integrated noise power, usually excluding harmonics and DC within a specified band |
| SINAD | Signal power divided by noise plus distortion power in the stated band |
| SFDR | Fundamental-to-largest-unwanted-spur ratio; specify dBc or dBFS and measurement bandwidth |
| ENOB | Sine-equivalent bit count inferred from SINAD under defined amplitude/bandwidth conditions |
| Dynamic range | Largest usable signal relative to a defined noise floor or smallest usable signal; definition varies |
| Input bandwidth | Analog front-end response; a high bandwidth can admit unwanted aliases |

For a near-full-scale sine under the conventional ideal-ADC benchmark,

$$\mathrm{ENOB}=\frac{\mathrm{SINAD}_{dB}-1.76}{6.02}.$$

A measured 74 dB SINAD corresponds to about 12 effective bits, even if the output word is 16 bits. When the test sine is below full scale, state whether amplitude correction is applied; do not compare inconsistent ENOB definitions. FFT tests also require correct window gain, coherent sampling or leakage control, and integrated noise-bin accounting.

Independent input-referred noise variances may be added: $\sigma_{tot}^2=\sigma_q^2+\sigma_{thermal}^2+\cdots$. In dB, independent SNR limits combine as $10^{-\mathrm{SNR}_{tot}/10}=\sum_i10^{-\mathrm{SNR}_i/10}$ when they refer to the same signal. Correlated distortion cannot generally be treated this way.

Two common power-efficiency measures are

$$\mathrm{FoM}_{Walden}=\frac{P}{2^{\mathrm{ENOB}}F_s}\quad\text{J/conversion-step},$$

$$\mathrm{FoM}_{Schreier}=\mathrm{SNDR}_{dB}+10\log_{10}\left(\frac{B_{sig}}{P}\right),$$

where $P$ is watts, $B_{sig}$ is Hz, and SNDR is another name for signal-to-noise-and-distortion ratio. Authors may substitute Nyquist bandwidth or state different inclusion of I/O power; compare only consistent definitions. For $P=10$ mW, 10 ENOB, and 10 Msample/s, Walden FoM is about $0.977$ pJ/conversion-step.

### 4.11 Architecture Comparison and Practical Selection

| Architecture | Conversion principle | Main strength | Principal cost | Typical fit |
|---|---|---|---|---|
| Flash | Parallel thresholds | Very fast decisions | Exponential comparator count, loading, power | Fast modest-resolution acquisition, sub-ADCs |
| SAR | Sequential binary search | Efficient, low latency | Acquisition and DAC settling, matching | MCU, control, precision acquisition |
| Pipeline | Quantize and amplify residue in stages | High sustained throughput | Latency, amplifier accuracy, calibration | Wideband receivers, instruments |
| Sigma-delta | Oversample and shape error | High in-band precision | Filter latency, bandwidth and stability tradeoffs | Audio, sensors, precision measurement |
| Counter/tracking | Search with a ramp or one-step updates | Simple logic | Slow or slope-limited response | Educational and slow measurement systems |
| Dual-slope | Integrate and measure return time | Precision and mains rejection | Long conversion interval | Multimeters |
| Time-interleaved | Stagger multiple cores | Higher aggregate rate | Channel mismatch and timing skew | High-speed scopes and receivers |

These are tendencies, not universal sample-rate or bit-depth boundaries. Modern converters combine architectures, calibration, and digital assistance.

**PCB implementation.** Place reference decoupling and supply bypassing according to the converter's requirements; the reference may have pulsed load currents. Keep clock return paths controlled, differential routes symmetric where needed, and digital switching currents away from sensitive analog paths. A continuous ground plane often gives better return paths than arbitrary split grounds. Use the manufacturer's layout and grounding guidance rather than a universal “always split analog and digital ground” rule. Protect inputs without adding excessive leakage or nonlinear capacitance. Check driver stability into the sampling network.

**Selection examples:** for an MCU sensor, budget source impedance, acquisition time, input range, reference drift, and effective noise. For audio, prioritize audible-band dynamic range, THD+N, sample-rate options, and filter latency. For SDR, prioritize SFDR with blockers, analog bandwidth, jitter, and usable band. For FPGA systems, also budget interface lanes, timing, clock-domain crossing, power rails, and downstream data capacity: a 14-bit 100 Msample/s stream alone is 1.4 Gbit/s before interface overhead.

**Misconceptions:** bits are not accuracy; reference voltage is not necessarily supply voltage; differential inputs are not DPCM; pipeline throughput is not inverse latency; a sigma-delta output bit is not a complete precision sample.

**Revision:** all ADCs classify analog input using a reference, but differ in how they search thresholds and distribute work across time. Acquisition, reference quality, noise, linearity, timing, and interface design determine real utility.

## Chapter 5 — Quantization

This chapter builds on [sampling](#chapter-3--sampling-theory) and [ADC operation](#chapter-4--analog-to-digital-conversion). Sampling chooses **when** to observe, quantization chooses **which amplitude representative** to use, and encoding chooses **which bit pattern** represents it. Throughout this chapter, $e_q=x-Q(x)$. The reconstruction-error notation $e=Q(x)-x$ used in earlier chapters is its negative; squared errors and SQNR are identical under either convention.

```mermaid
flowchart LR
    A[Continuous time and continuous amplitude] --> S[Sampling at n Ts]
    S --> B[Discrete time and continuous amplitude]
    B --> Q[Quantization to M reconstruction levels]
    Q --> C[Discrete time and discrete amplitude]
    C --> E[Encoding indices into N bit words]
    E --> D[Digital sample stream]
```


### 5.1 Why Quantization Is Necessary

Sampling alone produces a sequence of real-valued amplitudes. Representing an arbitrary real number exactly could require infinitely many bits. A finite-memory computer or finite-rate link instead selects one of a finite number of allowed representatives. **Quantization** is this many-to-one amplitude mapping. It sacrifices information to obtain finite storage, processing, and transmission requirements.

A quantizer partitions the input axis using **decision thresholds** $t_i$. Inputs in interval $[t_i,t_{i+1})$ map to **reconstruction level** $r_i$. A separate encoder maps index $i$ to bits. Reassigning binary labels does not change quantization distortion if the receiver correctly reverses the labeling.

```mermaid
flowchart LR
    X[Sample amplitude] --> T[Compare with decision thresholds]
    T --> K[Quantizer bin index]
    K --> E[Binary label]
    E --> D[Decode label]
    D --> R[Reconstruction level]
```

For example, a sampled 1.234567 V can be stored as one of 256 bins over a selected range. Taking more samples in time does not by itself increase the number of available amplitude levels. Conversely, adding amplitude levels does not capture missing high-frequency time variation.

### 5.2 Levels, Bits, and Bit Rate

Let $M$ be the number of quantization levels and $N$ the fixed bits/sample. There are $2^N$ distinct binary words, so when all words correspond to one level,

$$M=2^N\quad\Longrightarrow\quad N=\log_2M.$$

The count follows from $N$ binary positions with two independent choices each: $2\times2\times\cdots\times2=2^N$. For a uniform quantizer spanning $[V_{min},V_{max})$, $M$ bins tile the span, so $M\Delta=V_{max}-V_{min}$ and

$$\boxed{\Delta=\frac{V_{max}-V_{min}}{M}=\frac{V_{max}-V_{min}}{2^N}}.$$

Here $\Delta$ is volts per LSB; $V_{min}$ and $V_{max}$ are analog range boundaries in volts. Resolution specifies this nominal granularity, whereas accuracy also depends on the errors in [ADC performance](#49-adc-performance-static-errors).

For the **same 0–3.3 V span** in all examples:

| Bit depth $N$ | Levels $M$ | Calculation | Step $\Delta$ | Half-LSB bound for midpoint reconstruction |
|---|---:|---|---|---|
| 8 | 256 | $3.3/256$ V | 12.890625 mV | 6.4453125 mV |
| 10 | 1,024 | $3.3/1024$ V | 3.22265625 mV | 1.611328125 mV |
| 12 | 4,096 | $3.3/4096$ V | 805.6640625 μV | 402.83203125 μV |
| 16 | 65,536 | $3.3/65536$ V | 50.35400390625 μV | 25.177001953125 μV |

For example, an ideal 10-bit floor-code ADC with $x=1.000$ V gives $k=\lfloor1/0.00322265625\rfloor=310$ (`0100110110`). Its bin is $[0.9990234375,1.00224609375)$ V. Midpoint reconstruction is 1.000634765625 V, so $e_q=-0.634765625$ mV. Extra resolution helps only if analog noise, reference accuracy, and settling support it.

If $M$ is not a power of two, a fixed-length representation requires

$$N_{min}=\lceil\log_2M\rceil.$$

For 10 levels, 3 bits gives only 8 words, so 4 bits are needed and 6 of the 16 codewords are unused. Variable-length entropy coding may lower average bits/sample if probabilities and framing permit; that is a different representation from independent fixed-length words.

At $F_s$ samples/s and $N$ bits/sample, raw single-channel payload rate is

$$R_b=F_sN\quad\mathrm{bit/s}.$$

For $C_{ch}$ channels, $R_b=C_{ch}F_sN$. This excludes packet headers, line coding, synchronization, error correction, and sample-word padding. The symbol $C_{ch}$ here is channel count, not capacitance.

**Why $MF_s$ is generally wrong:** $M$ counts amplitude choices, not bits. With $M=256$, $N=8$, and $F_s=8$ ksample/s, the rate is $64$ kbit/s, not $2.048$ Mbit/s. A one-hot internal code could use 256 physical bits, but that is not minimum fixed-length binary encoding.

**Worked storage example:** stereo audio at 48 ksample/s and 24 bits/sample is $2\times48{,}000\times24=2.304$ Mbit/s. Ten seconds holds 23.04 Mbit = 2.88 MB using decimal MB, before file headers. If a serial bus pads each sample to 32 bits, bus payload slots need $3.072$ Mbit/s before other overhead even though the audio precision is 24 bits.

### 5.3 Uniform, Nonuniform, Midrise, and Midtread Quantizers

A **uniform** quantizer has equal-width interior bins, usually step $\Delta$. A **nonuniform** quantizer uses variable widths, often smaller where samples are more probable or where errors are more perceptually important.

An ideal infinite-range **midrise** quantizer has a decision boundary at zero, with nearest reconstruction levels at $\pm\Delta/2$:

$$Q_{rise}(x)=\Delta\left(\left\lfloor x/\Delta\right\rfloor+\frac12\right).$$

An ideal infinite-range **midtread** quantizer has a zero-valued reconstruction interval:

$$Q_{tread}(x)=\Delta\left\lfloor x/\Delta+\frac12\right\rfloor.$$

Its zero bin is approximately $[-\Delta/2,\Delta/2)$. Tie handling at exact boundaries is a convention. Finite implementations clip to a specified set of levels. A symmetric finite midtread system naturally has an odd number of levels if zero and symmetric nonzero pairs are included; a $2^N$-code implementation needs an explicitly specified endpoint asymmetry or unused code.

For a range $[-A,A)$ with $M$ uniform midrise bins, $\Delta=2A/M$ and $r_k=-A+(k+1/2)\Delta$. In the unipolar floor-code ADC convention, $k=\lfloor x/\Delta\rfloor$ is an index, not yet the reconstructed voltage. Choosing $r_k=(k+1/2)\Delta$ yields centered error in an interior bin; choosing $r_k=k\Delta$ yields lower-edge error.

**Rounding versus truncation.** Nearest-level rounding in a uniform infinite quantizer gives $|e_q|\le\Delta/2$. Positive-input floor truncation to a lower grid point gives $0\le e_q<\Delta$ with error $e_q=x-Q(x)$. For signed numbers, truncation toward zero and floor toward negative infinity differ. Signed fixed-point arithmetic right shifts commonly round negative values toward negative infinity; exact language/operator semantics must be checked.

For a finite uniform midpoint quantizer, including explicit saturation, use

$$k(x)=\min\left(M-1,\max\left(0,\left\lfloor\frac{x-V_{min}}{\Delta}\right\rfloor\right)\right),\qquad Q(x)=V_{min}+\left(k(x)+\frac12\right)\Delta.$$

Interior decision boundaries are $t_i=V_{min}+i\Delta$, $i=1,\ldots,M-1$. Bin centers are equally spaced; the saturation rule maps out-of-range inputs to an extreme center rather than wrapping the index. For exact top endpoint $x=V_{max}$, this rule yields the last center, half an LSB below it.

```mermaid
flowchart LR
    X[Input amplitude x] --> O[Subtract lower range boundary]
    O --> D[Divide by Delta and take floor]
    D --> S[Clamp index to zero through M minus one]
    S --> R[Map index to bin midpoint]
    S --> B[Encode bin index]
```

The following diagram compares behavior around zero for the same $\Delta$; it is a decision-rule diagram, not a plotted transfer characteristic.

```mermaid
flowchart TD
    X[Input near zero] --> R[Midrise rule]
    X --> T[Midtread rule]
    R --> RN[Minus Delta to zero maps to minus Delta over two]
    R --> RP[Zero to Delta maps to plus Delta over two]
    T --> TZ[Minus Delta over two to plus Delta over two maps to zero]
```

Intervals in the diagram include the lower endpoint and exclude the upper. Midrise has a step through zero; midtread has a tread at zero. Their midpoint/threshold locations differ even if step sizes agree.

### 5.4 Complete Uniform Quantization Example

Use a 3-bit midrise quantizer over $[-1,1)$ V. There are 8 levels, and $\Delta=2/8=0.25$ V.

| Code | Input bin (V) | Reconstruction (V) |
|---|---|---:|
| 000 | $[-1,-0.75)$ | −0.875 |
| 001 | $[-0.75,-0.50)$ | −0.625 |
| 010 | $[-0.50,-0.25)$ | −0.375 |
| 011 | $[-0.25,0)$ | −0.125 |
| 100 | $[0,0.25)$ | 0.125 |
| 101 | $[0.25,0.50)$ | 0.375 |
| 110 | $[0.50,0.75)$ | 0.625 |
| 111 | $[0.75,1)$ | 0.875 |

For $x=0.62$ V, normalized position is $(0.62+1)/0.25=6.48$, so index is 6, bits `110`, reconstruction 0.625 V, error $e_q=-0.005$ V. For $x=-0.10$ V, index 3 reconstructs −0.125 V, error $e_q=+0.025$ V. Zero maps to +0.125 V under the selected boundary rule: a midrise quantizer has no zero output.

If $x=1.30$ V, saturation at 0.875 V gives $e_q=+0.425$ V, exceeding half a step. This is **overload distortion**. The $\pm\Delta/2$ bound applies only inside the supported range with midpoint reconstruction. Small errors within valid bins are **granular distortion**.

### 5.5 Quantization Error and Mean-Square Error Derivation

Define the lesson's quantization error as

$$\boxed{e_q(x)=x-Q(x)},\qquad Q(x)=x-e_q(x).$$

Within a bin centered at $r_i$, write $x=r_i+u$ with $-\Delta/2\le u<\Delta/2$. Since $Q(x)=r_i$, $e_q=u$ and

$$|e_q|\le\Delta/2.$$

The boundary qualification and tie convention determine equality. This is an exact ideal bound for supported nearest-level bins, not a guarantee for overloaded or nonideal hardware. Comparator offset, DNL, and analog noise can invalidate the nominal half-LSB bound; the overloaded example in Section 5.4 demonstrates why the range qualification matters.

For the statistical approximation, require fine bins relative to variations in the input PDF, negligible overload, and sufficiently rich signal excursion. The centered error PDF is modeled as

$$p_{e_q}(u)=\begin{cases}1/\Delta,&-\Delta/2\le u\le\Delta/2,\\0,&\text{otherwise}.\end{cases}$$

It integrates to one; its mean is $E[e_q]=(1/\Delta)[u^2/2]_{-\Delta/2}^{\Delta/2}=0$. Therefore $\sigma_q^2=E[(e_q-E[e_q])^2]=E[e_q^2]$.

Integrating the modeled mean-square error gives

$$\sigma_q^2=E[e_q^2]=\int_{-\Delta/2}^{\Delta/2}u^2\frac{du}{\Delta}
=\frac1\Delta\left[\frac{u^3}{3}\right]_{-\Delta/2}^{\Delta/2}
=\frac1\Delta\frac{2(\Delta/2)^3}{3}=\boxed{\frac{\Delta^2}{12}}.$$

Therefore rms error is $\sigma_q=\Delta/\sqrt{12}$. “Noise power” here means mean-square voltage; actual watts across a resistor $R$ would be $\sigma_q^2/R$. SNR ratios cancel a common load resistance.

For lower-edge truncation with uniform $e_q$ on $[0,\Delta]$,

$$E[e_q]=\Delta/2,\qquad E[e_q^2]=\Delta^2/3,\qquad \operatorname{var}(e_q)=\Delta^2/12.$$

This distinction matters: variance after removing bias is not total mean-square error. The familiar zero-mean quantization-noise model must not be applied unchanged to biased lower-edge reconstruction.

For $\Delta=1$ mV, centered rms error is $0.288675$ mV and mean-square error is $8.3333\times10^{-8}\,\mathrm{V^2}$. Halving $\Delta$ quarters error power and approximately improves SQNR by 6.02 dB if signal power stays fixed.

### 5.6 Derivation of $6.02N+1.76$ dB

Define signal-to-quantization-noise ratio using consistent mean-square units and the same observation bandwidth:

$$P_s=E[x^2],\qquad P_q=E[e_q^2],\qquad \mathrm{SQNR}=\frac{P_s}{P_q},\qquad \mathrm{SQNR}_{dB}=10\log_{10}\frac{P_s}{P_q}.$$

If a nonzero error mean is removed, the resulting variance-based ratio is different from this total-MSE ratio and must be labeled accordingly. Signal power here excludes an irrelevant DC bias when assessing an AC waveform.

Consider a uniform $N$-bit quantizer with bipolar span $2A$, step $\Delta=2A/2^N$, and a full-scale sine $x(t)=A\sin(2\pi f_0t)$. Ignore negligible endpoint issues and assume no clipping. Sine mean-square voltage is $A^2/2$. With centered error variance $\Delta^2/12$,

$$\mathrm{SQNR}=\frac{A^2/2}{\Delta^2/12}=\frac{6A^2}{\Delta^2}
=\frac32\,2^{2N}.$$

Taking 10-logarithms:

$$\mathrm{SQNR}_{dB}=10\log_{10}(3/2)+20N\log_{10}2
\approx1.7609+6.0206N.$$

For 8 bits, this is about 49.93 dB. For 12 bits, about 74.01 dB. A sine with peak $a<A$ lowers this ideal ratio by $20\log_{10}(a/A)$: a half-amplitude sine loses 6.02 dB. With a DC bias in a unipolar ADC, the useful signal is the AC sine component, not DC-inclusive total power.

The assumptions are crucial: uniform centered quantization, sufficient signal excursion, no overload, and an error process sufficiently decorrelated for the noise interpretation. The formula is not a universal law for all waveforms, companded PCM, very small DC inputs, or a noisy real ADC. [Analog Devices MT-001](https://www.analog.com/media/en/training-seminars/tutorials/MT-001.pdf) is a useful independent reference for the ideal sine benchmark and its limitations.

Adding one bit doubles the number of bins for a fixed span, halves $\Delta$, and quarters $P_q=\Delta^2/12$. With unchanged signal power,

$$\Delta\mathrm{SQNR}_{dB}=10\log_{10}4=6.0206\ \mathrm{dB}.$$

For $[-1,+1]$ V full-scale sine amplitude, $P_s=0.5\,\mathrm{V^2}$:

| Bits | Step $\Delta=2/2^N$ | $P_q=\Delta^2/12$ ($\mathrm{V^2}$) | Ideal full-scale sine SQNR |
|---|---|---|---|
| 8 | 7.8125 mV | $5.086263\times10^{-6}$ | $10\log_{10}(0.5/P_q)=49.93$ dB |
| 12 | 488.28125 μV | $1.986821\times10^{-8}$ | $10\log_{10}(0.5/P_q)=74.01$ dB |
| 16 | 30.517578125 μV | $7.761021\times10^{-11}$ | $10\log_{10}(0.5/P_q)=98.09$ dB |

These are analytical benchmarks, not measured converter performance. Practical tests generally leave a little headroom to avoid endpoint clipping.

| Quantity | Denominator or interpretation | Why it differs from ideal SQNR |
|---|---|---|
| SQNR | Quantization error only | Ignores other converter/circuit errors |
| SNR | Integrated noise, with stated harmonic exclusions | Includes thermal, reference, and other noise contributions |
| SINAD | Noise plus distortion | Counts harmonics/clipping products as well as noise |
| ENOB | Bit-equivalent value inferred from SINAD | A performance interpretation, not a separate power ratio or output word length |

See [Section 4.10](#410-adc-performance-dynamic-errors-and-figures-of-merit) for the ENOB equation, amplitude qualifications, and measurement definitions. Correlated quantization errors can contribute discrete harmonics, so practical spectral SNR and total-error SQNR must not be equated automatically.

### 5.7 When the Noise Model Fails

Quantization is deterministic given its input and transfer function. A constant input may always return the same code; the error is then a constant bias, not white noise. A periodic low-amplitude input may produce harmonics or idle patterns. Coherently sampled sinusoids can have correlated error. Overload creates nonlinear clipping; a larger number of bits does not repair insufficient analog range.

The model becomes useful when many bins are exercised and error is effectively decorrelated, or with suitable dither. Distinguish the approximately uniform **amplitude distribution** of error from a flat **frequency spectrum**: one does not automatically prove the other.

**Dynamic range** depends on full-scale definition, waveform crest factor, and noise bandwidth. A high-crest-factor waveform needs headroom; its average power is lower than a full-scale sine's for the same clipping limit. SNR, SQNR, and dynamic range may consequently have different numerical values even in the same system.

### 5.8 Dither and Noise Shaping

**Dither** is deliberately added noise that breaks deterministic correlation between signal and quantization error. It can reveal changes smaller than one LSB statistically by causing code probabilities to vary with the input. It does not make an individual code infinitely precise.

A common audio choice is triangular probability density dither formed by adding two independent uniform random variables of width $\Delta$ each, producing support $[-\Delta,\Delta]$. Under ideal nonoverloaded rounding, this controls signal-dependent error moments but raises noise. Subtractive dither adds a known random sequence before quantization and subtracts it after reconstruction; exact matching and suitable probability conditions can make error independent of input. Ordinary non-subtractive dither remains in the output.

More explicitly, with dither $d$ and signal $x$, a nonsubtractive output is $y=Q(x+d)$; its lesson-sign total error is $x-y=e_q(x+d)-d$. For subtractive dither, $y=Q(x+d)-d$ and $x-y=e_q(x+d)$. The receiver must reproduce the exact dither sequence and timing for subtraction to work.

For centered uniform quantization, independent TPDF dither may be generated as $d=u_1+u_2$ with $u_i\sim U(-\Delta/2,\Delta/2)$. Its variance is $\Delta^2/6$. Under the usual nonoverloaded ideal nonsubtractive TPDF conditions, total output error has signal-independent first two moments and variance $\Delta^2/4$, rather than the undithered model's $\Delta^2/12$. This raises the ideal noise power by a factor of three (4.77 dB) while suppressing objectionable signal-correlated tones. It does not guarantee every higher-order statistic is independent of input.

Dither needs headroom because the added noise can trigger saturation. It costs noise floor and may be undesirable when analog circuit noise already provides sufficient randomization. Averaging dithered measurements can improve estimation of a stable input, but discarding time-varying signal bandwidth is a separate tradeoff. For digital audio, it is commonly considered when reducing word length, not a substitute for preventing overload.

**Noise shaping** uses feedback/error filtering to redistribute error spectrum, often away from a desired low-frequency band. It does not eliminate error energy and requires out-of-band filtering, adequate headroom, and loop stability. Dither randomizes error; shaping redistributes its spectrum. They can be used together.

### 5.9 Nonuniform, Adaptive, and Lloyd–Max Quantization

Speech spends much time at low amplitudes, so equal absolute step size can give poor relative precision for quiet speech. Nonuniform quantizers allocate small steps near zero and larger steps at high magnitudes. Companding realizes this by compressing, uniformly quantizing in the compressed domain, and expanding at the receiver; Chapter 7 develops the introductory laws.

Relative error scales approximately as $\Delta/(\sqrt{12}|x|)$ for a locally resolved amplitude. With a uniform 1 mV step, local rms granular error is about 0.289 mV: roughly 0.0289% of 1 V but 28.9% of 1 mV. Near a single code this statistical estimate becomes unreliable, illustrating why quiet signals need special attention.

A centered Laplace PDF, $p(x)=e^{-|x|/b}/(2b)$ with scale $b>0$, is a useful illustrative model of a sharply peaked amplitude distribution, not an exact universal law of speech. For symmetric quantizer range $[-A,A]$, this model has overload-tail probability $P(|x|>A)=e^{-A/b}$. Increasing $A$ lowers overload probability but increases uniform $\Delta=2A/M$, raising granular distortion for fixed $M$. Decreasing $A$ reverses the compromise. Nonuniform allocation improves precision where probability is high but sacrifices precision elsewhere; large-amplitude outliers can still clip.

**Companding connection.** Compression maps a wide input-amplitude range into a smaller relative span, quantization acts in that domain, and expansion approximately reverses the mapping. The [transmitter/receiver diagram and local-step derivation in Section 7.1](#71-why-speech-motivates-nonuniform-quantization) and the [normalized μ-law and A-law equations in Section 7.2](#72-μ-law-and-a-law) are the shared definitions for this chapter. G.711 uses standardized segmented characteristics and code mappings; the continuous logarithmic formulas alone are not a bit-exact encoder. [Section 6.2](#62-g711-8-khz-8-bits-and-ds0) connects this to 64 kbit/s speech. Detailed G.711 encoding/decoding remains pending study.

**Adaptive quantization** changes step size using recent signal statistics or a shared state rule. It can follow changing amplitude but risks overload during fast transients and granular noise when steps are too large. Transmitter and receiver must agree on the adaptation state; transmitted side information or identical decoder-side rules provide synchronization.

**Lloyd–Max scalar quantization** minimizes mean-square distortion for an assumed input probability density $p(x)$ and fixed number of levels. With bins $[t_i,t_{i+1})$ and outputs $r_i$,

$$D=\sum_i\int_{t_i}^{t_{i+1}}(x-r_i)^2p(x)\,dx.$$

Decision region $i$ is the set of inputs assigned to level $r_i$. With ordered scalar levels and squared error, these regions are intervals. The source PDF weights errors: a large error in a probable region contributes more expected distortion than the same error in a rare region. The two necessary stationarity conditions are derived by varying levels and boundaries separately; they do not in general establish a unique global optimum.

For fixed thresholds, setting the derivative with respect to $r_i$ to zero gives

$$\frac{\partial D}{\partial r_i}=2\int_{t_i}^{t_{i+1}}(r_i-x)p(x)\,dx=0.$$

Rearrange to $r_i\int p(x)\,dx=\int xp(x)\,dx$, assuming the region has positive probability. Hence the **centroid condition** is

$$r_i=\frac{\int_{t_i}^{t_{i+1}}xp(x)\,dx}{\int_{t_i}^{t_{i+1}}p(x)\,dx}=E[x\mid t_i\le x<t_{i+1}].$$

For fixed adjacent reconstruction values and squared error, the boundary is where the two errors are equal:

$$(t_i-r_{i-1})^2=(t_i-r_i)^2\quad\Rightarrow\quad t_i=(r_{i-1}+r_i)/2.$$

The same boundary result follows by differentiating adjacent-region integrals:

$$\frac{\partial D}{\partial t_i}=p(t_i)\left[(t_i-r_{i-1})^2-(t_i-r_i)^2\right]=0.$$

When $p(t_i)>0$ and adjacent levels are distinct, division and expansion give $2t_i(r_i-r_{i-1})=r_i^2-r_{i-1}^2$, so $t_i=(r_{i-1}+r_i)/2$: the **nearest-neighbor condition**. If the PDF vanishes across a gap, boundaries within that gap may be nonunique.

A practical iteration is: initialize ordered levels; place midpoint boundaries; integrate the PDF to update each level to its centroid; recompute distortion; repeat until distortion improvement is below a specified tolerance. Handle zero-probability bins explicitly, and use fixed support or unbounded tail bins according to the source model. Multiple initializations help assess local minima. [MathWorks's Lloyd algorithm documentation](https://www.mathworks.com/help/comm/ref/lloyds.html) describes a practical partition/codebook optimization interface; the derivations above do not require that toolbox.

Iterating centroid and midpoint updates lowers or preserves distortion but can converge to a local solution and depends on the assumed distribution. For uniform input on $[-1,1]$ and two levels, symmetry gives threshold 0 and centroids −0.5, +0.5. Each bin width is 1, so distortion is $1/12$. For other distributions the optimal bins need not be uniform. A speech-oriented perceptual objective may differ from plain MSE.

### 5.10 Speech, Audio, and Fixed-Point DSP

Speech codecs may quantize samples, prediction residuals, spectral parameters, or vector indices. Their bit rates cannot always be interpreted as the number of raw amplitude bits in an ADC. Audio conversion and DSP must manage clipping, accumulated rounding noise, and perceptually objectionable tones.

In fixed-point design, define the number format before doing arithmetic. Here a signed 16-bit value with 15 fractional bits represents $q/2^{15}$ for integer $q\in[-32768,32767]$, range $[-1,1-2^{-15}]$ and step $2^{-15}$. Naming conventions such as “Q1.15” vary on whether the sign is included; the explicit range removes ambiguity.

Example: $x=0.3$ gives $0.3\times32768=9830.4$. Nearest integer 9830 reconstructs $0.29998779296875$, with $e_q=+0.00001220703125$. Two 16-bit operands multiply into a signed 32-bit product with 30 fractional bits. Returning to the original fractional precision requires a defined shift and rounding rule, then saturation if the result overflows.

An FIR sum of $K$ worst-case coherent products may need up to $\lceil\log_2K\rceil$ additional integer guard bits beyond an individual product's range. Tighter bounds use $|y[n]|\le\max|x[n]|\sum_k|h[k]|$. Wraparound causes large discontinuities; saturation limits magnitude but is still nonlinear. Quantized coefficients shift filter poles and zeros, and IIR feedback can cause limit cycles. FPGA design should budget errors at each truncation point instead of assuming one output word length describes the entire datapath.

For FPGA word-length reduction, retain guard bits through the arithmetic, choose a rounding rule, test the rounded value against the destination range, and then saturate. Rounding itself can carry into a new most-significant bit, so checking overflow only before rounding can fail.

```mermaid
flowchart LR
    A[ADC sample words] --> M[Full precision fixed point multiply]
    M --> C[Wide accumulator with guard bits]
    C --> R[Scale and round discarded fractional bits]
    R --> S[Detect overflow and saturate]
    S --> W[Reduced width output register]
    W --> F[FFT detector or receiver processing]
```

For a small signed example with 8 bits and 4 fractional bits, representable range is $[-8,7.9375]$ with step 0.0625. An arithmetic result 9.0 corresponds to integer 144: wrapping into 8 bits gives −112, or −7.0, while saturation gives integer 127, or 7.9375. Both lose information, but wraparound creates a particularly large discontinuity. Nearest-level reconstruction of 0.30 gives 0.3125 ($e_q=-0.0125$); floor gives 0.25 ($e_q=+0.05$).

**FFT precision.** Each radix-2 butterfly adds/subtracts two complex values; a conservative unscaled implementation permits one additional magnitude bit per stage, up to $\log_2L$ stages for an $L$-point radix-2 FFT, with additional care for complex twiddle multiplication and input range definition. Stage scaling or block floating point limits overflow at the cost of precision. Twiddle coefficient errors and rounding at each stage can raise a spectral floor or create deterministic spurs; the single-ADC SQNR formula is not a complete FFT error model.

**FIR precision.** Keep sufficient product/accumulator width using the bound already given, then round once when feasible. Coefficient quantization perturbs frequency response even if the accumulator never overflows. For example, eight unit-gain worst-case coherent terms can require three additional guard bits relative to one term; a normalized FIR may admit a tighter bound from $\sum|h[k]|$.

**Radar and receiver consequences.** Weak radar echoes or modulation details may be buried by rounding noise after mixing, FFTs, and accumulation. Periodic error can look like a target or spur. Clipping of strong clutter/blockers creates broadband distortion or in-band intermodulation. Track fixed-point scaling through range/Doppler FFTs, matched filters, digital mixers, and channel filters, and verify bit-accurate outputs against a high-precision reference; do not assume quantization errors at successive stages are independent.

### 5.11 MATLAB Quantizer and SQNR Experiment

The original compact 8-bit example is retained below, with error sign aligned to $e_q=x-Q(x)$. For the full **8-bit versus 12-bit comparison**, run [experiments/quantization_demo.m](experiments/quantization_demo.m) from the project directory:

```matlab
run('experiments/quantization_demo.m')
```

The standalone script uses the same input and span for both resolutions, computes empirical signal/error mean squares and SQNR, and plots both time-domain outputs and errors. It also plots 8-level midrise and midtread transfer functions to complement the decision diagrams. No toolbox is required. The analytical benchmark is corrected for its 0.9-full-scale sine amplitude; quantization error is deterministic, so finite-record SQNR need not exactly match that benchmark.

```matlab
N = 8; A = 1; M = 2^N; Delta = 2*A/M;
L = 65536; n = 0:L-1;
% Integer record cycles; leave one step of endpoint headroom.
x = (A-Delta)*sin(2*pi*997*n/L);
idx = floor((x+A)/Delta);
idx = min(max(idx,0),M-1);
xq = -A + (idx+0.5)*Delta;
e_q = x-xq;
sqnr = 10*log10(mean(x.^2)/mean(e_q.^2));
fprintf('Simulated SQNR: %.3f dB\n',sqnr);
fprintf('Ideal full-scale sine benchmark: %.3f dB\n',6.0206*N+1.7609);
figure;
subplot(2,1,1); stairs(x(1:400)); hold on; stairs(xq(1:400));
legend('Input','Quantized'); ylabel('Amplitude'); grid on;
subplot(2,1,2); plot(e_q(1:400)); ylabel('Error'); xlabel('Sample'); grid on;
```

**Execution status (2026-11-07):** a MATLAB R2026a launcher was found, but batch execution exited with code 1 and produced no MATLAB output or log, including on a retry with logging enabled. Script syntax and numerical formulas were reviewed; successful MATLAB simulation and plot generation have **not** been verified. The values printed when the script runs are simulated finite-record results, not hardware measurements or a guaranteed exact match to the statistical benchmark. Altering phase, amplitude, or coherent cycles can change the error pattern.

**Misconceptions:** $M$ levels need $\log_2M$ bits only for power-of-two $M$; quantization is not binary encoding; white-noise modeling is conditional; overload error is not bounded by half an LSB; higher bit depth does not improve analog front-end noise automatically.

**Revision:** define thresholds, levels, range, tie rule, and reconstruction first. Derive error using those definitions. Bit rate counts bits per sample, and real quality depends on clipping, noise statistics, and signal characteristics.

### 5.12 Granular Distortion, Overload, and Signal Dynamic Range

**Granular distortion** is finite-step error while the signal remains inside the designed range. **Overload distortion** occurs when the required representative exceeds the supported outer range. **Saturation** is the quantizer rule that holds the output at an extreme level. **Clipping** describes waveform flattening caused by this rule or by a separate analog amplifier/ADC input limit. Analog clipping before the ADC remains even if a later digital quantizer has ample range.

For the eight-level $[-1,1]$ V example, interior error magnitude is at most 0.125 V. A 1.30 V input saturates at 0.875 V and has $e_q=0.425$ V, or 3.4 times that granular bound. Doubling a signal that previously peaked at 0.8 V causes peaks of 1.6 V; the same quantizer now has 0.725 V error at those peaks. Increasing bit depth reduces interior steps but leaves the span boundary essentially unchanged, so it cannot fix this overload.

For a 12-bit $[-1,1]$ V quantizer, model rms granular error is $0.48828125/\sqrt{12}=0.140955$ mV. A sine peaking at 0.8 V has ideal SQNR $74.01+20\log_{10}(0.8)\approx72.07$ dB; a 1 mV peak sine has a formal model prediction of 14.01 dB but spans only about four bins peak-to-peak, so error correlation makes the white-noise approximation questionable. These are calculations, not measured data.

Signal dynamic range describes the ratio between the largest usable signal and a specified smallest usable signal/noise reference. State bandwidth, clipping probability, and whether peaks or rms levels are compared. For a low-amplitude sine, **relative** error can be large even without overload. High-crest-factor waveforms need extra peak headroom, lowering average SQNR at fixed span.

In **audio**, granular error may become hiss or signal-correlated tonal distortion; overload makes harsh nonlinear waveform changes and harmonics. In **radar**, weak targets can be obscured by error or false spectral components, while strong clutter consumes headroom. In **communication receivers**, blockers or high OFDM peaks may clip and create in-band distortion and spectral regrowth. Gain control balances weak-signal resolution against large-signal overload; increasing analog gain cannot simultaneously solve both when the required dynamic range exceeds the converter's capability.

### 5.13 Modern Quantization Applications and Neural Networks

| Application | What is quantized | Main design concern |
|---|---|---|
| Microcontroller sensing | Sensor voltage bins | Choose useful LSB size alongside reference/noise/settling accuracy; see [Section 8.1](#81-microcontrollers-and-iot-sensing) |
| Audio conversion | Sample amplitudes and DSP words | Audible noise, low-level tones, clipping, and dither |
| Sigma-delta conversion | High-rate loop signal | Shape error out of band, then filter and decimate; see [Section 4.7](#47-sigma-delta-adc) |
| FPGA processing | Products, accumulators, coefficients | Word length, overflow, rounding, latency, and resources |
| Neural-network inference | Weights and sometimes activations | Quantization range, outliers, scale granularity, model accuracy, and hardware support |

Neural-network quantization applies the same finite-representative idea to numerical tensors rather than converting a new analog voltage. A common affine mapping is

$$q=\operatorname{clip}\left(\operatorname{round}(x/s)+z,q_{min},q_{max}\right),\qquad \hat{x}=s(q-z),$$

where $s>0$ is scale in tensor units per integer step, $z$ is an integer zero point, and $q$ is the stored integer. Signed INT8 has 256 possible bit patterns, commonly integer range $[-128,127]$; signed INT4 has 16, commonly $[-8,7]$. Specific quantizers may reserve codes or use symmetric subsets. With $s=0.02$ and $z=0$, $x=0.73$ lies on a tie between 36 and 37; a ties-to-even rule chooses 36 and reconstructs 0.72, while another declared tie rule can choose 37. Specify rounding semantics just as in an ADC model.

For the same span, four-bit quantization has much coarser steps than eight-bit quantization. Packed INT8/INT4 **weight storage** ideally uses one quarter/one eighth of FP32 weight bits, before scale metadata, padding, and other tensors. This does not guarantee proportional end-to-end speed or memory savings. Activations may remain at higher precision, and dot products often use wider accumulators. Per-channel or per-block scales reduce outlier impact relative to one scale per tensor; calibration selects suitable ranges using representative data.

**Post-training quantization** estimates scales/ranges after training. **Quantization-aware training (QAT)** simulates rounding and clipping in the forward computation while training or fine-tuning higher-precision parameters, often with approximate gradients through nondifferentiable operations. It lets a model adapt to the intended numerical constraints but does not guarantee lossless accuracy. Deployment must reproduce the modeled scales, rounding, clipping, and supported operator precisions. See the primary [PyTorch QAT explanation](https://pytorch.org/blog/quantization-aware-training/) and [NVIDIA quantized-type documentation](https://docs.nvidia.com/deeplearning/tensorrt/latest/inference-library/work-with-quantized-types.html) for concrete workflows and implementation-specific support.

**Lesson revision:** identify the amplitude/code convention; compute $M$, $\Delta$, and the allowed range; derive $e_q=x-Q(x)$; separate granular from overload error; apply $\Delta^2/12$ and $6.02N+1.76$ only with their assumptions. Across ADCs, DSP, and inference, range selection and representation are as important as the nominal number of bits.

## Chapter 6 — PCM and Digital Telephony

### 6.1 PCM Transmitter and Receiver

Pulse code modulation transmits a binary description of quantized sample amplitudes. Its historical motivation was to exchange bandwidth and converter complexity for repeatable regeneration and convenient multiplexing. It is a source representation; it does not specify one unique line waveform or RF modulation.

```mermaid
flowchart LR
    V[Voice voltage] --> A[Anti alias filter]
    A --> S[Sample and hold]
    S --> Q[Quantizer or companding quantizer]
    Q --> E[Binary encoder]
    E --> F[Framing and channel interface]
    F --> C[Physical channel]
```

```mermaid
flowchart LR
    C[Physical channel] --> R[Clock recovery and symbol decisions]
    R --> F[Frame and channel separation]
    F --> D[Decode sample words]
    D --> X[Expand if companded]
    X --> A[DAC or interpolating DAC]
    A --> L[Reconstruction filter]
    L --> V[Analog voice]
```

The receiver recovers codewords, maps them to reconstruction values, and converts the sample sequence to a continuous waveform. Regeneration can remove channel waveform noise before decoding if decisions are correct; quantization error introduced at the source remains.

### 6.2 G.711, 8 kHz, 8 Bits, and DS0

G.711 specifies narrowband voice PCM using A-law or μ-law code mappings. Its fundamental channel format uses 8,000 samples/s and 8-bit codewords, yielding

$$R_{DS0}=8000\times8=64{,}000\ \mathrm{bit/s}=64\ \mathrm{kbit/s}.$$

The sampling choice follows telephone bandwidth and filter allowance. Eight bits is a standardized quality/bit-rate compromise **with companding**, not proof that eight uniform bits reproduce all audio accurately. The G.711 codeword includes sign and segmented amplitude information; it is not simply an unsigned linear 8-bit voltage value. Follow the normative tables for exact code inversion, segment boundaries, and conversions. See [ITU-T G.711](https://www.itu.int/rec/T-REC-G.711/en).

A **DS0** is a 64 kbit/s digital channel unit in the digital hierarchy. Carrying G.711 speech is a common use, but a 64 kbit/s channel is not intrinsically restricted to speech. Packetizing G.711 adds network overhead: for example, 20 ms contains 160 samples = 160 payload bytes. Headers and link overhead make the transported rate greater than the codec payload rate.

### 6.3 T1/DS1 Rate Derivation

A basic DS1 frame carries one 8-bit sample from each of 24 channels plus one framing bit:

$$L_{frame}=24\times8+1=193\ \mathrm{bits}.$$

With one frame per 125 μs,

$$R=193\times8000=1{,}544{,}000\ \mathrm{bit/s}=1.544\ \mathrm{Mbit/s}.$$

The 24 nominal channel slots carry $24\times64=1536$ kbit/s, and the extra framing-bit positions total 8 kbit/s. Framing patterns over superframes also support synchronization and, in some formats, other overhead functions. Traditional robbed-bit signaling reuses selected least-significant channel bits for signaling, reducing transparent data capacity and slightly altering speech samples. Thus 1.536 Mbit/s is the sum of nominal slots, not a promise of unrestricted user data in every configuration.

T1 commonly refers to the physical carrier system, DS1 to the 1.544 Mbit/s signal hierarchy; everyday usage often conflates them. Physical line coding does not change this frame arithmetic, though its properties affect transparency and synchronization.

### 6.4 E1 Rate Derivation

An E1 frame has 32 time slots of 8 bits:

$$L_{frame}=32\times8=256\ \mathrm{bits},\qquad R=256\times8000=2.048\ \mathrm{Mbit/s}.$$

In a common 30-voice-channel configuration, time slot 0 carries framing and related overhead, and time slot 16 carries signaling. The remaining 30 slots provide

$$30\times64=1920\ \mathrm{kbit/s}=1.920\ \mathrm{Mbit/s}$$

of voice sample payload. TS0 and TS16 together occupy 128 kbit/s, although the detailed signaling/framing organization extends across frames. Other configurations use slots differently; “E1 always has 30 channels” is too broad. The line rate remains 2.048 Mbit/s regardless of whether a particular slot carries voice or overhead. [ITU-T G.704](https://www.itu.int/rec/T-REC-G.704/en) defines relevant synchronous framing structures.

| Quantity | T1/DS1 basic framing | E1 common 30-channel voice framing |
|---|---:|---:|
| Frame rate | 8,000/s | 8,000/s |
| Frame length | 193 bits | 256 bits |
| Line rate | 1.544 Mbit/s | 2.048 Mbit/s |
| Nominal voice slots | 24 | 30 |
| Sum of voice-slot rates | 1.536 Mbit/s | 1.920 Mbit/s |
| Qualification | Robbed bits may occupy channel bits | TS0 framing, TS16 signaling in this configuration |

### 6.5 PCM Tradeoffs and Revision

PCM is easy to multiplex, regenerate, store, and process; it preserves a direct sample timeline and is simple compared with predictive codecs. It needs sampling clocks, filters, converter precision, and more source bits than many compressed speech representations. Quantization, overload, channel bit errors, and sample-clock mismatch remain possible. Compressed alternatives reduce rate by exploiting temporal redundancy or perceptual structure but add state, delay, and error sensitivity.

**Worked comparison:** 100 uncompressed G.711 channels require 6.4 Mbit/s of codec payload. This cannot fit into three E1 links configured for 30 voice channels each, even though their combined line rate is 6.144 Mbit/s: both payload and slot count fail. Four such E1 links supply 120 voice slots with total line rate 8.192 Mbit/s.

**Revision:** PCM is sample → quantize → encode. G.711 uses companded 8-bit words at 8 ksample/s. T1 and E1 include overhead, so line rate and usable voice payload are different quantities.

## Chapter 7 — Companding and Audio Processing (Foundational Overview)

**Lesson 1.7 — Companding and Speech Coding** is developed here in the existing subject chapter. This chapter establishes working intuition and essential equations. Exact G.711 bit mappings, full ADPCM adaptation, predictor design, and perceptual coding remain introductory topics pending later detailed lessons; see the tracked list below.

### 7.1 Why Speech Motivates Nonuniform Quantization

Speech includes quiet intervals, weak consonants, and much larger peaks. With fixed uniform $\Delta$, absolute error is roughly constant, so relative error becomes large for quiet signals. Companding applies a nonlinear **compressor** $c(x)$ before quantization and inverse **expander** $c^{-1}$ after decoding. Small-amplitude inputs receive more compressed-domain resolution per volt.

```mermaid
flowchart LR
    X[Normalized sample x] --> C[Compressor c x]
    C --> Q[Uniform quantization in compressed domain]
    Q --> B[Binary transport]
    B --> D[Decode reconstruction level]
    D --> E[Inverse expander]
    E --> Y[Reconstructed sample]
```

For small compressed-domain step $\Delta_y$, a local Taylor approximation gives input-referred step

$$\Delta_x\approx\frac{\Delta_y}{|c'(x)|}.$$

A large derivative near zero means fine amplitude resolution there. This approximation is local and fails at discontinuities or large steps. Companding cannot recover information lost at quantization or overload.

**Quiet-speech SQNR derivation.** Let $v$ be input voltage, $V_p>0$ the supported peak voltage in V, $x=v/V_p$ the dimensionless normalized sample, $N$ bits/sample, and $M=2^N$ levels. For uniform midpoint quantization over $[-V_p,V_p]$, $\Delta_v=2V_p/M$ V. Under the centered, nonoverloaded granular-error model of [Section 5.5](#55-quantization-error-and-mean-square-error-derivation),

$$P_q\approx\frac{\Delta_v^2}{12},\qquad P_s=\frac{a^2V_p^2}{2},\qquad
\mathrm{SQNR}\approx\frac32 M^2a^2,$$

where $0<a\le1$ is the dimensionless peak of a sine and $P_s,P_q$ are mean-square voltages in $\mathrm{V^2}$. Consequently,

$$\mathrm{SQNR}_{dB}\approx6.0206N+1.7609+20\log_{10}a.$$

For eight bits and $V_p=1$ V, the fixed step is 7.8125 mV and modeled rms error is 2.2553 mV. Peaks of 1 V, 0.1 V, and 0.01 V give model SQNRs 49.93, 29.93, and 9.93 dB. The last sine spans only 2.56 bins peak-to-peak, so its actual deterministic error can differ substantially from this noise approximation. Speech is not a stationary sine: these calculations explain level dependence, not a universal speech-quality score. Weak consonants and decaying syllables may occupy very few bins even while occasional peaks require the entire range.

**Physical intuition.** An invertible compressor stretches the amplitude axis near zero and crowds large magnitudes together. Here “compression” means reduced dynamic range: normalized quiet values actually become larger in magnitude. A logarithm turns multiplicative amplitude ratios approximately into additive differences. The expander restores amplitude scale after transport; it also transforms the quantization error, so it cannot undo lost distinctions. Analog nonlinear circuits can implement a companding characteristic, or a digital encoder can map higher-resolution linear ADC words directly to nonuniform codes. Digital processing cannot restore low-level detail already discarded by a coarse ADC.

Use $y=F(x)$ for a strictly increasing differentiable compressor, with dimensionless $x,y\in[-1,1]$. For two adjacent compressed thresholds separated by $\Delta_y$,

$$\Delta_y=F(x+\Delta_x)-F(x)
=F'(x)\Delta_x+O(\Delta_x^2)
\quad\Longrightarrow\quad
\boxed{\Delta_x\approx\frac{\Delta_y}{F'(x)}}.$$

Here $F'(x)>0$ is dimensionless, $\Delta_x$ is normalized input-bin width, and $\Delta_v=V_p\Delta_x$ V is physical width. The exact bin width is $F^{-1}(y+\Delta_y)-F^{-1}(y)$. For a general monotone decreasing law use $|F'(x)|$. With compressed-domain error $e_y=F(x)-Q_y(F(x))$, expansion gives $e_x=x-F^{-1}(Q_y(F(x)))\approx e_y/F'(x)$. Therefore the high-resolution conditional and average MSE models are

$$E[e_x^2\mid x]\approx\frac{\Delta_y^2}{12[F'(x)]^2},\qquad
D_x\approx\frac{\Delta_y^2}{12}\int_{-1}^{1}\frac{p_x(x)}{[F'(x)]^2}\,dx.$$

$Q_y$ is the compressed-domain quantizer, $p_x$ the normalized input probability density, and $D_x$ normalized mean-square error; physical MSE is $V_p^2D_x$. The approximation needs fine bins, smooth density/law within bins, and no overload. An inverse-mapped midpoint need not be the input-bin centroid, so companding is not automatically Lloyd–Max optimal.

```mermaid
flowchart TD
    X[Same input span and same number of codes] --> U[Uniform quantization]
    X --> N[Nonuniform quantization]
    U --> U0[Near zero: equal width bins]
    U --> U1[Near peaks: same bin width]
    N --> N0[Near zero: narrow bins and dense levels]
    N --> N1[Near peaks: wide bins and sparse levels]
```

This conceptual diagram compares amplitude allocation, not time sampling. More resolution near zero costs resolution at high amplitudes with the same code count.

### 7.2 μ-Law and A-Law

For normalized $|x|\le1$, the ideal continuous μ-law compressor is

$$c_\mu(x)=\operatorname{sgn}(x)\frac{\ln(1+\mu|x|)}{\ln(1+\mu)},\qquad\mu=255.$$

Its inverse is

$$x=\operatorname{sgn}(y)\frac{(1+\mu)^{|y|}-1}{\mu}.$$

Example: $x=0.01$ maps to $\ln(3.55)/\ln256\approx0.2285$. A 1% full-scale signal occupies about 22.85% of compressed full scale, making it easier to distinguish from zero after finite quantization. Expanding the exact unquantized value returns 0.01; expanding a quantized approximation introduces error.

For A-law, usually $A=87.6$ in the idealized continuous approximation,

$$c_A(x)=\operatorname{sgn}(x)
\begin{cases}
\dfrac{A|x|}{1+\ln A}, & 0\le|x|<1/A,\\
\dfrac{1+\ln(A|x|)}{1+\ln A}, & 1/A\le|x|\le1.
\end{cases}$$

The linear segment near zero has finite slope; the outer segment is logarithmic. Its inverse follows by solving each branch: $|x|=|y|(1+\ln A)/A$ in the small branch and $|x|=\exp(|y|(1+\ln A)-1)/A$ in the outer branch. Preserve sign.

G.711 realizes specified segmented mappings and bit conventions rather than requiring arbitrary floating-point evaluation of these continuous formulas. μ-law is historically associated with North American and Japanese telephony, A-law with many other networks; actual interworking must identify the configured law. Do not treat a μ-law byte as interchangeable with an A-law or linear PCM byte.

**μ-law parameter and local resolution.** Both $\mu$ and the A-law parameter $A$ are dimensionless; $A$ here is not a voltage amplitude. Defining $\operatorname{sgn}(0)=0$, μ-law is odd, continuous, monotone, and maps $0$ to $0$ and $\pm1$ to $\pm1$. At $\mu\to0$ its limit is the identity. The conventional $\mu=255$ gives $1+\mu=256$; it sets curvature, not the number of bits. It is possible mathematically to use this law with other quantizer widths.

$$F'_\mu(x)=\frac{\mu}{\ln(1+\mu)(1+\mu|x|)},\qquad
\Delta_x\approx\Delta_y\frac{\ln(1+\mu)}{\mu}(1+\mu|x|).$$

At zero the slope is $255/\ln256\approx45.986$. With eight-bit midpoint quantization in $y$, $\Delta_y=2/256=0.0078125$. Local normalized widths near $x=0,0.01,1$ are approximately 0.00016989, 0.000603106, and 0.0434916. For $V_p=1$ V these are 0.16989, 0.603106, and 43.4916 mV. Near a peak the step is coarser than uniform PCM's 7.8125 mV: the benefit is a redistribution.

For $\mu|x|\gg1$, $\Delta_x\approx\Delta_y\ln(1+\mu)|x|$. Thus the locally modeled relative rms error is approximately $\Delta_y\ln(1+\mu)/\sqrt{12}$, nearly independent of level. If most signal energy lies in this regime, the corresponding rough SQNR plateau is $10\log_{10}[12/(\Delta_y^2\ln^2(1+\mu))]\approx38.06$ dB for eight bits. This is a high-resolution asymptote, not an exact sine result; near zero μ-law has finite slope and eventually loses SQNR as amplitude falls.

**Worked encoding and expansion example (ideal model only).** Use $x=0.01$ and $M=256$ midpoint bins over $[-1,1]$ in $y$:

$$y=\frac{\ln3.55}{\ln256}\approx0.228477,\qquad
k=\left\lfloor\frac{y+1}{\Delta_y}\right\rfloor=157,$$

$$y_q=-1+(k+1/2)\Delta_y=0.23046875,\qquad
\tilde x=\frac{256^{0.23046875}-1}{255}\approx0.010154581.$$

Here $k$ is a zero-based bin index, $y_q$ its reconstruction, and $\tilde x$ the expanded sample. Error $e_q=x-\tilde x\approx-0.000154581$, or −0.154581 mV for $V_p=1$ V. Uniform midpoint quantization instead gives $k=129$, $\tilde x=0.01171875$, and error −1.71875 mV. These are single-sample errors, not SQNR. At $x=0.1$, μ-law gives $y\approx0.590990$ and exact expansion of that unquantized value returns 0.1; at $x=-0.01$ the exact compressor output is −0.228477. Exact boundary tie rules still apply when quantizing.

```mermaid
flowchart LR
    X[Normalized sample x] --> C[Sign times log of one plus 255 times magnitude]
    C --> S[Divide by log of 256]
    S --> Q[Quantize and transport y]
    Q --> E[256 raised to decoded magnitude]
    E --> I[Subtract one and divide by 255]
    I --> R[Restore sign to obtain expanded sample]
```

**A-law branch checks and comparison.** Put $C_A=1+\ln A$ and $y_b=1/C_A$. Its complete inverse is

$$F_A^{-1}(y)=\operatorname{sgn}(y)
\begin{cases}
C_A|y|/A,&0\le|y|<y_b,\\
\exp(C_A|y|-1)/A,&y_b\le|y|\le1.
\end{cases}$$

The two compressor branches both give $1/C_A$ at $|x|=1/A$, and both derivatives there equal $A/C_A$. Thus neither value nor slope jumps. For $A=87.6$, $1/A\approx0.0114155$, $y_b\approx0.182722$, and zero-region slope $A/C_A\approx16.0065$. For $x=0.01$ the linear branch gives $y\approx0.160065$, whereas $x=0.1$ uses the log branch and gives $y\approx0.579266$.

| Property | Ideal μ-law, $\mu=255$ | Ideal A-law, $A=87.6$ |
|---|---|---|
| Near zero | Smooth finite slope, about 45.986 | Explicit linear region, slope about 16.0065 |
| Outer region | Logarithm of $1+\mu|x|$ | Logarithm of $A|x|$ plus one |
| Eight-bit local step near zero, $V_p=1$ V | About 0.16989 mV | About 0.48808 mV |
| Mathematical inverse | Power/exponential | Linear then exponential |
| Quality comparison | Finer very-small-signal allocation in this model | Different allocation across the range; quality depends on source and criterion |
| Standard use | G.711 μ-law code mapping | G.711 A-law code mapping |

Neither law removes acoustic noise, prevents all clipping, or dominates for every input distribution. Changing laws requires decoding and appropriate transcoding, not merely relabeling bytes.

### 7.3 Companding versus AGC and Dynamic-Range Compression

| Technique | What changes | Time behavior | Receiver inverse required? |
|---|---|---|---|
| Coding companding | Nonlinear mapping of amplitudes around quantization | Often memoryless ideal law | Expansion is part of correct decoding |
| AGC | Gain adjusted to keep level near a target | Detector and control-loop time constants | Usually no exact inverse |
| Audio dynamic-range compression | Gain reduces selected level variations | Threshold, ratio, attack, release | Usually intended as final audio effect |
| Data compression | Representation uses fewer stored/transmitted bits, exploiting redundancy or accepting loss | Blocks, streams, or predictive state | Decoder required; lossless coding restores exact source data |

An AGC can protect ADC headroom, but too much gain during silence raises background noise and can clip sudden transients. A compressor used as an artistic audio processor does not automatically implement μ-law. Coding companding is a particular compressor/expander pair chosen to allocate quantization resolution.

### 7.4 PCM, DPCM, and Predictive Coding

PCM quantizes sample amplitude. Differential PCM forms a prediction from previous reconstructed samples,

$$\hat{x}[n]=\sum_{i=1}^{p}a_i\tilde{x}[n-i],\qquad d[n]=x[n]-\hat{x}[n],$$

quantizes $d[n]$ to $\tilde d[n]$, and reconstructs

$$\tilde{x}[n]=\hat{x}[n]+\tilde d[n].$$

The encoder uses its own local decoder so it predicts from the same reconstructed history as the receiver. Predicting from original samples at the transmitter while predicting from reconstructed ones at the receiver can cause mismatch and drift.

Example: previous reconstructed sample is 0.50 V, current input 0.53 V, and predictor simply repeats the previous value. Residual is 0.03 V. With 0.02 V residual steps and a specified half-up tie rule, it reconstructs 0.04 V, giving new output 0.54 V and reconstruction error $	ilde x-x=+0.01$ V (lesson-sign $e_q=x-	ilde x=-0.01$ V). If residual variance is much smaller than signal variance, fewer bits can provide useful quality. Sudden changes can overload the residual quantizer.

Here $p$ is predictor order, $a_i$ dimensionless predictor coefficients, $\hat x[n]$ predicted voltage, $d[n]$ prediction error in V, and $\tilde d[n]$ quantized residual in V; $\tilde x[n]$ is reconstructed voltage. With matching decoder state,

$$e_q[n]=x[n]-\tilde x[n]=d[n]-\tilde d[n].$$

Thus the final error equals residual quantization error. If residual mean-square $\sigma_d^2$ is below source mean-square $\sigma_x^2$ (zero-mean stationary model), prediction gain is $G_p=\sigma_x^2/\sigma_d^2$, or $10\log_{10}G_p$ dB. A smaller residual range can use a finer step for the same bits or fewer bits for similar distortion, subject to overload and predictor stability. For uncorrelated inputs, repeating the previous sample may worsen residual power. DPCM transmits a **quantized prediction error**, which need not be the raw difference of consecutive original samples.

**Predictive speech coding** exploits correlations in time or models speech production. Linear predictive coding represents spectral structure using a predictor and codes excitation/residual information; it is more than just differencing adjacent samples. Model mismatch, voiced/unvoiced transitions, algorithmic delay, and packet loss affect perceived quality.

#### Lesson 1.8: Correlation and Linear Prediction

Lesson 1.8 develops Sections 7.4–7.6 and [Section 7.10](#710-predictive-coding-laboratory-comparison-and-applications). Prerequisites are [sampling](#chapter-3--sampling-theory), [quantization](#chapter-5--quantization), and [companding](#72-μ-law-and-a-law). A sampled speech waveform often changes relatively little between adjacent samples because its bandwidth and vocal-tract structure constrain time variation. Voiced speech is also approximately periodic over short intervals. Unvoiced frication, transients, background noise, and sampling rate change the correlation; adjacent speech samples are not universally highly correlated.

For real voltage samples modeled as wide-sense stationary over a short analysis interval, let $m=E[x[n]]$ V and $z[n]=x[n]-m$. Autocorrelation and autocovariance at integer lag $k$ are

$$R_x[k]=E[x[n]x[n-k]],\qquad C_x[k]=E[z[n]z[n-k]]=R_x[k]-m^2.$$

Both have units $\mathrm{V^2}$; $E$ denotes expectation. For variance $C_x[0]=\sigma_x^2>0$, normalized correlation is $\rho[k]=C_x[k]/C_x[0]$, dimensionless, with $|\rho[k]|\le1$ and $\rho[0]=1$. For a real stationary process $C_x[-k]=C_x[k]$. A nonzero mean can inflate normalized raw autocorrelation, so center the samples when studying predictability of variations. Speech is nonstationary: a short-window sample estimate is not an exact ensemble statistic. A simple biased estimate for a length-$L$ centered record is

$$\widehat C[k]=\frac1L\sum_{n=k}^{L-1}z[n]z[n-k],\qquad 0\le k<L,$$

where $L$ is sample count; estimating the mean from the same record also changes estimator bias.

**Repeating the previous sample.** Ignoring quantization initially, $\hat z[n]=z[n-1]$ gives residual variance

$$\sigma_e^2=E[(z[n]-z[n-1])^2]=2\sigma_x^2-2C_x[1]
=2\sigma_x^2(1-\rho[1]).$$

For $\rho[1]=0.95$, residual variance is $0.1\sigma_x^2$ and prediction gain is 10 dB. At $\rho[1]=0$ this predictor doubles variance; prediction is not automatically beneficial. A predictor with a negative coefficient can exploit negative correlation.

**First-order optimum and higher orders.** For $\hat z[n]=az[n-1]$, mean-square prediction error is

$$J(a)=\sigma_x^2-2aC_x[1]+a^2\sigma_x^2.$$

Setting $dJ/da=0$ gives $a_\star=\rho[1]$ and $J_{min}=\sigma_x^2(1-\rho[1]^2)$. With $\rho[1]=0.95$, $J_{min}=0.0975\sigma_x^2$ and gain is approximately 10.11 dB. Coefficients are dimensionless. A $p$th-order predictor uses a vector of past samples $\mathbf u[n]=[z[n-1],\ldots,z[n-p]]^T$ and $\hat z[n]=\mathbf a^T\mathbf u[n]$. $T$ denotes transpose and $p$ is a positive integer order. Return to the original mean with $\hat x[n]=m+\hat z[n]$.

Expanding $J=E[(z[n]-\mathbf a^T\mathbf u[n])^2]$ yields

$$J=\sigma_x^2-2\mathbf a^T\mathbf r+\mathbf a^T\mathbf R\mathbf a,\qquad
\mathbf R=E[\mathbf u\mathbf u^T],\quad\mathbf r=E[\mathbf u z[n]].$$

The gradient $-2\mathbf r+2\mathbf R\mathbf a=0$ gives the **Wiener–Hopf equations**

$$\boxed{\mathbf R\mathbf a=\mathbf r},\qquad
\sum_{i=1}^{p}a_i C_x[j-i]=C_x[j],\quad j=1,\ldots,p.$$

For $p=2$ this is

$$\begin{bmatrix}C_x[0]&C_x[1]\\C_x[1]&C_x[0]\end{bmatrix}
\begin{bmatrix}a_1\\a_2\end{bmatrix}=
\begin{bmatrix}C_x[1]\\C_x[2]\end{bmatrix}.$$

The error is orthogonal to each regressor: $E[(z[n]-\hat z[n])z[n-j]]=0$. When $\mathbf R$ is nonsingular the solution is unique and $J_{min}=\sigma_x^2-\mathbf a^T\mathbf r$. Singular or ill-conditioned estimates require a constrained solution or regularization; increasing order can overfit. These are ideal source-statistics results. For actual closed-loop DPCM, regressors are reconstructed samples, so their statistics, quantizer effects, and stability must be considered rather than blindly substituting original-source coefficients.

#### Closed-Loop DPCM Operation and Worked Sequence

To match common predictive-coding notation in this lesson only, write

$$e[n]=x[n]-\hat x[n],\qquad e_q[n]=Q(e[n]),\qquad
\tilde x[n]=\hat x[n]+e_q[n].$$

Here $e[n]$ is the prediction error in V (or explicitly declared digital sample units), $Q$ returns a **quantized residual amplitude**, and $e_q[n]$ is that amplitude, not quantization noise. Earlier sections use $e_q$ for output error; to avoid ambiguity here call the final reconstruction error $\eta[n]=x[n]-\tilde x[n]=e[n]-e_q[n]$. Earlier $d,\tilde d$ equal this lesson's $e,e_q$. The transmitted object is the residual's binary index; the decoder maps that index to $e_q[n]$.

In operation $\hat x[n]=\sum_{i=1}^{p}a_i\tilde x[n-i]$ for centered samples or an appropriate mean/intercept. The encoder's local decoder and remote decoder must share coefficients, initial history, rounding, saturation, and update order. Otherwise $\eta=e-e_q$ no longer describes the remote output. With a repeat predictor, quantizing open-loop differences of original samples makes the decoder accumulate residual errors over time; closed-loop feedback corrects against the encoder's own reconstruction. Channel errors can still corrupt decoder state and propagate; resets or packet-level recovery are separate design choices.

```mermaid
flowchart LR
    A[Analog input] --> F[Anti alias filter and sampling]
    F --> Q[PCM amplitude quantizer]
    Q --> E[Fixed width index encoder]
    E --> B[PCM bits]
```

```mermaid
flowchart LR
    X[Input sample] --> S[Subtract prediction]
    P[Predictor from reconstructed history] --> S
    S --> Q[Residual quantizer]
    Q --> E[Encode residual index]
    E --> C[Channel]
    Q --> A[Add quantized residual to prediction]
    P --> A
    A --> H[Delay and reconstructed history]
    H --> P
    C --> D[Decode residual amplitude]
    D --> R[Add receiver prediction]
    RP[Receiver predictor] --> R
    R --> RH[Receiver delay and history]
    RH --> RP
    R --> O[Reconstructed samples]
```

```mermaid
flowchart LR
    I[Residual index] --> D[Same local and remote decode rule]
    D --> A[Add same prediction]
    A --> H[Store reconstructed sample]
    H --> Z[At least one sample delay]
    Z --> P[Predict next sample]
    P --> A
```

**Sequence example.** Samples $[100,102,105,107,108,110]$ are dimensionless integer sample units, not volts. Send initial sample 100 as an eight-bit unsigned anchor. Initialize both reconstructions to 100, repeat the previous reconstruction as prediction, and quantize subsequent residuals to integers $-8,\ldots,7$ with unit steps and saturation. Encode each residual in four-bit two's complement. All residuals here are exact integers within range, so quantization introduces no error.

| Sample index $n$ | $x[n]$ | Prediction | Residual $e[n]=e_q[n]$ | Transmitted field | Reconstruction |
|---:|---:|---:|---:|---|---:|
| 0 | 100 | — | — | Anchor `01100100` | 100 |
| 1 | 102 | 100 | 2 | `0010` | 102 |
| 2 | 105 | 102 | 3 | `0011` | 105 |
| 3 | 107 | 105 | 2 | `0010` | 107 |
| 4 | 108 | 107 | 1 | `0001` | 108 |
| 5 | 110 | 108 | 2 | `0010` | 110 |

This finite record takes $8+5(4)=28$ bits versus $6(8)=48$ bits for eight-bit PCM, before framing. It is lossless for this particular sequence, not for arbitrary eight-bit input. At 8 ksample/s, eight-bit PCM is $8000\times8=64$ kbit/s and four-bit DPCM is $8000\times4=32$ kbit/s in steady state, excluding anchors and metadata. Fewer bits are justified only if the residual range/error budget allows it. With comparable statistical shapes and overload margins, $G_p=\sigma_x^2/\sigma_e^2$ suggests a bit saving $\Delta b\approx\tfrac12\log_2G_p$; saving four bits would require about 24.08 dB prediction gain under this approximation. The 10 dB example alone does not justify equivalent-quality eight-to-four-bit reduction. Companded G.711 and uniform PCM also have different error-versus-level characteristics.

### 7.5 Delta Modulation and Adaptive Delta Modulation

Delta modulation transmits one up/down decision per sample and updates an estimate (the binary direction $b[n]$, including its equality rule, is defined below):

$$\tilde{x}[n]=\tilde{x}[n-1]+\Delta\,b[n].$$

The fixed step can be too small to follow a steep signal (**slope overload**) or too large near a flat signal (**granular noise**). The maximum staircase slope is approximately $\Delta F_s$. For $x(t)=A\sin(2\pi f_mt)$, a necessary tracking condition is

$$\Delta F_s\gtrsim2\pi f_mA.$$

For $A=1$ V, $f_m=1$ kHz, and $F_s=64$ ksample/s, the condition requires roughly $\Delta\gtrsim0.0982$ V. Such a step is coarse during quiet intervals. This bound is an intuitive slope condition, not a complete distortion guarantee.

Adaptive delta modulation increases step size after repeated same-direction decisions and decreases it when decisions alternate, using a specified synchronized rule. It improves the slope/granularity compromise but adds state and can respond poorly to abrupt changes. Delta modulation and sigma-delta modulation share feedback concepts but encode and shape errors differently; their names are not interchangeable.

#### One-Bit Staircase, Slope Overload, and Granular Noise

Define the binary direction $b[n]=+1$ when $x[n]\ge\tilde x[n-1]$, and $b[n]=-1$ otherwise. The equality rule deliberately emits a bit; the mathematical sign function with $\operatorname{sgn}(0)=0$ would violate strict one-bit operation. With step $\Delta>0$ V and initial state $\tilde x[-1]$ V,

$$\tilde x[n]=\tilde x[n-1]+\Delta b[n]
=\tilde x[-1]+\Delta\sum_{k=0}^{n}b[k].$$

Map $+1$ to bit 1 and $-1$ to bit 0. The receiver accumulates the same signed steps, then applies suitable output filtering/DAC reconstruction. DM is the one-bit, fixed-magnitude residual special case of predictive coding with a previous-reconstruction predictor. Its staircase samples are not yet a smooth analog waveform.

```mermaid
flowchart LR
    X[Input sample] --> C[Compare with local staircase]
    C --> B[One direction bit]
    B --> T[Transport]
    B --> L[Local signed step accumulator]
    L --> Z[One sample delay]
    Z --> C
    T --> R[Receiver signed step accumulator]
    R --> O[Staircase samples then output filter]
```

For $\Delta=1$ sample unit, state initially zero, and inputs $[0.2,1.4,2.2,1.6,0.4,-0.3]$, bits are $[1,1,1,0,0,0]$ and reconstructed staircase is $[1,2,3,2,1,0]$. Errors $x-\tilde x$ are $[-0.8,-0.6,-0.8,-0.4,-0.6,-0.3]$. A constant zero input with the equality-up rule produces $1,0,1,0,\ldots$: an illustration of granular oscillation rather than white independent error.

**Slope derivation.** Each sample interval $T_s=1/F_s$ permits at most one step, so the staircase's maximum average tracking slope is $\Delta/T_s=\Delta F_s$ V/s. A sine $x(t)=A_s\sin(2\pi f_m t)$ with peak $A_s$ V and frequency $f_m$ Hz has

$$\frac{dx}{dt}=2\pi f_m A_s\cos(2\pi f_mt),\qquad
\max_t\left|\frac{dx}{dt}\right|=2\pi f_m A_s.$$

A conventional approximate slope-tracking design condition is

$$\boxed{\Delta F_s\gtrsim2\pi f_m A_s},\qquad
\Delta\gtrsim\frac{2\pi f_m A_s}{F_s}.$$

If the signal climbs faster than available steps, repeated identical bits cannot close the gap: **slope overload**. More precisely, the maximum sine change between samples over arbitrary phase is $2A_s|\sin(\pi f_m/F_s)|$, which approaches $2\pi f_mA_s/F_s$ for $f_m\ll F_s$. Requiring $\Delta$ at least this increment is a discrete-time capacity criterion, not a guarantee of small error, initialization recovery, or high SQNR.

For $A_s=1$ V, $f_m=1000$ Hz and $F_s=64000$ samples/s, peak input slope is $6283.19$ V/s. A 0.05 V step supplies only $3200$ V/s and overloads; a 0.10 V step supplies $6400$ V/s and meets the approximate slope condition. The derivative bound requires 0.098175 V; the exact maximum sample increment is about 0.098135 V. A 0.10 V step is still coarse near silence.

**Granular noise** is the oscillation/error from steps too large for small or slow variations. Reducing the step lowers this error but increases slope overload. Raising $F_s$ improves slope capacity at a fixed step but raises the one-bit payload $R_b=F_s$ bit/s. Thus DM at 64 ksample/s uses 64 kbit/s, equal to eight-bit PCM at 8 ksample/s; “one bit per sample” alone proves no rate saving. DM error is state-dependent and correlated: the uniform $\Delta^2/12$ model is not generally valid.

#### Adaptive Delta Modulation and Step Control

ADM replaces the fixed step by a shared positive sequence $\Delta[n]$:

$$\tilde x[n]=\tilde x[n-1]+b[n]\Delta[n].$$

A simple educational backward-adaptive rule determines the **next** step after reconstructing sample $n$:

$$\Delta[n+1]=\begin{cases}
\min(\gamma_u\Delta[n],\Delta_{max}),& b[n]=b[n-1],\\
\max(\gamma_d\Delta[n],\Delta_{min}),& b[n]\ne b[n-1],
\end{cases}$$

where $\gamma_u>1$ and $0<\gamma_d<1$ are dimensionless multipliers, and $0<\Delta_{min}\le\Delta_{max}$ are steps in V. Start with specified $\Delta[0]$ and previous-bit state. Equal directions suggest lag and enlarge future steps; alternating directions suggest oscillation and reduce steps. Both ends derive the same steps from received direction bits, so no step side information is needed for this particular rule. For $\Delta[0]=0.1$ V, previous direction $+1$, $\gamma_u=2$, $\gamma_d=0.5$, and bits $+,+,-$, used steps are 0.1, 0.2, 0.4 V and the next step is 0.2 V (assuming no limits reached). Update timing matters.

```mermaid
flowchart LR
    X[Sample minus previous reconstruction] --> B[Direction decision]
    B --> C[Direction bits to receiver]
    B --> U[Shared next step update from bit history]
    D[Current step] --> A[Signed step accumulation]
    B --> A
    A --> Z[Delay and prediction feedback]
    Z --> X
    U --> D
    C --> R[Same step rule and accumulator at receiver]
```

ADM responds to local activity but can lag sudden transients, overshoot after large steps, amplify channel-error state mismatch, or chatter near noise. Run-length rules, filtering, and adaptation constants change the tradeoff. This example is not a standardized ADM codec; DM/ADM should also be distinguished from oversampled noise-shaping sigma-delta conversion in [Section 4.7](#47-sigma-delta-adc).

### 7.6 ADPCM, G.726, and Rate–Error Tradeoffs

Adaptive DPCM adjusts predictor and/or residual quantizer using signal history. [ITU-T G.726](https://www.itu.int/rec/T-REC-G.726/en) defines ADPCM modes at 16, 24, 32, and 40 kbit/s. At an 8 ksample/s sample timeline, these rates correspond to 2, 3, 4, and 5 coded bits/sample. A 32 kbit/s stream therefore uses half the source bits of 64 kbit/s G.711 before transport overhead, but the bits describe an adaptive residual rather than a direct linear amplitude.

More bits or a finer step generally reduce granular error for a fixed range, while a wider range reduces overload. Prediction, companding, and adaptive steps change this balance. There is no universal “half the bit rate means half the quality” rule. Objective MSE, intelligibility, subjective quality, delay, and robustness are different criteria.

**Revision:** companding redistributes amplitude resolution; prediction removes redundancy before quantization; delta modulation uses one step direction per sample; adaptation changes step or predictor state. Exact standard-compliant implementations require normative tables and state-update rules.

#### Adaptive Residual Coding and G.726

Let $\mathbf a[n]$ be adaptive dimensionless predictor coefficients and $s[n]>0$ residual scale in V. A simplified normalized-codebook ADPCM description is

$$\hat x[n]=\sum_{i=1}^{p}a_i[n]\tilde x[n-i],\quad
u[n]=\frac{x[n]-\hat x[n]}{s[n]},\quad
I[n]=Q_I(u[n]),$$

$$e_q[n]=s[n]r_{I[n]},\qquad \tilde x[n]=\hat x[n]+e_q[n].$$

Here $u[n]$ is the dimensionless normalized residual, $Q_I$ selects a finite index $I[n]$, and $r_I$ is a dimensionless codebook representative. State updates can be written $s[n+1]=\mathcal S(s[n],I[n],\ldots)$ and $\mathbf a[n+1]=\mathcal A(\mathbf a[n],\tilde x[n],e_q[n],\ldots)$, where $\mathcal S,\mathcal A$ denote specified adaptation rules. Backward adaptation uses decoder-available history; forward adaptation estimates parameters from original input blocks and generally needs transmitted side information.

An adaptive quantizer widens steps/range for large residuals and narrows them for quiet intervals. Predictor adaptation follows changing temporal structure. For illustration, a normalized LMS-style predictor update is

$$\mathbf a[n+1]=\Pi\left[\mathbf a[n]+\lambda\frac{e_q[n]\tilde{\mathbf u}[n]}{\epsilon+\|\tilde{\mathbf u}[n]\|^2}\right],$$

where $\tilde{\mathbf u}[n]$ is reconstructed history in V, $\lambda>0$ is a dimensionless learning factor, $\epsilon>0$ has units $\mathrm{V^2}$, and $\Pi$ projects onto chosen coefficient constraints. This decoder-synchronous educational rule uses quantized residual rather than unavailable true error; it is not the Wiener solution or G.726's update. Stability constraints, precision, time constants, and initialization need design and verification.

```mermaid
flowchart LR
    X[Current input] --> E[Subtract adaptive prediction]
    P[Adaptive predictor] --> E
    E --> Q[Adaptive residual quantizer and index]
    Q --> T[Transmit index]
    Q --> D[Local inverse quantizer]
    S[Shared quantizer scale] --> Q
    S --> D
    D --> A[Add prediction]
    P --> A
    A --> H[Reconstructed history and delays]
    H --> P
    Q --> U[Decoder available state updates]
    D --> U
    H --> U
    U --> S
    U --> P
    T --> R[Remote inverse quantizer predictor and identical updates]
    R --> O[Reconstructed output]
```

G.726 specifies its own adaptive quantization, prediction, arithmetic, and interface behavior. The equations above describe a family of educational models, not a compliant implementation. Its normative algorithms and [verification sequences](https://www.itu.int/rec/T-REC-G.726/en) are needed for bit-exact work; that page also points to the G.191 reference-code module. A four-bit DPCM demo is not automatically G.726 at 32 kbit/s.

At the G.726 sample rate $F_s=8000$ samples/s, coded payload $R_b=F_s b$, with $b$ coded bits/sample:

| G.726 bits/sample $b$ | Rate calculation | Payload rate | Payload in 20 ms (160 samples) |
|---:|---|---:|---:|
| 2 | $8000\times2$ | 16 kbit/s | 40 bytes |
| 3 | $8000\times3$ | 24 kbit/s | 60 bytes |
| 4 | $8000\times4$ | 32 kbit/s | 80 bytes |
| 5 | $8000\times5$ | 40 kbit/s | 100 bytes |

Byte totals assume dense packing, eight bits/byte, and exclude headers. G.711's eight-bit baseline carries 160 bytes in the same interval. Bit packing, payload negotiation, companded/linear interfaces, rounding, and reset behavior must match the specified codec and transport. Quality is not proportional to bit rate, and lower-rate modes need a separate quality/robustness assessment.

### 7.7 G.711 Segments, Codewords, and Practical Encoding

The [8 ksample/s sampling rationale](#35-worked-aliasing-and-telephone-examples) and [ADC chain](#41-from-voltage-to-a-binary-word) still apply. G.711 encodes each sample in eight bits: conceptually one sign bit, three segment bits, and four within-segment bits. A segment identifies an amplitude region; its four-bit field selects one of 16 intervals. At larger magnitudes, segment widths and quantization steps grow by powers of two, approximating a logarithmic allocation with straightforward integer logic. A-law is commonly described as a 13-segment characteristic and μ-law as 15-segment: adjacent equal-slope central pieces are merged in these counts. These geometric counts are distinct from the eight segment indices per sign available in the three-bit field.

A practical encoder takes a specified signed linear PCM representation, applies the law-specific sign/magnitude handling, scaling, bias or offset, and saturation, finds a segment and within-segment index, then assembles the byte with the prescribed bit transformations. Standard μ-law uses complemented code bits; A-law uses prescribed alternating-bit inversion. A decoder reverses those transformations and uses the law's reconstruction rule. The byte is not an ordinary two's-complement amplitude or the ideal example's straight binary bin index 157. Input word alignment and treatment of negative values and zero must match the implementation's interface.

```mermaid
flowchart LR
    V[Bandlimited voice] --> A[ADC and sample stream at 8 ksample per second]
    A --> E[G711 sign segment and interval encoding]
    E --> B[Eight bit codewords]
    B --> T[64 kbit per second channel payload]
    T --> D[G711 byte decoding and inverse mapping]
    D --> P[Linear reconstructed samples]
    P --> R[DAC and reconstruction filter]
    R --> O[Voice output]
```

The digital ADC shown supplies sufficient linear resolution before mapping; a codec can integrate sampling and nonuniform conversion instead. There is no need to implement a separate floating-point logarithm and exponential in the hardware path.

| Model or implementation | Mapping and output | Appropriate validation |
|---|---|---|
| Ideal logarithmic companding | Continuous $F$, uniform bins in $y$, inverse $F^{-1}$; freely declared ties/endpoints | Algebra, monotonicity, inverse checks, empirical distortion |
| Segmented pedagogical model | Piecewise approximation with chosen thresholds | Check declared segments; still not automatically G.711 |
| Bit-exact G.711 | Normative law-specific decision/reconstruction tables and code bits | Reference code and test vectors, including zero, signs, boundaries, saturation |

The [ITU-T G.711 recommendation](https://www.itu.int/rec/T-REC-G.711/en) is normative and points to corresponding ANSI C code in the [G.191 Software Tools Library](https://www.itu.int/rec/T-REC-G.191/en). For an implementation, pin the reference version and interface format, compare all supported linear input codes and all 256 decoder bytes, and test round trips at segment transitions. Encoding then decoding is lossy; decoding then re-encoding can also involve special zero conventions. The MATLAB example below does not perform these conformance checks.

**Why the payload rate stays fixed.** For either uniform or companded eight-bit PCM at $F_s=8000$ samples/s,

$$R_b=F_sN=8000\times8=64000\ \mathrm{bit/s}.$$

Here $R_b$ is channel payload bit rate, $F_s$ sample rate, and $N$ codeword width. Redistributing 256 codewords improves low-level quantization efficiency without changing their count or emission rate. Companded eight-bit coding can save bits relative to a higher-resolution linear representation chosen for comparable low-level fidelity; that comparison changes $N$. Silence suppression, entropy coding, predictive speech coding, and packet overhead are separate mechanisms. Ordinary continuous G.711 remains 64 kbit/s payload during silence; companding itself does not shorten its words.

### 7.8 Idealized MATLAB Comparison and Modern Applications

Run [experiments/companding_demo.m](experiments/companding_demo.m):

```matlab
run('experiments/companding_demo.m')
```

This base-MATLAB script compares the **same eight-bit midpoint quantizer** applied directly and after ideal μ-law compression. Inputs are coherent 8 ksample/s sinusoids with peaks 0.01 and 0.05 of a 1 V reference. It plots input/reconstructed waveforms, voltage errors $e_q=x-\tilde x$, and finite-record measured SQNR $10\log_{10}(\operatorname{mean}(x^2)/\operatorname{mean}(e_q^2))$. “Measured” means computed from simulated arrays, not hardware. It reports no acoustic speech-quality metric. No analog noise, dither, predictor, packet errors, or bit-exact G.711 encoding is included. Its zero-threshold midrise rule has no exact zero reconstruction, unlike some practical zero conventions.

The script prints its own results and checks ranges, inverse accuracy, and the direct uniform half-step bound. Runtime and plot verification status is recorded in the update log; analytical examples above do not depend on successful MATLAB execution.

| Application | Useful connection | Engineering qualification |
|---|---|---|
| Telephony and audio interfaces | G.711 transport, legacy voice gateways, law conversion | Match byte law and sample clock; resampling and packetization are separate |
| Embedded sensing and telemetry | Nonlinear lookup tables allocate codes across a wide amplitude range | Select a distribution/error objective; preserve useful ADC detail before requantization |
| Audio processing | Compressor/expander pairs redistribute coding precision | Musical dynamics processors usually use time-varying gain and a different goal |
| Nonuniform numerical representation | Floating point uses exponent-dependent absolute spacing; logarithmic number systems emphasize relative magnitude | An analogy, not equivalence to μ-law; zero, underflow, sign, arithmetic and rounding differ |
| ML and DSP quantization | Nonuniform codebooks can allocate precision to probable or sensitive values | Consider metadata, decoding cost, hardware support, and task error; see Section 5.13 |

### 7.9 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| Compression makes every sample smaller | Normalized μ-law increases small magnitudes while reducing amplitude ratios |
| Expansion removes quantization noise | It reverses the compressor law, not the many-to-one quantization |
| Eight companded bits always beat eight uniform bits | Low-level resolution improves at a cost to large-amplitude resolution |
| μ-law means any logarithm followed by an eight-bit cast | Quantizer conventions matter; G.711 additionally specifies exact segments and byte mappings |
| Companding lowers any eight-bit stream's rate | Rate stays $F_sN$ unless sampling, word width, or representation changes |
| AGC and companding are interchangeable | AGC changes gain using signal history; ideal coding companding is a fixed invertible amplitude law |
| DPCM is a differential-input ADC | DPCM codes temporal prediction errors; differential ADCs measure two input terminals |
| ADPCM is merely μ-law with fewer bits | ADPCM adapts a residual quantizer and/or predictor and maintains decoder state |

**Concise revision:** uniform absolute step size causes quiet-signal SQNR to fall roughly 20 dB per decade of amplitude while the granular model applies. A monotone compressor gives $\Delta_x\approx\Delta_y/F'(x)$, favoring fine steps where its slope is large. Ideal μ-law and A-law are invertible amplitude laws; quantization is irreversible. G.711 uses specified segmented eight-bit mappings at 8 ksample/s for 64 kbit/s payload. Companding allocates resolution; prediction exploits time correlation; data compression reduces representation length. DPCM, delta modulation, and ADPCM retain their pending detailed-study status.

### 7.10 Predictive Coding Laboratory, Comparison, and Applications

| Scheme | What each code represents | Typical state | Payload arithmetic | Key tradeoff |
|---|---|---|---|---|
| PCM | Absolute sample amplitude | No predictor history | $F_s b$ | Direct access; more bits for fine amplitude resolution |
| DPCM | Quantized prediction residual | Reconstructed history, fixed predictor | $F_s b$ plus any anchors | Smaller residual range when predictable; overload/state errors |
| DM | Up/down fixed step | Previous staircase level | $F_{DM}$ for one bit/sample | Granular error versus slope overload; usually oversampled |
| ADM | Up/down adaptive step | Level, step, bit history | $F_{ADM}$ plus any explicit side information | Activity tracking; adaptation lag and synchronization |
| ADPCM | Multibit adaptive residual index | Predictor, scale and adaptation state | $F_s b$ plus any side information | Better allocation for changing speech; greater complexity |

Here $b$ is bits per coded sample, $F_s,F_{DM},F_{ADM}$ are the corresponding sample rates in samples/s, and rates are in bit/s. These rates need not be equal. DM/ADM's sign bit is not an absolute positive/negative signal sign: it is an increment direction.

```mermaid
flowchart TD
    X[Sample sequence] --> P[PCM: quantize amplitude]
    X --> D[DPCM: predict then quantize residual]
    X --> M[DM: compare then fixed signed step]
    X --> A[ADM: compare then adaptive signed step]
    X --> C[ADPCM: adaptive prediction and multibit residual]
    P --> B[Finite code stream]
    D --> B
    M --> B
    A --> B
    C --> B
```

**Educational MATLAB laboratory.** Run [experiments/predictive_coding_demo.m](experiments/predictive_coding_demo.m) from the project root:

```matlab
run('experiments/predictive_coding_demo.m')
```

**Verification status (2026-11-08):** independent Python calculations checked the worked examples, numerical simulation arithmetic, and matching decoder states. MATLAB batch execution exited with code 1 and no MATLAB output; successful MATLAB execution and plot generation remain unverified. Mermaid source structure was checked without rendering.

The base-MATLAB script implements uniform eight-bit PCM and four-bit closed-loop DPCM at 8 ksample/s, and fixed-step one-bit DM at 64 ksample/s. All use samples of the same analytic 200 Hz, 0.6 V-peak sine. DPCM uses a repeat predictor, a declared residual range, midpoint representatives and saturation; DM uses a 0.02 V step, zero initial state, and equality-up decisions. Its maximum sine slope is about 753.98 V/s versus DM step capacity 1280 V/s. These favorable smooth-tone conditions do not represent general speech or prove equivalent perceptual quality.

Plots compare input and reconstructed samples and time-domain errors. Printed MSE includes the startup transient and any bias, with units $\mathrm{V^2}$; SQNR uses the full discrete record's mean squares. DM is assessed at its own higher sample rate without an output low-pass filter, so raw staircase error is not a bandwidth-matched audio-quality comparison. Code rates exclude reset metadata and transport headers. Separate decoder loops check state synchronization; the script also reproduces the integer-sequence and staircase examples. It does not implement companded G.711, adaptive DM, or standardized ADPCM/G.726, and makes no hardware measurement claims.

| Application | Why prediction helps | Practical requirements |
|---|---|---|
| Speech coding and voice gateways | Short-term waveform correlation reduces residual spread; ADPCM follows changing activity | Codec negotiation, sample timing, loss recovery, perceptual evaluation |
| Sensor compression | Slowly varying temperature/pressure or correlated measurements can have small residuals | Preserve calibration, bound error, handle transients; timestamps and anchors count toward rate |
| FPGA DSP | Predict/subtract/quantize/update operations support streaming hardware | Fixed-point widths, saturation, state reset, feedback latency, identical rounding in encoder/decoder |
| Communication systems | Differential representations can lower source payload and storage | Distinguish source coding from differential carrier modulation; channel errors can propagate through state |

A feedback predictor consumes the previous reconstructed sample. In an FPGA, inserting an arbitrary pipeline delay changes the prediction recursion; timing and algorithm must be designed together. A high-rate blocker, impulsive sensor event, or unvoiced noise can defeat a predictor selected for smooth signals. For lossless sensor coding, use a reversible integer predictor and encode exact residuals (often with variable-length codes) rather than discarding residual precision.

**Common misconceptions:** adjacent-sample correlation is source- and rate-dependent; one-bit coding does not imply the lowest bit rate; the DM slope bound is not a distortion guarantee; Wiener–Hopf coefficients derived for ideal samples are not a complete quantized-feedback design; ADPCM is not a compander with a smaller word. Shared decoder state and finite-precision behavior matter as much as the prediction equation.

**Lesson 1.8 revision:** predict from decoder-available history, quantize the residual, transmit its index, and add the decoded residual to the same prediction. Correlation reduces prediction-error power when the predictor is suitable. DM fixes the residual to two signed steps, ADM adapts those steps, and ADPCM uses adaptive multibit residual coding. Check prediction gain, residual overload, DM slope capacity, granular error, startup and reset behavior, and the actual sample-rate-times-bits payload. Standard conformance requires normative arithmetic and verified vectors beyond these educational models.

## Chapter 8 — Modern Engineering Connections

### 8.1 Microcontrollers and IoT Sensing

A practical MCU path is sensor → protection/bias → buffer or low-pass filter → multiplexer → SAR ADC → DMA → software averaging/decimation. A 12-bit code with 3.3 V nominal reference and floor convention represents a bin approximately $k(3.3/4096)$ to $(k+1)(3.3/4096)$ V. Converting this voltage into temperature or pressure needs sensor calibration as well as ADC calibration.

When switching channels, the sampling capacitor retains charge from the previous channel. A high-impedance source may not settle in the configured acquisition interval; discard or delay strategies must follow device timing guidance. Ratiometric sensors can reduce reference sensitivity when their excitation and ADC reference track, but not every error cancels.

Example: if a sensor scales 10 mV/°C and a 3.3 V, 12-bit ADC has an 805.664 μV step, code granularity is about 0.0806 °C/LSB. This is **resolution**, not guaranteed temperature accuracy. Sensor error, reference drift, noise, and self-heating may dominate.

IoT duty cycling trades energy for wake-up settling time. Adaptive/event-driven sampling can reduce conversions and radio transmissions, but timestamp bits and analog standby power may offset savings. An anti-alias plan is still needed at the lowest active rate.

### 8.2 FPGA Signal Processing

A receiver often uses ADC → interface capture → digital downconverter → low-pass FIR/CIC → decimation → detection or packet processing. A numerically controlled oscillator supplies quadrature mixing signals; multiplication translates an IF band to complex baseband. Filtering must precede rate reduction to prevent digital aliasing.

For an example 80 Msample/s real ADC input, a 10 MHz band can be mixed to baseband and filtered to a complex band occupying $-5$ to $+5$ MHz. A 20 Msample/s complex output leaves transition space before its ±10 MHz boundaries. Output I and Q word lengths, mixer scaling, FIR gain, and accumulator widths must be designed explicitly. Complex samples contain two real numbers, so multiply word rate by both I and Q widths when budgeting data bandwidth.

Clocks and data-valid signals must remain aligned. Use proper asynchronous FIFOs or synchronizers for clock-domain crossings; synchronizing each bit independently does not safely transfer a changing multibit sample word. Pipeline latency may be acceptable for streaming while unacceptable in a tight feedback loop.

### 8.3 Audio Codecs, Smartphones, and MEMS Microphones

A codec IC commonly integrates ADCs, DACs, microphone bias or preamplifiers, digital filters, gain control, and serial audio interfaces. “Codec” can mean a converter IC or a compression algorithm depending on context; a converter chip need not perform speech compression.

```mermaid
flowchart LR
    S[Sound] --> M[MEMS or analog microphone]
    M --> A[Analog front end and ADC]
    A --> D[Decimation to PCM]
    D --> P[Echo control beamforming and audio DSP]
    P --> C[Speech encoder and packets]
    C --> N[Network]
    N --> R[Packet recovery and speech decoder]
    R --> I[Interpolation and DAC]
    I --> L[Amplifier and loudspeaker]
```

This is a representative architecture, not a claim about every smartphone. Some microphones deliver PDM to an application processor, others PCM over a serial interface, and others analog voltage to a separate ADC. Beamforming requires known relative timing and microphone response; unsynchronized clocks create drift. Acoustic echo cancellation uses a reference of loudspeaker playback and an adaptive model of the acoustic path.

For a 3.072 MHz PDM clock and a 48 ksample/s PCM output, decimation factor is 64. If useful bandwidth is 20 kHz, modulator-rate OSR is $3.072\,\mathrm{MHz}/40\,\mathrm{kHz}=76.8$, illustrating again that OSR and decimation ratio are distinct.

### 8.4 SDR and Communication Receivers

A representative SDR receiver is antenna → RF preselector → low-noise amplifier → mixer/IF filter or direct RF sampler → ADC → digital downconversion → synchronization → demodulation → channel decoding. The chosen architecture sets ADC analog input bandwidth, sample rate, and blocker requirements.

A large adjacent-channel signal may consume most ADC range even if later digital filtering removes it. Gain control must balance desired-signal quantization against blocker clipping. A 60 dB weaker desired voltage has amplitude 1/1000 of a blocker, leaving little headroom for low-resolution conversion. High SFDR matters because distortion products can land in the desired band and cannot be removed if they overlap it.

Direct RF sampling reduces some analog conversion stages but demands fast sampling or carefully selected bandpass zones, high input bandwidth, low jitter, and significant digital processing. It is an architectural tradeoff, not an unconditional upgrade.

### 8.5 Radar Receivers

In a simple linear FMCW radar, a mixer compares the delayed echo with the transmitted chirp, producing beat frequency approximately

$$f_b\approx S\tau,\qquad \tau=2R/c,\qquad R\approx\frac{cf_b}{2S},$$

where $S$ is chirp slope in Hz/s, $R$ range, and $c$ propagation speed. This simplified stationary-target model omits Doppler coupling and chirp nonlinearity. With $S=20\,\mathrm{MHz/\mu s}=2\times10^{13}$ Hz/s and $R=15$ m, delay is about 100 ns and beat frequency about 2 MHz using $c\approx3\times10^8$ m/s. A real low-pass beat channel needs sampling above twice its highest required beat frequency plus filter allowance.

Separate dimensions matter: RF/chirp bandwidth determines range resolution approximately $\Delta R\approx c/(2B_{chirp})$; ADC sample rate and IF bandwidth determine which beat frequencies can be captured; observation duration affects beat-frequency resolution. Radar ADC timing coherence affects phase-based velocity and angle estimation. A high nominal ADC bit count alone does not guarantee detection of weak echoes next to strong targets.

### 8.6 Digital Oscilloscopes

A scope contains an attenuator/protection network, bandwidth-limited front end, sampler/ADC, acquisition memory, trigger system, and display processing. Real-time sample rate concerns a single acquisition; equivalent-time sampling reconstructs repetitive waveforms over multiple triggers and cannot capture an arbitrary single transient the same way.

Analog bandwidth, sample rate, record length, and effective resolution are separate. At 1 Gsample/s and one million samples, the captured interval is 1 ms. Display interpolation can draw a smooth waveform even when sampling is inadequate, so inspect sample density and analog filtering. Interleaving errors can produce false periodic structure, and front-end overload can invalidate a waveform before it reaches the ADC.

### 8.7 Modern Mixed-Signal IC Design

Mixed-signal design combines transistor-level analog precision, discrete-time circuits, and digital calibration. Capacitor mismatch, comparator offset, finite amplifier gain, reference distribution, thermal noise, and timing all interact. A common design loop allocates an input-referred error budget, selects architecture and sampling rate, sizes capacitors and drivers, verifies settling and linearity, and validates across process, voltage, temperature, and layout parasitics.

Digital calibration estimates selected nonidealities, such as interleaving mismatch or pipeline gain error. It requires observability, convergence, and assumptions about input or calibration stimuli. It cannot recreate arbitrary information lost through clipping or irreversible aliasing.

An illustrative noise budget: if target total rms input noise is 100 μV and quantization contributes 60 μV independently, all other independent noise combined must be at most $\sqrt{100^2-60^2}=80$ μV rms. Simply assigning 100 μV to every block would exceed the target. Deterministic offset and distortion require separate budgets.

**Revision:** every application combines physical bandwidth, timing, finite precision, and data transport. Choose rate, range, architecture, and word lengths together; then verify the complete signal chain rather than one headline specification.

## Chapter 9 — Pulse Modulation (Lesson 1.9)

### 9.1 Motivation, Classification, and Signal Domains

Pulse modulation represents information through a sequence of pulses, varying their amplitude, width, position, codeword, or density. Sampling and electronic switching made it possible to place multiple voice channels into separate time slots on one trunk. Analog pulse methods retained continuously variable sample information; PCM added quantization and codewords so repeaters could decide and regenerate symbols. The historical progression and primary Bell Labs account are in [Section 1.5](#15-multiplexing-pcm-and-milestones). Modern uses extend from serial data links to efficient power conversion and digital microphones.

The crucial distinction is **which quantity carries information**, not whether an oscilloscope shows rectangular edges. Analog PAM, PWM, and PPM have a continuously variable information-bearing parameter. Digital PAM has a finite amplitude alphabet; digital M-ary PPM has a finite position alphabet. PCM represents quantizer indices with codewords. Clocked one-bit PDM represents amplitude over many bit intervals. A two-level electrical waveform alone does not establish either binary source coding or quantization of the original message.

```mermaid
flowchart TD
    P[Pulse modulation] --> A[Analog pulse parameters]
    P --> D[Digital representations]
    A --> PAM[PAM: continuous pulse amplitude]
    A --> PWM[PWM: continuous pulse width]
    A --> PPM[PPM: continuous pulse displacement]
    D --> MPAM[Digital PAM: finite levels such as PAM-4]
    D --> MPPM[M-ary PPM: finite time slots]
    D --> PCM[PCM: quantized sample codewords]
    D --> PDM[PDM: one-bit pulse density]
```

Prerequisites and shared definitions: [sampling theory](#chapter-3--sampling-theory), [ADCs](#chapter-4--analog-to-digital-conversion), [quantization](#chapter-5--quantization), and [PCM telephony](#chapter-6--pcm-and-digital-telephony). Throughout this chapter, ideal pulse edges are a mathematical convenience; real rise times, channel bandwidth, noise, and clock jitter limit operation. Here $M$ denotes a digital alphabet size, $L$ denotes CIC order, and $d$ denotes CIC differential delay; these local symbols avoid confusing CIC order with PCM bits/sample $N$.

### 9.2 PAM: Natural Sampling, Flat Tops, and Circuits

Let $x(t)$ be an analog voltage bandlimited to $B$, $T_s=1/F_s$, and $0<\tau\le T_s$. Define the dimensionless causal rectangular gate

$$h_\tau(t)=\begin{cases}1,&0\le t<\tau,\\0,&\text{otherwise},\end{cases}\qquad g(t)=\sum_{n=-\infty}^{\infty}h_\tau(t-nT_s).$$

**Natural PAM** multiplies the input by the gate:

$$s_{nat}(t)=x(t)g(t)=\sum_n x(t)h_\tau(t-nT_s).$$

Each open interval follows the instantaneous input; its top need not be flat. **Flat-top PAM** samples once and inserts that value into a fixed pulse:

$$s_{flat}(t)=\sum_n x(nT_s)h_\tau(t-nT_s)=x_s(t)*h_\tau(t),\qquad x_s(t)=\sum_n x(nT_s)\delta(t-nT_s).$$

The impulse train is a mathematical intermediate with different units from a finite-height voltage waveform. Flat-top PAM discretizes time but leaves sample amplitude continuous until a quantizer is added. For impulse-sampling spectrum $X_s(f)=F_s\sum_k X(f-kF_s)$,

$$S_{flat}(f)=\tau\operatorname{sinc}(f\tau)e^{-j\pi f\tau}F_s\sum_kX(f-kF_s).$$

Thus the baseband DC scale is $F_s\tau$ and normalized hold droop is $\operatorname{sinc}(f\tau)$. With nonoverlapping replicas, an ideal reconstruction filter compensates the scale and, where needed, hold response. Natural PAM has a baseband scale $\tau/T_s$ but no within-replica hold droop under the bandlimited, nonoverlapping ideal model. The centered-gate Fourier series and aperture qualifications are already derived in [Section 3.6](#36-natural-sampling-flat-top-sampling-and-hold-response).

```mermaid
flowchart LR
    X[Bandlimited analog input] --> SW[Clocked analog switch]
    CLK[Periodic gate clock] --> SW
    SW --> NAT[Natural PAM with off-state clamped to zero]
    X --> SH[Track and hold: switch capacitor buffer]
    CLK --> SH
    SH --> G[Output gate of width tau]
    CLK --> G
    G --> FLAT[Flat-top PAM]
```

A CMOS transmission gate connects the input to a load during the gate interval; an off-state clamp or load defines zero between pulses. Simply opening a switch on a capacitive load can hold charge rather than generate zero-valued gaps. In a sample-and-hold, the switch deliberately charges a capacitor, then isolates it while a high-input-impedance buffer reads the held value. Holding for the whole period gives a ZOH staircase; returning to zero after $\tau<T_s$ needs the additional output gate. Define the sampling instant at the end of acquisition, allowing for any fixed circuit delay.

Switch on-resistance and source impedance constrain acquisition; capacitor leakage causes droop; charge injection, clock feedthrough, thermal sampling noise, and finite buffer settling introduce errors. See [Section 3.7](#37-sample-and-hold-circuit-and-acquisition) and [ADC acquisition](#43-acquisition-thermal-sampling-noise-and-timing) for the circuit and settling equations. PAM demodulation uses low-pass reconstruction with the correct gain and hold compensation, rather than assuming the pulse heights alone remove aliasing.

### 9.3 PAM-4 and High-Speed Digital Signaling

For **digital** PAM, symbols $a_k$ come from a finite alphabet and drive a transmit pulse shape $p(t)$:

$$s(t)=\sum_k a_k p(t-kT_{sym}),\qquad R_{sym}=1/T_{sym},\qquad R_b=R_{sym}\log_2 M.$$

The rate equation assumes $M=2^b$ and a fixed mapping of $b$ bits per symbol; it excludes framing, error-correction, and other overhead. The pulse shape may be bandlimited and overlap adjacent symbols; it need not resemble isolated rectangular sampling gates.

**PAM-4 example:** four illustrative differential voltage levels $\{-3A,-A,+A,+3A\}$ can use Gray labels $00,01,11,10$ in increasing order. Since $2^b=4$, $b=\log_2 4=2$ bits/symbol. At 25 GBd, the gross mapped rate is 50 Gbit/s. The voltage normalization and mapping are examples, not a particular interface specification.

PAM-4 is used in high-speed electrical and optical serial links, as discussed in [Keysight's PAM signaling overview](https://www.keysight.com/gb/en/learn/hubs/high-speed-digital-system-design/pulse-amplitude-modulation-pam4.html). At equal baud rate it carries twice the bits of two-level signaling. At equal peak-to-peak swing its adjacent-level separation is one third that of two-level signaling, so noise, linearity, threshold accuracy, equalization, and timing margins matter. Three decision thresholds create three eye openings. Gray mapping can limit bit errors from adjacent-level mistakes; it does not prevent symbol errors. This is a finite digital alphabet, distinct from unquantized analog sampled PAM.

### 9.4 PWM: Duty Cycle, Average Voltage, and Analog Generation

For a fixed switching period $T_{sw}$, high duration $T_{on}$, high level $V_H$, and low level $V_L$,

$$D=\frac{T_{on}}{T_{sw}},\quad 0\le D\le1,\qquad f_{sw}=\frac1{T_{sw}}.$$

Holding $D$ constant for a cycle and neglecting edge duration gives

$$\begin{aligned}
\overline V&=\frac1{T_{sw}}\int_0^{T_{sw}}v(t)\,dt\\
&=\frac{V_HT_{on}+V_L(T_{sw}-T_{on})}{T_{sw}}\\
&=DV_H+(1-D)V_L=V_L+D(V_H-V_L).
\end{aligned}$$

For $V_L=0$, $\overline V=DV_H$. **30% duty at 5 V:** $D=0.30$ gives $\overline V=1.5$ V. If $f_{sw}=20$ kHz, $T_{sw}=50\,\mu\mathrm{s}$ and $T_{on}=15\,\mu\mathrm{s}$. This is a cycle average, not an instantaneous 1.5 V supply. A resistive load sees $V_{rms}=5\sqrt{0.30}\approx2.739$ V and power $D V_H^2/R$, rather than $\overline V^2/R$. A suitable low-pass or inductive plant is needed for smooth output.

A comparator produces high output when command $v_c(t)$ exceeds a sawtooth ramp that rises linearly from $V_{r,L}$ to $V_{r,H}$ each switching period. If the command is constant within the cycle, the crossing time obeys

$$v_c=V_{r,L}+(V_{r,H}-V_{r,L})\frac{T_{on}}{T_{sw}},\qquad D=\operatorname{clip}\left(\frac{v_c-V_{r,L}}{V_{r,H}-V_{r,L}},0,1\right).$$

```mermaid
flowchart LR
    CMD[Analog command vc] --> C[Comparator: high when vc exceeds ramp]
    OSC[Switching oscillator] --> R[Sawtooth ramp]
    R --> C
    C --> PWM[PWM pulses]
    PWM --> DRV[Gate driver and power switch]
    DRV --> LOAD[Filter or physical load]
```

A varying command gives an approximate per-cycle duty law when it changes slowly relative to $f_{sw}$. A triangular carrier gives a center-aligned variant; compare polarity changes the duty law. Comparator offset, propagation delay, ramp nonlinearity, minimum pulse width, and noise affect real generation. Recovering analog information from PWM requires low-pass filtering with bandwidth below the switching region and allowance for ripple and delay.

### 9.5 Microcontroller PWM and Switching Applications

An ideal edge-aligned timer counts $c=0,1,\ldots,P-1$ and repeats. Set the pin high when $c<C$ and low otherwise, for integer compare value $0\le C\le P$. With timer input clock $f_{clk}$ and prescale divisor $K$,

$$f_{sw}=\frac{f_{clk}}{KP},\qquad D=\frac CP,\qquad \Delta D=\frac1P.$$

If a register named TOP stores the largest count, this convention has $P=\mathrm{TOP}+1$. Real peripherals differ at 0%, 100%, compare equality, and up/down counting; consult their timing definitions. A $48$ MHz clock, $K=1$, $P=2400$, and $C=720$ yield 20 kHz and exactly 30% duty. Higher switching frequency at fixed timer clock reduces available duty resolution. Shadow registers can latch duty changes at cycle boundaries to avoid malformed pulses; the peripheral generates edges without a software interrupt on every edge. [Microchip's digital PWM explanation](https://developerhelp.microchip.com/xwiki/bin/view/applications/power/digital-power-converter-basics/digital-peripherals-mimicking-analog-behavior/transition-to-digital-pwm/) describes the counter/compare approach.

```mermaid
flowchart LR
    CLK[Peripheral clock] --> PRE[Prescaler K]
    PRE --> CNT[Counter: zero through P minus one]
    PER[Period register P] --> CNT
    CNT --> CMP[Compare: counter less than C]
    DUTY[Buffered duty register C] --> CMP
    CNT --> LATCH[Cycle boundary update]
    LATCH --> DUTY
    CMP --> PIN[PWM output pin]
    PIN --> DRIVER[Gate driver and switching stage]
```

| Application | Role of PWM | Essential qualification |
|---|---|---|
| Motor control | Sets bridge voltage average and regulates winding current/torque | Winding inductance, back EMF, current feedback, freewheel paths, and commutation determine behavior |
| Power electronics | Controls energy transfer in converters | Ideal buck $V_o\approx DV_{in}$ assumes continuous conduction and steady state; other topologies have different conversion laws |
| Class-D amplifiers | Encodes audio in a switching waveform for an output bridge | Output filtering/load response recovers audio; bridge topology sets differential voltage law, while dead time and nonlinearity affect distortion |
| LED or actuator drive | Adjusts average current or delivered energy | Peak current, ripple, switching loss, and load dynamics still matter |

PWM can be an analog modulation method even though output levels are two-valued. A timer implements quantized duty settings; that does not make its pin a PCM sample stream. Higher $f_{sw}$ can ease output filtering but increases switching losses and timing demands. Complementary bridge outputs need dead time to prevent simultaneous conduction; this also perturbs the ideal average law.

### 9.6 PPM: Displacement, M-ary Symbols, and Synchronization

For analog PPM, hold pulse height $A$ and width $\tau$ fixed and shift the pulse within its frame:

$$s_{PPM}(t)=A\sum_n h_\tau\bigl(t-nT_s-t_0-\delta_n\bigr),\qquad \delta_n=k_p x(nT_s).$$

Here $k_p$ has units s/V, and $t_0$ is the nominal pulse start within the frame. Require $0\le t_0+\delta_n$ and $t_0+\delta_n+\tau\le T_s$, with extra guard time for uncertainty. A ramp threshold crossing can supply a variable edge; a one-shot then makes a fixed-width pulse. A receiver measures displacement from a recovered reference and maps it back to amplitude. Pulse-height limiting can reduce amplitude sensitivity but cannot remove timing noise.

**M-ary PPM** divides a symbol into $M$ allowed slots and transmits one pulse in slot $m\in\{0,\ldots,M-1\}$. For slot duration $T_{slot}$ and no guard slots,

$$T_{sym}=MT_{slot},\qquad M=2^b\ \Rightarrow\ b=\log_2M,\qquad R_b=\frac{\log_2M}{MT_{slot}}.$$

For non-power-of-two $M$, $\log_2M$ is the maximum equiprobable information in bits/symbol; a simple fixed binary mapping can use only $\lfloor\log_2M\rfloor$ bits without more elaborate coding. Guard slots increase symbol duration and reduce gross rate.

```mermaid
flowchart LR
    B[Two input bits: 10] --> MAP[4-PPM example: binary slot mapping]
    MAP --> FRAME[One symbol: four sequential slots]
    FRAME --> S0[Slot 0: empty]
    S0 --> S1[Slot 1: empty]
    S1 --> S2[Slot 2: pulse]
    S2 --> S3[Slot 3: empty]
    S3 --> NEXT[Next symbol boundary]
```

The diagram is a timeline of one selected symbol, not four parallel transmissions. This binary slot mapping sends $00,01,10,11$ to slots $0,1,2,3$. With $T_{slot}=10$ ns, 4-PPM has $T_{sym}=40$ ns, two bits/symbol, and gross rate 50 Mbit/s. Pulse width must fit its slot, allowing real detector response and jitter.

The receiver must recover both **slot timing** and **symbol boundaries**. Preambles, synchronization markers, tracking loops, and guard intervals prevent a displaced frame reference from turning the same pulse into another symbol. In direct optical detection it can compare photon counts or integrated energies across slots; background photons, missing detections, detector dead time, and false detections complicate decisions.

PPM is useful in photon-limited free-space and deep-space optical links because it concentrates energy into selected intervals and supports direct detection. Increasing $M$ can improve photon efficiency but demands more slots, bandwidth for short pulses, peak-power capability, and precise timing; it is not a free increase in throughput. See the [NASA/JPL optical PPM receiver study](https://tmo.jpl.nasa.gov/progress_report/42-148/148K.pdf) for a concrete receiver design.

### 9.7 PCM: Samples, Quantizer Indices, and Codewords

PCM performs three distinct operations: sample the bandlimited waveform, quantize its amplitude to one of $M$ reconstruction levels, then encode the level index in a codeword. For $M=2^N$, each fixed-length codeword contains $N$ bits. The quantizer error and bin conventions remain those in [Chapter 5](#chapter-5--quantization); sampling alone introduces no amplitude quantization.

```mermaid
flowchart LR
    X[Analog input] --> AA[Analog anti alias filter]
    AA --> S[Sampler and hold at Fs]
    S --> Q[Quantizer: M levels]
    Q --> E[Encode index as N-bit word]
    E --> F[Framing and serialization]
    F --> TX[Line interface or channel modulator]
```

The receiver recovers timing and framing, decides channel symbols, rebuilds codewords, decodes each quantizer index to its reconstruction value, expands companded values when applicable, then uses a DAC and reconstruction filter. The complete existing transmitter and receiver diagrams are in [Section 6.1](#61-pcm-transmitter-and-receiver). Quantization loss remains even with error-free transport; incorrect bits can introduce additional sample errors.

For $C_{ch}$ independent channels, each at $F_s$ samples/s with $N$ bits/sample,

$$R_b=\frac{\text{samples}}{\text{second}}\frac{\text{bits}}{\text{sample}}\times C_{ch}=C_{ch}F_sN.$$

**8-bit, 8 kHz PCM:** one channel gives $8000\times8=64{,}000$ bit/s = 64 kbit/s; sample spacing is 125 μs. This excludes framing, line coding, error-correction, and packet overhead. Stereo with the same parameters would double payload to 128 kbit/s.

[G.711](https://www.itu.int/rec/T-REC-G.711/en) uses 8 ksample/s and eight-bit companded speech codewords, as covered in [Section 6.2](#62-g711-8-khz-8-bits-and-ds0) and [Section 7.7](#77-g711-segments-codewords-and-practical-encoding). Matching 64 kbit/s does not make an arbitrary eight-bit uniform PCM stream G.711 compliant: its A-law/μ-law mapping and bit conventions must also match. PCM source words can be transported by different line codes or modulation formats, including digital PAM.

### 9.8 PDM, Sigma-Delta Feedback, and MEMS Microphones

A synchronous one-bit PDM stream has one bit $b[n]\in\{0,1\}$ per modulator clock. Individual bits are not accurate instantaneous amplitude estimates. Information lies in their local density and temporal structure. Adjacent ones can form a continuous high interval; the name does not require a low gap after every bit.

Map logic to normalized bipolar DAC values $y[n]=2b[n]-1\in\{-1,+1\}$. In a window of $W$ bits, define density

$$\rho_W=\frac1W\sum_{n=0}^{W-1}b[n],\qquad \overline y_W=2\rho_W-1.$$

The second equality is exact. Interpreting it as input amplitude requires bounded loop states and sufficiently slow input over the averaging window. For the [first-order teaching loop](#47-sigma-delta-adc),

$$u[n]=u[n-1]+x[n]-y[n-1],\qquad y[n]=\begin{cases}+1,&u[n]\ge0,\\-1,&u[n]<0.\end{cases}$$

Summing the state equation over $n=0,\ldots,W-1$ yields

$$\frac1W\sum_{n=0}^{W-1}x[n]=\frac1W\sum_{n=0}^{W-1}y[n-1]+\frac{u[W-1]-u[-1]}W.$$

For bounded state, the last term vanishes with long windows, and shifting the output window by one bit changes its mean by at most $2/W$. Thus the input mean approaches $2\rho_W-1$. With physical feedback levels $\pm V_D$,

$$\overline x_{physical}\approx V_D(2\rho_W-1),\qquad \rho_W\approx\frac12\left(1+\frac{\overline x_{physical}}{V_D}\right).$$

For zero input expect about 50% ones, not all zeros. With $V_D=1$ V and a slowly varying 0.2 V input, expected density is 0.6. With unipolar feedback levels $0,V_D$, the corresponding mean is $V_D\rho_W$; physical logic-pin voltage is not automatically the converter's analog scale.

```mermaid
flowchart LR
    X[Normalized analog input] --> SUM[Subtract feedback]
    SUM --> INT[Integrator or loop filter]
    INT --> Q[Clocked one-bit quantizer]
    CLK[Modulator clock Fm] --> Q
    Q --> B[PDM bits b]
    Q --> DAC[One-bit feedback DAC]
    DAC --> DEL[Feedback delay for teaching model]
    DEL -->|Negative feedback| SUM
```

Sigma-delta is a feedback conversion/noise-shaping architecture; PDM describes a density representation. One-bit sigma-delta output is commonly PDM, while multibit sigma-delta output is not one-bit PDM. PDM can also be generated by a digital accumulator without an analog input circuit. The linearized noise-transfer function, oversampling benefit, and cautions about idle tones and instability are in [Section 4.7](#47-sigma-delta-adc). The diagram's explicit feedback delay matches the equations above; real continuous-time or higher-order loops can use different timing.

A typical PDM MEMS microphone contains a diaphragm/backplate transducer, bias and charge-sensitive analog front end, sigma-delta modulator, clock/control logic, and a digital output buffer. A host supplies the microphone clock and captures the PDM data, then filters and decimates it into PCM. PCM-output microphones instead include more digital conversion/interface processing internally; analog MEMS microphones lack that digital output chain. Device-specific clock ranges, edge selection, startup, supply coupling, and output timing must be respected. Two microphones may share a data wire by driving opposite clock edges only when their interface specification supports it; separate each edge stream before filtering. [ST's PDM microphone interfacing note](https://www.st.com/content/ccc/resource/technical/document/application_note/group0/7d/62/3d/ad/24/57/47/78/DM00380469/files/DM00380469.pdf/jcr%3Acontent/translations/en.DM00380469.pdf) describes capture and conversion architectures.

### 9.9 Oversampling, Digital Low-Pass Filtering, and Decimation

Oversampling places the modulator clock $F_m$ well above twice the useful signal bandwidth $B$:

$$\mathrm{OSR}=\frac{F_m}{2B}.$$

Filtering estimates baseband amplitude from many bits and rejects out-of-band shaped noise. Decimation then keeps every $R$th **filtered** value:

$$v[n]=\sum_k h[k]y[n-k],\qquad x_{PCM}[m]=v[mR],\qquad F_{out}=\frac{F_m}{R},\qquad R=\frac{F_m}{F_{out}}.$$

An integer decimator requires integer $R$; other ratios need rational or asynchronous rate conversion. Selecting every $R$th raw bit aliases noise and leaves a one-bit sequence rather than a useful amplitude estimate. To protect the entire output Nyquist interval, suppress content outside $\pm F_{out}/2$ before downsampling. If only a narrower passband $B$ must be protected, the detailed stopband mask follows the bands that fold into that passband. Finite filters require transition width and an alias-noise budget; later filtering cannot undo prior aliases.

```mermaid
flowchart LR
    MIC[Clocked PDM microphone] --> CAP[Capture one channel of bits]
    CAP --> MAP[Map bits to signed values]
    MAP --> LP[Digital low-pass at high rate]
    LP --> DS[Keep every R-th filtered sample]
    DS --> COMP[Optional lower-rate compensation filter]
    COMP --> SCALE[Gain normalization rounding and saturation]
    SCALE --> PCM[Multibit PCM at Fout]
```

**3.072 MHz to 48 kHz example:**

$$R=\frac{3{,}072{,}000}{48{,}000}=64.$$

Each output interval spans 64 input bit periods, but a practical filter's impulse response usually spans multiple intervals. A 64-bit count is only a simple boxcar estimate, with substantial droop and limited alias rejection; it does not establish a precision specification. For $B=20$ kHz, $\mathrm{OSR}=3{,}072{,}000/(2\times20{,}000)=76.8$, whereas $R=64$. The output Nyquist frequency is 24 kHz, leaving 4 kHz between the useful band edge and that boundary. OSR and decimation factor coincide only when $F_{out}=2B$.

A practical chain may factor 64 as $8\times8$, with a CIC front stage and FIR stages providing passband shaping and the anti-alias attenuation required **before each reduction**. An output FIR cannot repair noise already folded into the useful band by an inadequate first stage. The PCM word length is chosen with gain, noise, rounding, and application requirements; rate reduction by 64 does not imply either six-bit or 64-bit precision. For a concrete hardware example, the [Analog Devices ADAU7118](https://www.analog.com/en/products/adau7118.html) supports PDM-to-PCM conversion with selectable decimation ratios including 64.

### 9.10 CIC Decimators: Derivation, FPGA Arithmetic, and Droop

A cascaded integrator-comb (CIC) decimator uses $L$ integrators at input rate, downsampling by integer $R$, and $L$ combs at output rate. Each low-rate comb subtracts a version delayed by $d$ **output samples**, typically $d=1$ or 2. All stages start from declared reset states for the following transfer derivation.

An integrator obeys $v_i[n]=v_i[n-1]+v_{i-1}[n]$, so its transfer is $1/(1-z^{-1})$. A low-rate comb obeys $w_j[m]=w_{j-1}[m]-w_{j-1}[m-d]$ and has transfer $1-z_o^{-d}$ at output-rate variable $z_o$. Moving the comb before the downsampler makes its delay $Rd$ input samples. The equivalent **input-rate prefilter**, followed by downsampling, is therefore

$$H_{CIC}(z)=\left(\frac{1-z^{-Rd}}{1-z^{-1}}\right)^L=\left(\sum_{k=0}^{Rd-1}z^{-k}\right)^L.$$

The complete rate-changing system is not an ordinary single-rate LTI filter; $H_{CIC}$ describes the equivalent filter before $\downarrow R$. Although individual integrators have DC poles, the comb zeros cancel them in this ideal combined response, leaving an FIR equivalent. Its DC gain and normalized response are

$$G_0=(Rd)^L,\qquad \widetilde H(z)=H_{CIC}(z)/(Rd)^L,$$

$$\left|\widetilde H(e^{j2\pi f/F_m})\right|=\left|\frac{\sin(\pi fRd/F_m)}{Rd\sin(\pi f/F_m)}\right|^L,$$

with value one by continuity at DC. Zeros occur at multiples of $F_m/(Rd)$ except where numerator and denominator vanish together. Equivalent FIR length is $L(Rd-1)+1$, and group delay is $L(Rd-1)/(2F_m)$ seconds, apart from implementation pipeline delays and the selected downsampling phase. [AMD's CIC reference](https://docs.amd.com/r/en-US/ug958-vivado-sysgen-ref/CIC-Filter) documents the integrator/comb structure and rate parameters.

```mermaid
flowchart LR
    X[Signed input at Fm] --> I1[Integrator 1: accumulator]
    I1 --> IM[Remaining integrators through L]
    IM --> R[Downsample by R]
    R --> C1[Comb 1: subtract d-sample delay]
    C1 --> CM[Remaining combs through L]
    CM --> G[Normalize gain by Rd to power L]
    G --> FIR[Compensation FIR if required]
    FIR --> O[PCM at Fm divided by R]
```

For $L=1$, omit the two nodes labeled “remaining”; for $L=3$, each represents two more stages. The comb delays are measured in low-rate samples. In an FPGA, additions, subtractions, and registers implement the core without general multipliers. A single fast clock with a clock-enable every $R$ input samples can operate the combs and output-valid signal; a new physical clock is not mandatory. Capture the serial microphone interface with proper timing constraints and handle any actual clock-domain crossing explicitly.

For signed $B_{in}$-bit input, a conservative full-precision common width is

$$B_{acc}=B_{in}+\left\lceil L\log_2(Rd)\right\rceil.$$

The $\{-1,+1\}$ mapping needs at least two signed bits, even though the physical input has one logic bit. With $L=3,R=64,d=1$, $G_0=64^3=262{,}144=2^{18}$ and this rule gives $B_{acc}=20$ for $B_{in}=2$. Integrator states can grow without bound for DC mathematically. Compatible two's-complement **modular wraparound**, at adequate common width and without intermediate saturation, allows the comb differences to recover the bounded output. This relies on the CIC modular arithmetic property; saturation inside an integrator destroys that cancellation. Any pruning requires a separate error budget. Normalize at the output, then round and saturate to the chosen PCM width; output word length alone is not ENOB.

CIC filters have sinc-shaped **passband droop** and weak rejection between their zeros. In the full 64:1, third-order example at $F_m=3.072$ MHz, the normalized magnitude at 20 kHz is approximately 0.4019, or −7.92 dB. Thus this simple CIC alone is a poor flat 20 kHz audio converter, even though its output rate is correct. A compensation FIR can approximate the inverse droop only over the useful passband; it cannot invert nulls or undo aliasing. Using a smaller first-stage ratio and sharper FIR filtering before subsequent decimation can improve the complete response. Specify ripple, stopband attenuation, noise integration, arithmetic width, and latency before claiming converter performance.

### 9.11 Comparison and Educational MATLAB Laboratory

| Technique | Information-bearing quantity | Analog/digital distinction | Typical generation and recovery | Main sensitivity or cost | Representative uses |
|---|---|---|---|---|---|
| PAM | Pulse amplitude | Continuous analog samples or finite digital levels | Switch/hold and reconstruction LPF; or digital symbol mapper and level decisions | Analog amplitude noise and hold droop; digital level spacing, ISI, thresholds, clock recovery | Sampled TDM, converter front ends, PAM-4 serial links |
| PWM | Pulse width or duty cycle | Analog command can vary continuously; timer duty is discrete | Ramp/comparator or timer/compare; LPF or plant averaging | Edge timing, switching ripple/loss, duty resolution and dead time | Motors, DC converters, Class-D audio |
| PPM | Pulse displacement or occupied slot | Continuous displacement or M discrete positions | Variable delay/one-shot or slot mapper; timing/energy detector | Slot and frame synchronization, jitter, peak power, bandwidth | Optical links, timing-based telemetry |
| PCM | Binary codeword for quantized amplitude | Digital source representation | Sample/quantize/encode; decode/DAC/reconstruct | Quantization, payload and overhead, word/frame recovery | Telephony, stored audio, digital measurement |
| PDM | Density and structure of one-bit stream | Digital sequence representing amplitude across time | One-bit sigma-delta or digital density generator; LPF and decimation | High clock rate, shaped noise, idle tones, filtering and interface timing | Digital MEMS microphones, oversampled converter interfaces |

There is no universal bandwidth ranking independent of rate, pulse shape, alphabet size, error target, and channel. PCM bit rate is not an analog bandwidth in Hz; PPM slot rate is not its symbol rate; PWM switching rate is not signal bandwidth; PDM clock rate is not PCM output sample rate. PAM and PWM can encode information without quantizing an analog input, while PCM intentionally quantizes it. PDM requires temporal filtering to obtain useful precision.

Run [experiments/pulse_modulation_demo.m](experiments/pulse_modulation_demo.m) from the project root:

```matlab
run('experiments/pulse_modulation_demo.m')
```

The base-MATLAB script plots natural and flat-top PAM, fixed and modulated PWM, a simplified first-order PDM bitstream, and a filtered/decimated amplitude estimate. Its finite windowed-sinc FIR is an educational choice, not a specified production audio filter. It uses the 3.072 MHz to 48 kHz ratio and compensates known FIR delay for plotting, discarding startup and tail regions. It also plots a CIC's predicted droop without claiming an FPGA implementation or standards-compliant PDM converter. No microphone hardware, standard codec compliance, or guaranteed audio resolution is implied.

**Revision:** identify the information-bearing parameter, declare the analog/digital alphabet and timing, distinguish sample rate from bit and symbol rates, filter before rate reduction, and budget gain, finite precision, synchronization, and delay together.

## Chapter 10 — Line Coding and Clock Recovery (Lesson 1.10)

### 10.1 From Binary Information to a Physical Link

A bit is an abstract choice between two values. A cable transports voltage/current waves, and an optical link transports light, so a transmitter must map bits into physical waveforms. **Line coding** defines a baseband mapping from bits and encoder state to signal levels or transitions. The receiver reverses the mapping after recovering timing and deciding the received levels. PCM defines source sample codewords; it does not by itself define the electrical waveform that carries those bits.

```mermaid
flowchart LR
    S[Analog source] --> AA[Anti alias filter]
    AA --> ADC[ADC: sample and quantize]
    ADC --> PCM[PCM words]
    PCM --> F[Framing and serialization]
    F --> LC[Line encoder]
    LC --> PS[Pulse shaping and line driver]
    PS --> CH[Physical channel]
    CH --> RX[Equalization decisions and clock recovery]
    RX --> LD[Line decoder and frame recovery]
    LD --> DSP[Recovered words and DSP]
```

Follow [PCM transmitter/receiver](#61-pcm-transmitter-and-receiver), [Lesson 1.9 pulse modulation](#chapter-9--pulse-modulation-lesson-19), and [mathematical foundations](#mathematical-foundations-for-digital-communication-and-dsp) for shared definitions. A line code can be described as a digital pulse-modulation scheme, but its design emphasis is timing, disparity, framing compatibility, and channel transport. Carrier modulation translates information onto a carrier; scrambling redistributes bit patterns; error-correction coding adds structured redundancy to recover from errors. A system may combine all of them. HDB3/B8ZS are sometimes called zero-substitution scramblers; they are deterministic AMI substitution codes, distinct from pseudorandom polynomial scrambling.

For line bit rate $R_b$ in bit/s and bit duration $T_b$ in seconds/bit,

$$R_b=\frac{\text{number of transmitted bits}}{\text{elapsed time}},\qquad T_b=\frac1{R_b}.$$

At **1 Mbit/s**, $T_b=1\,\mu\mathrm{s}$; at **5 Mbit/s**, $T_b=0.2\,\mu\mathrm{s}=200$ ns. A half-bit interval is respectively 500 ns or 100 ns. These are line-bit intervals: source payload rate can be lower because of framing or block-code overhead. Baud is the symbol rate, not automatically bit rate; PAM-4 carries two mapped bits/symbol before overhead.

A voltage **level** can encode a bit directly; a voltage **transition** is a change from the previous level and can encode a differential rule or provide a timing observation. A three-level code need not carry $\log_2 3$ arbitrary bits per interval: AMI uses its extra polarity state for constraints, while still carrying one source bit per interval. All levels below are idealized differential or receiver-referenced voltages, not particular interface pin specifications.

### 10.2 Mean Voltage, DC, Baseline Wander, and Channel Constraints

For a finite observation of duration $T_{obs}$, mean voltage and mean-square voltage are

$$\overline v=\frac1{T_{obs}}\int_{t_0}^{t_0+T_{obs}}v(t)\,dt,\qquad
V_{rms}^2=\frac1{T_{obs}}\int_{t_0}^{t_0+T_{obs}}v^2(t)\,dt.$$

For $N_b$ full-width equal-duration levels $a_k$, $T_{obs}=N_bT_b$ and each level contributes area $a_kT_b$, so

$$\overline v=\frac1{N_b}\sum_{k=0}^{N_b-1}a_k.$$

For half-bit levels, average over both halves, including zeros. The infinite-time mean, when it exists, is the DC component; a finite record's mean is an estimate, not proof that the code is DC-balanced for every possible data stream. Zero **ensemble** mean for fair random bits does not guarantee a bounded cumulative area for every message. Define running digital sum $D_N=\sum_{k=0}^{N-1}a_k/A$ for fixed pulse shapes. A bound on that running imbalance is a stronger channel-friendly property than fair-bit averaging alone.

Transformers and coupling capacitors reject DC and attenuate very low frequencies. A long fixed level then decays toward the receiver's baseline. As a simple model, a one-pole AC coupling path has $H_{HP}(s)=s\tau/(1+s\tau)$. An input step $A/s$ gives output transform $A\tau/(1+s\tau)$ and voltage $Ae^{-t/\tau}$ for $t\ge0$. Its apparent decision levels drift during a long run; data-dependent low-frequency content causes **baseline wander**. Differential electrical signaling rejects some common-mode disturbances but does not automatically cancel differential DC imbalance.

The channel also limits high frequencies: finite rise time, skin/dielectric losses, dispersion, reflections, and receiver bandwidth spread pulses into neighbors, causing intersymbol interference (ISI). More transitions aid timing but generally require more high-frequency response and can increase switching/EMI costs. Noise immunity depends on level separation, signal energy, receiver filtering and equalization, jitter, and decision thresholds. Under identical symmetric Gaussian voltage noise with sampled levels $\pm A$, variance $\sigma^2$, and threshold zero, a simple level decision has error probability $Q(A/\sigma)$; this is a stated scalar decision model, not a universal ranking of line codes. Compare codes at declared voltage swing, average power, bandwidth, and bit rate.

### 10.3 Unipolar NRZ and Polar NRZ-L

**Unipolar non-return-to-zero (NRZ)** maps $0\to0$ V and $1\to+A$ V, held for the entire bit. “NRZ” means no required return to zero within the bit, not that adjacent bits cannot cause transitions. For probability $p=P(1)$,

$$E[a_k]=(1-p)0+pA=pA,\qquad E[a_k^2]=pA^2.$$

For independent equally likely bits and $A=5$ V, long-run mean is $A/2=2.5$ V and $V_{rms}=A/\sqrt2\approx3.5355$ V. The source has DC that a transformer cannot pass. Long all-zero or all-one runs provide no interior transitions for timing recovery.

**Polar NRZ-L** maps $0\to-A$ and $1\to+A$ and decides the absolute level relative to a threshold. Our polarity convention is explicit; some texts exchange the labels. For $p=P(1)$,

$$E[a_k]=pA-(1-p)A=A(2p-1).$$

Fair bits give zero mean, but an arbitrarily long run of ones stays at $+A$, so this is not guaranteed DC balance or run-length limitation. Reversing channel polarity swaps the decoded bits unless the receiver compensates. At a fixed peak-to-peak swing, noise margins must be compared with the same normalization rather than assuming that the word “polar” alone provides a performance gain.

**Worked sequence**, transmitted left to right: `10110010`. Let $A=1$ V; `+` means $+1$ V, `-` means $-1$ V, and `0` means zero voltage.

| Bit position | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Data | 1 | 0 | 1 | 1 | 0 | 0 | 1 | 0 |
| Unipolar NRZ (V) | 1 | 0 | 1 | 1 | 0 | 0 | 1 | 0 |
| Polar NRZ-L (V) | +1 | −1 | +1 | +1 | −1 | −1 | +1 | −1 |

There are four ones. Unipolar finite-record average is $4/8=0.5$ V and polar NRZ-L average is $(4-4)/8=0$ V. With 5 V unipolar high level, the same record averages 2.5 V. These averages assume full bit cells and do not include startup/end idle intervals.

### 10.4 NRZ-I: Encoding Transitions with State

Here **NRZ-I** toggles its level at the **start** of a bit containing 1, and holds for 0. Protocols that toggle on 0 also exist; the name alone is insufficient. If $b_k\in\{0,1\}$ and $\ell_{k-1}\in\{-A,+A\}$ is the previous bit's level,

$$\ell_k=\ell_{k-1}(-1)^{b_k}.$$

For initial level $\ell_{-1}=-A$ and `10110010`, track each decision:

| Position | Bit | Previous level | Action | Emitted level |
|---|---|---|---|---|
| 1 | 1 | − | Toggle | + |
| 2 | 0 | + | Hold | + |
| 3 | 1 | + | Toggle | − |
| 4 | 1 | − | Toggle | + |
| 5 | 0 | + | Hold | + |
| 6 | 0 | + | Hold | + |
| 7 | 1 | + | Toggle | − |
| 8 | 0 | − | Hold | − |

Output is `+ + - + + + - -`; its finite-record mean is $(5-3)A/8=A/4$, despite the balanced source bits. Decode 1 when the current level differs from the previous level and 0 otherwise. An initial reference level or a preamble is needed to decode the first bit. A global polarity inversion preserves transition decisions if the initial reference is inverted too; otherwise the first decision can be ambiguous. An isolated level-decision error can corrupt two adjacent differentially decoded bits.

Long ones toggle every bit and help timing; long zeros hold a constant level and do not. NRZ-I does not guarantee DC balance for arbitrary input.

```mermaid
flowchart LR
    B[Current bit] --> L[NRZ-L mapper: zero negative and one positive]
    L --> O[Absolute level output]
    B --> X[NRZ-I XOR with previous binary level]
    Q[Previous-level register] --> X
    X --> N[New binary level]
    N --> P[Map binary level to plus or minus A]
    N -->|Update on accepted bit| Q
```

### 10.5 Return-to-Zero: Unipolar and Polar

For RZ duty fraction $0<\alpha<1$, a pulse occupies only $\alpha T_b$ and the rest of the bit returns to zero. **Unipolar RZ** sends $(+A,0)$ for 1 and $(0,0)$ for 0 in the half-duty case. **Polar RZ** sends $(+A,0)$ for 1 and $(-A,0)$ for 0. Here each pair lists first-half and second-half voltages, not two source bits.

For independent bits with $P(1)=p$, time-averaged means are $\alpha pA$ for unipolar RZ and $\alpha A(2p-1)$ for polar RZ. A half-duty unipolar fair-bit waveform with 5 V peaks averages 1.25 V, not 2.5 V. Fair polar RZ has zero average, but a long run of ones still has positive area per bit; returning to zero alone does not enforce charge balance.

For `10110010`, half-bit pairs are:

- Unipolar RZ: `+0 00 +0 +0 00 00 +0 00`.
- Polar RZ: `+0 -0 +0 +0 -0 -0 +0 -0`.

Unipolar RZ still has no transitions during long zero runs. Ideal polar RZ has pulse edges every bit even for long constant data, but requires a third level and a corresponding detector; frame acquisition is still required. Narrower pulses broaden their sinc envelope: first nonzero pulse-transform null is $1/(\alpha T_b)$, hence $2R_b$ for half-duty RZ. At fixed peak amplitude, narrower pulses also reduce energy per bit; at fixed energy, their peak amplitude must rise. More detail on [rectangular-pulse transforms](#mf3-fourier-series-and-the-continuous-time-fourier-transform) and [PAM](#92-pam-natural-sampling-flat-tops-and-circuits) is already available.

### 10.6 Bipolar AMI and Deliberate Violations

**Alternate mark inversion (AMI)** maps data zeros to zero voltage and data ones (marks) to pulses whose signs alternate. It uses three levels $-A,0,+A$ but carries one data bit per bit cell. Initialize the preceding nonzero pulse to $-A$, so the first mark is $+A$. Zeros leave the polarity state unchanged.

For `10110010`, marks at positions 1, 3, 4, and 7 are $+,-,+,-$:

$$\text{AMI levels: }+\ \ 0\ \ -\ \ +\ \ 0\ \ 0\ \ -\ \ 0.$$

Its sum is zero for this record. With equal pulse areas, any ordinary AMI prefix has signed mark count differing by at most one; its cumulative area is bounded, unlike arbitrary polar NRZ-L. That suppresses DC and very low-frequency imbalance. Long zero runs, however, contain no pulses and deprive the receiver of timing observations. Long ones produce alternating mark signs and frequent edges.

```mermaid
flowchart TD
    B[Accept next data bit] --> Q{Bit is one?}
    Q -->|No| Z[Emit zero and retain last-pulse sign]
    Q -->|Yes| T[Negate last nonzero pulse sign]
    T --> P[Emit mark and store new sign]
    Z --> B
    P --> B
```

A **bipolar violation** is a nonzero pulse with the same sign as the preceding nonzero pulse, ignoring intervening zeros. Ordinary AMI forbids it. It may reveal a channel error, but HDB3/B8ZS deliberately introduce specific patterns containing violations to replace zero runs. A violation is not automatically a payload 1 or an error: the decoder must inspect context. AMI line coding alone is not forward error correction.

For the textbook level tables, each nonzero level lasts a full bit. Practical T/E interfaces use specified pulse widths and pulse masks, often RZ-like. Polarity substitution rules apply to pulse signs regardless of this display choice. Exact spectra and interoperability require the actual pulse mask, impedance, voltage, jitter, and receiver requirements; see [ITU-T G.703](https://www.itu.int/rec/T-REC-G.703/en).

### 10.7 HDB3: Four-Zero Substitution and Mark Parity

High-density bipolar of order 3 (HDB3) extends AMI so arbitrary source zeros do not produce unbounded pulse-free runs. Its historical role in E-carrier transport was to preserve timing and low-frequency balance while carrying data patterns transparently. The “3” refers to at most three consecutive zero **line symbols**, not a three-bit codeword. Four source zeros are replaced by `000V` or `B00V` without adding bit cells. `B` is a balancing pulse that obeys the current AMI alternation rule; `V` is a violation relative to the preceding nonzero line pulse.

Track (1) last transmitted nonzero sign $p\in\{-A,+A\}$ and (2) the count $c$ of ordinary data marks **since the last substitution's V**. Reset $c=0$ after each substitution; reset initialization here is $p=-A,c=0$. Counting nonviolating pulses between V events is an equivalent parity rule when the inserted B is handled consistently. Do not count a B as a source data 1.

- Ordinary 1: transmit $-p$, update $p\leftarrow-p$, and increment $c$.
- Ordinary 0 outside a group of four: transmit 0 and keep the state.
- Four zeros with **odd** $c$: transmit `000V` with $V=p$. Update last sign to $V$ and reset $c=0$.
- Four zeros with **even** $c$: transmit `B00V` with $B=-p$ and $V=B=-p$. Update last sign to $V$ and reset $c=0$.

| Last sign before four zeros | Odd mark count: `000V` | Even mark count: `B00V` |
|---|---|---|
| + | `0 0 0 +` | `- 0 0 -` |
| − | `0 0 0 -` | `+ 0 0 +` |

Why parity? Starting from a previous violation sign $v$, after $c$ normal alternating marks the last sign is $p=v(-1)^c$. For odd $c$, using $V=p$ makes the new V opposite the previous V. For even $c$, inserting $B=-p$ and using $V=B$ again makes the new V opposite the previous V. Thus successive violations alternate sign and avoid accumulation of same-sign substitution area. Startup must state a virtual preceding sign/count; it must not invent a rule that the first substitution is always `000V`. Our initialization makes an initial group of four zeros use `B00V`.

```mermaid
flowchart TD
    IN[Buffer input and retain last sign p and mark count c] --> Z{Next four bits all zero?}
    Z -->|No| A[Use ordinary AMI and count data marks]
    Z -->|Yes| PAR{Mark count c odd?}
    PAR -->|Yes| O[Emit 000V with V equal to p]
    PAR -->|No| E[Emit B00V with B and V equal to negative p]
    O --> U[Set p to V and reset c to zero]
    E --> U
    A --> IN
    U --> IN
```

**Worked state trace:** source `1 0000 11 0000 0000 1`, with $p=-,c=0$ initially.

| Source block | State before $(p,c)$ | Rule | Line symbols | State after $(p,c)$ |
|---|---|---|---|---|
| `1` | $(−,0)$ | Ordinary AMI | `+` | $(+,1)$ |
| `0000` | $(+,1)$ | Odd: `000V` | `0 0 0 +` | $(+,0)$ |
| `11` | $(+,0)$ | Two ordinary marks | `- +` | $(+,2)$ |
| `0000` | $(+,2)$ | Even: `B00V` | `- 0 0 -` | $(−,0)$ |
| `0000` | $(−,0)$ | Even: `B00V` | `+ 0 0 +` | $(+,0)$ |
| `1` | $(+,0)$ | Ordinary AMI | `-` | $(−,1)$ |

Violation signs are $+,-,+$. For an all-zero startup, eight zeros become `+ 0 0 +  - 0 0 -`. The requested `10110010` contains no run of four zeros, so its HDB3 output equals ordinary AMI: `+ 0 - + 0 0 - 0` under the same startup.

**Decoder operation:** recover signed line pulses and identify a same-sign violation relative to the preceding nonzero pulse. A valid `000V` restores four source zeros. A valid `B00V` restores **both** B and V to zero, along with the two intervening zeros. The B may initially look like a normal payload mark, so retain a short buffer before releasing decoded bits. Check context, expected parity, alternating violation signs, and code violations; do not just map all nonzero pulses to ones. For the worked trace, decoding `+ / 000+ / -+ / -00- / +00+ / -` reconstructs `1 / 0000 / 11 / 0000 / 0000 / 1`. Channel errors can mimic or damage substitutions, so successful pattern checks do not guarantee error-free data. The historical [ITU G.703 HDB3 definition](https://search.itu.int/history/HistoryDigitalCollectionDocLibrary/4.258.43.en.1008.pdf) explains alternating violation polarity; use the current recommendation for interface compliance.

### 10.8 B8ZS: Eight-Zero Substitution and Polarity Tracking

Bipolar with eight-zero substitution (B8ZS) extends AMI for transparent data over T1-family interfaces. Eight source zeros become `000VB0VB`. Here V repeats the immediately preceding nonzero sign and B is opposite that sign, evaluated sequentially. If the last sign before the block is $p$,

$$[0,0,0,p,-p,0,-p,p]$$

is the emitted block. The first V has sign $p$, the first B has $-p$, the second V repeats $-p$, and the final B returns to $p$. The sum is zero and the last sign after the block equals the sign before it. The next ordinary mark is therefore $-p$. There is no HDB3-style mark-count rule.

| Preceding sign | Positions 1–8 replacing zero bits | Violation positions within block |
|---|---|---|
| + | `0 0 0 + - 0 - +` | 4 and 7 |
| − | `0 0 0 - + 0 + -` | 4 and 7 |

**Worked source:** `1 00000000 1 00000000 1`, initialized with preceding sign $-$.

| Input block | Last sign before | Encoded symbols | Last sign after | Decoded bits |
|---|---|---|---|---|
| `1` | − | `+` | + | `1` |
| `00000000` | + | `0 0 0 + - 0 - +` | + | `00000000` |
| `1` | + | `-` | − | `1` |
| `00000000` | − | `0 0 0 - + 0 + -` | − | `00000000` |
| `1` | − | `+` | + | `1` |

For `10110010`, no substitution occurs and output again equals AMI. For sixteen startup zeros with last sign $-$, the block `0 0 0 - + 0 + -` repeats twice. There are at most seven consecutive zero line symbols in a valid stream. The decoder recognizes the full polarity-aware eight-symbol pattern, restores eight zeros, and updates its last-sign state from the transmitted pulses. Unexpected violations are reported as code errors; two arbitrary violations are not sufficient to declare a B8ZS block. [Cisco's T1 line-code reference](https://www.cisco.com/c/en/us/td/docs/ios-xml/ios/interface/command/ir-cr-book/ir-s2.html) describes the deliberate violation positions and T1 use.

```mermaid
flowchart LR
    B[Source bits] --> BUF[Buffer and detect eight zeros]
    BUF --> EN[AMI or polarity-aware 000VB0VB substitution]
    S[Last nonzero sign state] --> EN
    EN --> CH[Line pulses and channel]
    CH --> DEC[Buffer eight symbols and match complete signed pattern]
    DEC --> Z[Matched block becomes eight zeros]
    DEC --> A[Otherwise decode legal AMI or flag violation]
    Z --> OUT[Reconstructed source bits]
    A --> OUT
```

### 10.9 Manchester: Mid-Bit Timing and the IEEE Convention

Manchester sends opposite levels in the two halves of every bit. Under the **IEEE 802.3 convention used here**, $1\to(-A,+A)$ (low-to-high midpoint) and $0\to(+A,-A)$ (high-to-low midpoint). The Thomas convention reverses those data labels; write the convention before drawing or decoding. A direction-sensitive receiver interprets the midpoint transition as the data bit, while the guaranteed midpoint timing helps recover a clock.

For `10110010`, half-bit pairs are

$$(-,+)\quad (+,-)\quad (-,+)\quad (-,+)\quad (+,-)\quad (+,-)\quad (-,+)\quad (+,-).$$

Compact notation is `-+ +- -+ -+ +- +- -+ +-`; each pair is one bit. Decode a rising midpoint as 1 and a falling midpoint as 0, after acquiring the correct bit boundary. Every ideal bit has zero area, so the waveform has no DC component under symmetric equal-half levels, independent of data distribution. Midpoint transitions remain during all-zero and all-one source runs. Boundary transitions may also occur; the receiver must distinguish midpoint and boundary edges rather than treat every edge as a fresh bit.

```mermaid
flowchart LR
    B[Data bit] --> E[Map one to low-high and zero to high-low]
    H[Half-bit timing generator] --> E
    E --> TX[Registered Manchester waveform]
    TX --> CH[Physical channel]
    CH --> CDR[Acquire bit and half-bit phase]
    CDR --> MID[Observe midpoint transition direction]
    MID --> D[Rising gives one and falling gives zero]
```

At line data rate $R_b$, half-bit timing is $2R_b$ intervals/s; that is not twice as many source bits. Ideal Manchester has its first positive non-DC PSD null at $2R_b$, compared with $R_b$ for independent fair polar NRZ with full-bit rectangular pulses. This is a first-null comparison under specified ideal models, not a statement that practical Ethernet requires a brick-wall channel of exactly $2R_b$. [Tektronix's 10BASE-T discussion](https://download.tek.com/document/55W_26293_0_0.pdf) confirms the rising-one/falling-zero mapping and 100 ns bit cells for 10 Mbit/s 10BASE-T. Inverting the waveform swaps ordinary Manchester's decoded data labels unless corrected; the differential variant below avoids dependence on absolute sign.

### 10.10 Differential Manchester and Polarity Inversion

Use this explicit convention: always transition at the midpoint; a data **0 causes a transition at the start** of the bit, and a data **1 causes no start transition**. Some interfaces use a different labeling or shifted cell definition. Initialize the immediately preceding half-bit level to $+A$.

For each bit, compare with that prior final level: toggle at the start for 0, retain it for 1, emit the first half, then toggle unconditionally and emit the second half. For `10110010`:

| Position | Bit | Prior final level | Start transition? | Half-bit pair | New final level |
|---|---|---|---|---|---|
| 1 | 1 | + | No | `+ -` | − |
| 2 | 0 | − | Yes | `+ -` | − |
| 3 | 1 | − | No | `- +` | + |
| 4 | 1 | + | No | `+ -` | − |
| 5 | 0 | − | Yes | `+ -` | − |
| 6 | 0 | − | Yes | `+ -` | − |
| 7 | 1 | − | No | `- +` | + |
| 8 | 0 | + | Yes | `- +` | + |

Compact output is `+- +- -+ +- +- +- -+ -+`. Decode by checking for a start transition relative to the preceding half-bit, and separately verify the mandatory midpoint transition. Global polarity inversion changes neither transition test if the initial reference is inverted too. The first bit still needs a known reference/preamble; polarity tolerance does not solve frame alignment or unknown initial timing. A polarity reversal occurring during a message can itself insert an apparent transition and cause errors. With equal half-bit magnitudes, every bit is DC-balanced and the maximum interior gap between transitions is $T_b$ for either source value.

### 10.11 Recovering Clocks from Transitions

A receiver clock has frequency and phase uncertainty relative to the transmitter. Sampling levels requires locating the correct decision instants; framing then determines where words and packets begin. Clock recovery is not the same as recovering codeword boundaries. For two independent clocks with small fractional frequency error $\epsilon$, a free-running timing error after $N$ bit intervals grows approximately as

$$|\Delta t_N|\approx N|\epsilon|T_b.$$

At 100 ppm ($10^{-4}$), 5000 transition-free bits can accumulate about $0.5T_b$ of drift from an initially aligned ideal reference. At 1 Mbit/s that is 0.5 μs. Noise, initial offset, oscillator wander, and jitter reduce the usable margin; the calculation is not a receiver holdover guarantee.

```mermaid
flowchart LR
    CH[Received analog waveform] --> EQ[Front end and equalizer]
    EQ --> EDGE[Timing or edge observations]
    EDGE --> PD[Phase and frequency error detector]
    PD --> LF[Loop filter]
    LF --> OSC[Controlled oscillator or digital interpolator]
    OSC --> PD
    OSC --> SMP[Decision sampling timing]
    EQ --> SMP
    SMP --> DEC[Symbol decisions and line decoder]
    DEC --> FR[Frame alignment and recovered data]
```

A PLL/CDR loop estimates early/late timing from available transitions and adjusts an oscillator, phase interpolator, or resampler. A digital oversampling receiver can do this with multiple samples per bit rather than a separate analog VCO. In level-coded NRZ, data decisions are usually centered away from boundary transitions. Manchester recovery uses the known half-bit structure and must acquire midpoint versus boundary phase. AMI/HDB3/B8ZS require pulse timing and polarity decisions, with a pulse-free-run constraint supporting timing holdover. Equalization and timing recovery often interact.

More transitions improve observability but do not guarantee clock lock. Loop bandwidth trades tracking of slow frequency/phase changes against following input jitter or noise. Jitter is timing variation; too much closes sampling margin. A CDR can coast during short runs without edges; sufficiently long unbounded runs cannot reliably define bit timing without another reference. A DC-free spectrum is not proof of a spectral line exactly at $R_b$, and recovering timing can involve nonlinear edge detection rather than reading a clock spike from the raw PSD.

| Source run | NRZ-L / unipolar NRZ | NRZ-I, toggle on 1 | Unipolar RZ | Polar RZ | AMI | Manchester / differential Manchester |
|---|---|---|---|---|---|---|
| Long zeros | Constant level | Constant level | Zero, no pulses | Pulses every bit | Zero, no pulses | Mandatory midpoint edges |
| Long ones | Constant level | Toggles each bit | Pulses every bit | Pulses every bit | Alternating marks | Mandatory midpoint edges |

HDB3 and B8ZS replace troublesome zero runs; they do not use a separate clock wire. Long constant data are useful test patterns precisely because a short mixed sequence may conceal synchronization and baseline problems.

### 10.12 Rectangular Pulses, PSD, and Bandwidth Derivations

Let a unit-height causal rectangular pulse occupy $0\le t<T_p$. Using the [CTFT convention](#mf3-fourier-series-and-the-continuous-time-fourier-transform),

$$\begin{aligned}
P(f)&=\int_0^{T_p}e^{-j2\pi ft}\,dt
=\frac{1-e^{-j2\pi fT_p}}{j2\pi f}\\
&=T_p e^{-j\pi fT_p}\frac{\sin(\pi fT_p)}{\pi fT_p}
=T_p\operatorname{sinc}(fT_p)e^{-j\pi fT_p}.
\end{aligned}$$

The normalized sinc is $\operatorname{sinc}(u)=\sin(\pi u)/(\pi u)$ with value 1 at zero. Nonzero zeros occur at $f=m/T_p$, integer $m\ne0$, so the first positive null is $1/T_p$. An amplitude $A$ multiplies the transform by $A$ and squared magnitude by $A^2$. Causality adds phase relative to the centered rectangle; it does not change the magnitude envelope. Abrupt rectangular edges require infinite mathematical bandwidth because sidelobes extend indefinitely.

For a line waveform $s(t)=\sum_k a_k p(t-kT_b)$, assume a stationary symbol sequence and either a uniformly random timing origin over one bit or a time-averaged cyclostationary PSD. With $R_a[m]=E[a_{k+m}a_k^*]$, expand correlation and Fourier transform it to obtain

$$S_s(f)=\frac{|P(f)|^2}{T_b}\sum_{m=-\infty}^{\infty}R_a[m]e^{-j2\pi fmT_b}.$$

For a finite train of $N$ symbols, its transform is $S_N(f)=P(f)\sum_{k=0}^{N-1}a_k e^{-j2\pi fkT_b}$. Expanding $E[|S_N(f)|^2]/(NT_b)$ produces a double sum over pairs $(k,\ell)$. Set $m=k-\ell$; there are $N-|m|$ pairs with that lag, yielding

$$\frac{E[|S_N(f)|^2]}{NT_b}=\frac{|P(f)|^2}{T_b}\sum_{m=-(N-1)}^{N-1}\left(1-\frac{|m|}{N}\right)R_a[m]e^{-j2\pi fmT_b}.$$

Taking $N\to\infty$ gives the PSD relation above under suitable convergence; nondecaying mean/correlation terms are interpreted as spectral distributions. This derivation also connects the PSD to expected periodograms rather than to one arbitrary bit record.

The factor $1/T_b$ counts pulses per second; $|P|^2$ contributes the pulse shape, while the sum contains symbol correlation. This is why AMI and other stateful codes cannot use an independent-symbol PSD merely because they share a rectangular pulse shape. The PSD is nonnegative and has units V²/Hz for voltage signals; dividing its integral by a specified resistance gives average electrical power under that load model.

For independent real symbols of mean $\mu_a$ and variance $\sigma_a^2$, $R_a[m]=\sigma_a^2\delta[m]+\mu_a^2$. Substitution separates random variation from the periodic mean:

$$S_s(f)=\frac{\sigma_a^2}{T_b}|P(f)|^2+
\frac{\mu_a^2}{T_b^2}\sum_{\ell=-\infty}^{\infty}|P(\ell/T_b)|^2\delta(f-\ell/T_b).$$

The impulse train follows from $\sum_m e^{-j2\pi fmT_b}=T_b^{-1}\sum_\ell\delta(f-\ell/T_b)$. For **full-bit NRZ**, $P(f)=T_b\operatorname{sinc}(fT_b)e^{-j\pi fT_b}$; all nonzero harmonic terms vanish. Then

$$S_{NRZ}(f)=\sigma_a^2 T_b\operatorname{sinc}^2(fT_b)+\mu_a^2\delta(f).$$

**Fair polar NRZ-L:** $a_k=\pm A$, $\mu_a=0$, $\sigma_a^2=A^2$, hence

$$S_{polar}(f)=A^2T_b\operatorname{sinc}^2(fT_b).$$

**Fair unipolar NRZ:** $a_k\in\{0,A\}$, $\mu_a=A/2$, $\sigma_a^2=A^2/4$, hence

$$S_{unipolar}(f)=\frac{A^2T_b}{4}\operatorname{sinc}^2(fT_b)+\frac{A^2}{4}\delta(f).$$

The delta represents nonzero mean. Polar NRZ lacks that DC impulse for fair data but still has a nonzero **continuous PSD limit near DC**, $A^2T_b$. Removing a DC impulse is not the same as creating a low-frequency spectral notch or guaranteeing charge balance for every sequence. RZ with a nonzero periodic mean can also have clock-harmonic spectral lines; shortening its pulses does not remove their mean area.

For IEEE Manchester, choose the unit pulse $g(t)=-1$ on $[0,T_b/2)$ and $+1$ on $[T_b/2,T_b)$, and coefficients $a_k=A(2b_k-1)$. Splitting into two half pulses gives

$$\begin{aligned}
G(f)&=\frac{T_b}{2}\operatorname{sinc}(fT_b/2)e^{-j\pi fT_b/2}\bigl(-1+e^{-j\pi fT_b}\bigr),\\
|G(f)|^2&=T_b^2\operatorname{sinc}^2(fT_b/2)\sin^2(\pi fT_b/2).
\end{aligned}$$

With independent fair bits, mean coefficient is zero and variance is $A^2$, so

$$S_{Manchester}(f)=A^2T_b\operatorname{sinc}^2(fT_b/2)\sin^2(\pi fT_b/2).$$

This vanishes at DC and has first positive non-DC null at $2/T_b=2R_b$. For fair independent source bits, full-bit AMI marks have $R_a[0]=A^2/2$, $R_a[1]=R_a[-1]=-A^2/4$, and all larger-lag correlations zero. Adjacent marks contribute opposite signs with probability $1/4$; for larger separations the random intervening parity averages their sign product to zero. Thus the symbol-correlation spectrum is $A^2(1-\cos(2\pi fT_b))/2=A^2\sin^2(\pi fT_b)$ and

$$S_{AMI}(f)=A^2T_b\operatorname{sinc}^2(fT_b)\sin^2(\pi fT_b).$$

This AMI formula uses full-bit pulses and a stationary initial-sign distribution; an actual RZ pulse mask replaces the pulse factor. A deterministic finite all-zero record is not the fair random process assumed by these formulas.

**First-null example:** ideal full-bit fair polar NRZ at 1 Mbit/s has first positive null $f=1/T_b=1$ MHz. Its main lobe spans $-1$ to $+1$ MHz, or **2 MHz null-to-null**. Calling either number “the bandwidth” without a convention is ambiguous. For 5 Mbit/s the corresponding figures are 5 MHz one-sided and 10 MHz null-to-null.

**Occupied bandwidth** instead encloses a stated fraction of total power, e.g. a two-sided symmetric $[-B_{99},B_{99}]$ containing 99%, or follows a specified regulatory mask. It is not equal by definition to first-null bandwidth. Rectangular sidelobes contain power beyond the first null, and a mean's DC impulse must be included or explicitly removed when computing fractions. Real links shape pulses and specify channel loss, masks, rise time, jitter, ISI, and error performance. The theoretical binary zero-ISI Nyquist lower limit $R_b/2$ for ideal baseband signaling is a different criterion; its pulse shapes are not full-bit rectangles. [Fourier bin spacing and leakage](#mf4-dtft-dft-fft-bins-and-leakage) explain why a finite plotted spectrum is neither an exact ensemble PSD nor an infinite-resolution measurement.

### 10.13 Modern Engineering Connections and FPGA Architecture

| Context | Connection to line coding | Qualification |
|---|---|---|
| Traditional PCM telephony | Companded source words become framed serial bits and then physical line pulses | G.711 source coding, G.704 framing, and G.703 electrical interfaces solve different problems |
| T-carrier / E-carrier | T1 commonly uses AMI/B8ZS; E1 commonly uses HDB3 | DS1 remains 1.544 Mbit/s and E1 2.048 Mbit/s; substitutions replace bits in place, adding no cells |
| 10BASE-T Ethernet | Manchester provides data-dependent direction and mandatory mid-bit transitions at 10 Mbit/s | Other Ethernet PHYs use other schemes; do not generalize Manchester to all Ethernet |
| High-speed serial links | CDR, equalization, run-length/disparity control, and training operate together | Physical jitter/loss budgets matter even when encoding rules are correct |
| PAM-4 | Four physical levels carry two mapped bits per symbol | Mapping, scrambling/block coding, FEC, and pulse shaping remain separate design choices |
| FPGA transceivers | Serializer, driver, receiver equalization and CDR connect parallel logic to a serial channel | Fabric-level clock-domain crossings and data-valid alignment still require explicit design |
| AC-coupled paths | Reduced low-frequency imbalance limits baseline wander and allows transformer/capacitor coupling | Random-data zero mean alone is weaker than bounded running disparity |
| Scrambling and block coding | Scramblers randomize structure; constrained block codes can bound disparity and runs | Statistical properties and deterministic guarantees must not be confused |

[DS1/E1 rate derivations](#63-t1ds1-rate-derivation) already account for framing. HDB3/B8ZS do not change those line rates, unlike an 8b/10b mapping that expands eight input bits to ten transmitted bits. An 8b/10b encoder selects representations using running disparity, providing bounded imbalance and run constraints; some code groups are reserved for control/alignment. A polynomial scrambler is reversible pattern whitening rather than encryption or error correction, and generally gives statistical rather than arbitrary-data DC/run guarantees. Schemes such as scrambled 64b/66b reduce block overhead but are not equivalent to 8b/10b's bounded disparity. See [NI's serial-link explanation](https://www.ni.com/en/shop/electronic-test-instrumentation/digital-instruments/high-speed-serial-explained.html) and [AMD's running-disparity documentation](https://docs.amd.com/r/en-US/am002-versal-gty-transceivers/Running-Disparity).

```mermaid
flowchart LR
    W[Parallel PCM or packet words] --> FIFO[Input FIFO and clock-domain crossing]
    FIFO --> FRAME[Framer and optional FEC or scrambler]
    FRAME --> CODE[Selected line or block encoder]
    CODE --> SER[Serializer and aligned transmit clock]
    SER --> DRV[Electrical driver or optical interface]
    DRV --> LINK[Physical channel]
    REF[Reference clock and PLL] --> SER
    LINK --> RX[Equalizer and CDR in receiver]
    RX --> DES[Deserializer decode and frame alignment]
    DES --> RFIFO[Receive FIFO and destination clock domain]
```

This is a conceptual transmitter/receiver architecture, not a universal FPGA transceiver block order. Device IP and protocols can locate scrambling, FEC, mapping, and gearboxes differently. A stateful encoder updates its polarity or disparity only when a bit is accepted; valid gaps on a parallel bus must not silently reset the serial coding state. Manchester generation needs half-bit timing; registering the output avoids glitches from an uncontrolled combinational data/clock XOR. A decoder needs the recovered timing and code state, not just a combinational truth table. [AMD RX CDR documentation](https://docs.amd.com/r/en-US/am002-versal-gty-transceivers/RX-CDR) gives a concrete transceiver recovery example. For enabled delay registers and finite-width arithmetic, see [MF.11](#mf11-from-delay-equations-to-synthesizable-fpga-logic).

### 10.14 Comparison and MATLAB Laboratory

| Code | States and information rule | DC / low-frequency behavior | Timing weakness or strength | Ideal rectangular bandwidth cue |
|---|---|---|---|---|
| Unipolar NRZ | 0 or +A, absolute level | Positive mean when ones occur | Both constant runs lack edges | Full-bit pulse null at $R_b$ |
| Polar NRZ-L | −A or +A, absolute level | Fair-data zero mean; no guaranteed running balance | Both constant runs lack edges | Fair-data first PSD null at $R_b$ |
| NRZ-I | Two levels, toggle on 1 here | No arbitrary-data DC guarantee | Long zeros fail; ones give edges | Full-bit pulse envelope, data/state-dependent spectrum |
| Unipolar RZ | Positive pulse for 1, no pulse for 0 | Positive mean | Long zeros fail | Half-duty pulse null at $2R_b$ |
| Polar RZ | Signed pulse then zero | Fair-data mean zero; not per-bit balanced | Every bit has pulse edges | Half-duty pulse null at $2R_b$ |
| AMI | Zero or alternating signed marks | Bounded ordinary mark imbalance | Long zeros fail | Low-frequency notch; pulse mask affects envelope |
| HDB3 | AMI plus parity-controlled four-zero substitutions | Alternating violation polarity suppresses DC buildup | At most three zero line symbols | Stateful code and physical pulse mask determine PSD |
| B8ZS | AMI plus balanced eight-zero substitutions | Zero-area substitution blocks preserve AMI balance | At most seven zero line symbols | Stateful code and physical pulse mask determine PSD |
| Manchester | Opposite half-levels; midpoint direction gives data | Zero area in every ideal bit | Mandatory mid-bit transitions | Fair-data first positive non-DC null at $2R_b$ |
| Differential Manchester | Mandatory midpoint; start transition gives 0 here | Zero area in every ideal bit | Mandatory midpoint; inversion-tolerant transition decoding | Half-bit structure; state/data correlation matters |

Run [communication_examples/line_coding_demo.m](communication_examples/line_coding_demo.m) from the project root:

```matlab
run('communication_examples/line_coding_demo.m')
```

The educational base-MATLAB script implements the eight plotted mappings: unipolar NRZ, polar NRZ-L, NRZ-I, unipolar and polar half-duty RZ, AMI, Manchester, and differential Manchester. It prints and asserts the `10110010` vectors, decodes supported representations, checks polarity-invariant differential decisions, and plots mixed data plus long zero and one runs. HDB3/B8ZS are developed with independently checked state traces above; they are not implemented in this MATLAB demo.

A separate spectral comparison uses a fixed-seed fair pseudorandom source, unit peak voltage, 1 Mbit/s, 64 display samples/bit, rectangular pulses, a stated finite record, and segment-averaged periodograms. It shows raw mean/DC behavior separately from **mean-removed** spectra and compares selected results with the continuous-time ideal formulas. Removing the mean deliberately removes DC information; it is not evidence that a unipolar code is intrinsically DC-free. Finite waveform sampling imposes its own Nyquist limit, and no analog pulse mask or channel is simulated.

The plotted spectra depend on the actual bit sequence, encoder initialization, observation length, window, sample rate, and normalization. Averaging reduces variance but does not create an exact PSD; periodic test patterns produce spectral lines rather than the smooth random-data formulas. The script applies equal peak amplitudes, not equal average power; those are different comparisons. Assertions validate mappings and bookkeeping, not a clock-recovery circuit, BER, standard compliance, or analog waveform performance. Actual execution/rendering status is recorded in the update log.

### 10.15 Exam Questions with Worked Answers

1. **Encode `10110010` as unipolar NRZ at 5 V.** Replace each 1 by 5 V and each 0 by 0 V: `[5,0,5,5,0,0,5,0]`. Four 5 V cells give average $(4\times5)/8=2.5$ V. Its squared-voltage average is $(4\times25)/8=12.5$ V², so rms is $\sqrt{12.5}=3.5355$ V.

2. **Encode the same sequence as polar NRZ-L.** With $1\to+1$ V and $0\to-1$ V, output is `[+1,-1,+1,+1,-1,-1,+1,-1]`. Four of each polarity give mean zero for this record. A source of all ones would instead give constant +1 V, showing why fair-data averaging is not guaranteed DC balance.

3. **Encode and decode NRZ-I.** Start at −1 V; toggle for 1. Output is `[+1,+1,-1,+1,+1,+1,-1,-1]`. Comparing each value with the preceding value, including the initial −1, gives transitions `[1,0,1,1,0,0,1,0]`. Its finite average is $2/8=0.25$ V.

4. **What are the bit times at 1 and 5 Mbit/s?** $T_b=1/R_b$ gives 1 μs and 0.2 μs. Half-bit encoding must generate intervals of 0.5 μs and 0.1 μs respectively. Increasing rate by five reduces all these durations by five.

5. **Find expected unipolar average for fair bits.** $E[a]=0(1/2)+A(1/2)=A/2$. At $A=5$ V this is 2.5 V for full-bit NRZ. Half-duty unipolar RZ has half the area and hence 1.25 V. Equal bit probability alone says nothing about a particular short record's exact count.

6. **Encode `10110010` with AMI.** Initialize preceding nonzero sign to −. Marks alternate $+,-,+,-$ and zeros do not change the state: `[+1,0,-1,+1,0,0,-1,0]`. There is no violation. Sixteen consecutive source zeros produce no AMI pulses and threaten timing recovery.

7. **Apply both HDB3 branches.** Starting from last sign + and odd count 1, `0000` becomes `000+`; V repeats the preceding sign. Starting from last sign + and even count 2, it becomes `-00-`; B is opposite the preceding sign, while V repeats B. Reset the mark count to zero after either block. Both encode four **zeros**, not a source mark at B or V.

8. **Trace two HDB3 all-zero startup blocks.** With $p=-,c=0$, the first four zeros use even-parity `B00V`, yielding `+00+` and new $p=+$. Count stays zero; the next four yield `-00-`. The V signs alternate $+,-$. Assuming initial substitution must be `000V` would contradict this stated startup.

9. **Decode a B8ZS block after a positive mark.** Received `0 0 0 + - 0 - +` has a same-sign violation at slot 4 and another at slot 7 relative to slot 5. It exactly matches `000VB0VB`; restore `00000000`. Final nonzero sign is +, so a following ordinary mark must be −. Replacing the block with nonzero payload bits would corrupt four positions.

10. **Manchester-encode the requested data.** IEEE mapping $1\to-+$ and $0\to+-$ gives `-+ +- -+ -+ +- +- -+ +-`. Each pair has equal positive/negative area and a midpoint edge. Ordinary Manchester is sensitive to global sign inversion unless its convention is corrected.

11. **Encode differential Manchester and invert it.** With prior final level +, use start-edge for 0 and none for 1: `+- +- -+ +- +- +- -+ -+`. Negating every half-level and the initial reference preserves all start-edge and midpoint tests, so the same bits decode. Without the initial reference, the first start-edge test is not defined.

12. **Calculate polar-NRZ first-null bandwidth at 1 Mbit/s.** Full-bit rectangular $P(f)$ is proportional to $\operatorname{sinc}(fT_b)$. Its first positive zero occurs when $fT_b=1$, hence 1 MHz. The full main-lobe span from −1 to +1 MHz is 2 MHz. Neither figure by itself specifies 99% occupied bandwidth or an ISI-free practical channel.

13. **Does zero mean imply no low-frequency energy?** No. Fair polar NRZ has no DC delta but continuous PSD $A^2T_b\operatorname{sinc}^2(fT_b)$ approaches $A^2T_b$ at DC. Manchester's pulse area is zero, producing an actual DC notch. A single DC-bin value in a mean-removed finite FFT cannot establish either property for arbitrary data.

14. **Estimate drift during missing transitions.** At fractional clock error $10^{-4}$ and $N=5000$, accumulated timing slip is approximately $5000\times10^{-4}=0.5$ bit. At 1 Mbit/s that is 0.5 μs. Transition constraints assist timing tracking, but lock, jitter tolerance, and holdover still depend on the receiver.

15. **Does HDB3 or B8ZS expand the line bit count?** No: four zeros become four line symbols or eight zeros become eight. A DS1 remains 1.544 Mbit/s. In contrast, an 8b/10b code needs ten line bits per eight input bits, giving $10/8=1.25$ times input rate before other overhead.

### 10.16 Concise Equation Sheet and Common Misconceptions

| Quantity | Equation or rule | Qualification |
|---|---|---|
| Bit duration | $T_b=1/R_b$ | Uniform line-bit timing |
| Finite full-cell mean | $\overline v=N_b^{-1}\sum_k a_k$ | Equal cell durations and complete cells |
| Full-bit unipolar mean | $pA$ | $p=P(1)$, stationary time/ensemble interpretation stated |
| Polar NRZ-L mean | $(2p-1)A$ | Zero at $p=1/2$; not an arbitrary-data balance guarantee |
| RZ mean | Multiply matching NRZ mean by $\alpha$ | Fixed duty $\alpha$, zero remainder |
| Rectangular pulse transform | $P(f)=T_p\operatorname{sinc}(fT_p)e^{-j\pi fT_p}$ | Unit height on $[0,T_p)$ |
| First positive pulse null | $f_{null}=1/T_p$ | Nonzero null; ideal rectangle |
| Full-bit polar fair-data PSD | $A^2T_b\operatorname{sinc}^2(fT_b)$ | Independent equal-probability signs |
| Full-bit unipolar fair-data PSD | $(A^2T_b/4)\operatorname{sinc}^2(fT_b)+(A^2/4)\delta(f)$ | Include DC impulse |
| Manchester fair-data PSD | $A^2T_b\operatorname{sinc}^2(fT_b/2)\sin^2(\pi fT_b/2)$ | Independent fair bits, symmetric half levels |
| NRZ-I level update | $\ell_k=\ell_{k-1}(-1)^{b_k}$ | Toggle on 1 convention |
| HDB3 four-zero rule | Odd marks: `000V`; even marks: `B00V` | Reset mark count after V; track last nonzero sign |
| B8ZS eight-zero rule | $[0,0,0,p,-p,0,-p,p]$ | $p$ is preceding nonzero sign |
| Missing-edge timing drift | $\lvert\Delta t_N\rvert\approx N\lvert\epsilon\rvert T_b$ | Small frequency error, initially aligned free-running model |

| Misconception | Correction |
|---|---|
| Binary data require exactly two physical voltage levels | Codes can use three levels or four-level digital PAM; constraints determine information rate |
| Voltage level and transition are interchangeable | NRZ-L uses level; NRZ-I uses change relative to stored state |
| NRZ-I always toggles on 1 | This chapter declares that rule; some protocols toggle on 0 |
| Polar NRZ is always DC-free | Only fair-data mean is zero; arbitrary long constant runs remain possible |
| Returning to zero guarantees DC balance | Unipolar RZ still has positive pulse area; polar RZ needs data balance for zero mean |
| AMI zero runs provide timing | Zero data suppresses pulses; substitution codes solve that weakness |
| Every bipolar violation is an error | HDB3/B8ZS deliberately introduce specific polarity-aware violations |
| B and V in a substitution mean payload ones | They replace source zeros and must be removed by the decoder |
| HDB3 chooses by total message ones | Count ordinary marks since the last substitution V, with explicit startup |
| Manchester has only one transition per bit | Midpoint is mandatory; a boundary edge can also occur |
| Differential Manchester needs no synchronization | It tolerates global inversion under the stated reference but still needs timing and framing |
| No DC impulse means no baseline wander | Low-frequency random variation and long runs can still matter |
| First-null bandwidth equals occupied bandwidth | They use different definitions; rectangular sidelobes extend beyond the first null |
| Scrambling is encryption or error correction | It is reversible bit-pattern transformation; those are separate functions |
| A clean waveform plot proves a CDR works | The demo has ideal timing and does not simulate acquisition, jitter, or decisions in noise |

### 10.17 One-Page Revision Summary

**Purpose:** line coding turns serial bits into a constrained physical baseband waveform. Source coding (PCM/DPCM), framing, line coding, scrambling, carrier modulation, and FEC address different tasks and may appear in the same chain. Start each solution by stating voltage mapping, initial state, bit order, pulse duration, and where transitions are tested.

**Timing:** $T_b=1/R_b$; 1 Mbit/s gives 1 μs and 5 Mbit/s gives 200 ns. NRZ-L cannot provide edges on either long constant run. Toggle-on-1 NRZ-I fails on long zeros. AMI and unipolar RZ fail on long zeros. Polar RZ provides bit pulses but is not per-bit charge-balanced. Manchester and differential Manchester guarantee midpoint transitions. Clock recovery estimates phase/frequency; frame synchronization locates groups of bits. Neither is automatic merely because some edges are present.

**Coding rules:** unipolar NRZ uses 0/+A; polar NRZ-L uses −A/+A; NRZ-I toggles for 1 here. AMI alternates signed data marks and sends zero for a space. HDB3 replaces four zeros: odd mark count since last V → `000V`, even → `B00V`; B alternates normally, V repeats the preceding pulse sign, then reset the count. B8ZS replaces eight zeros by `000VB0VB`, with signed form `[0,0,0,p,-p,0,-p,p]`. Buffer substitution patterns while decoding; restore their B/V pulses to source zeros.

**Manchester conventions:** IEEE 1 is low-to-high and 0 high-to-low at mid-bit. Differential Manchester here always changes at midpoint, with a start transition for 0 and no start transition for 1. Global inversion preserves differential transition decisions if the initial reference also inverts. Known timing and reference/preamble remain necessary.

**DC and spectra:** compute mean by pulse area over time. Fair full-bit unipolar has mean $A/2$ and a DC PSD impulse; fair polar NRZ has zero mean but nonzero low-frequency continuous PSD. AMI constrains mark imbalance; HDB3 alternates violation polarity; B8ZS substitution blocks have zero area; ideal Manchester balances every bit. A rectangle of duration $T_p$ gives a sinc transform and first positive null $1/T_p$. Full-bit fair polar NRZ has a positive null at $R_b$ and main-lobe span $2R_b$; fair Manchester's first non-DC positive null is $2R_b$. These are ideal null metrics, not occupied-bandwidth definitions or practical channel guarantees.

**Hardware and revision tests:** check `10110010`, long zeros, long ones, alternating data, resets, and polarity inversion. A real driver/channel/receiver adds rise time, filtering, reflections, jitter, noise, baseline wander, and ISI. Modern high-speed links combine constrained or scrambled codes, equalization, CDR, and often PAM-4/FEC. The next detailed topics are pulse shaping, ISI, the Nyquist pulse criterion, and eye diagrams; the [Fourier foundations](#mf4-dtft-dft-fft-bins-and-leakage) and [PAM-4 lesson](#93-pam-4-and-high-speed-digital-signaling) supply prerequisites.

## Key Equation Reference

| Concept | Equation | Essential qualification |
|---|---|---|
| Dedicated pair connections | $N(N-1)/2$ | $N$ users, one undirected pair per link |
| Sampling interval | $T_s=1/F_s$ | Uniform sampling |
| Low-pass sampling | $F_s>2B$ | Bandlimited input, strict margin for boundary and real filters |
| Sampled spectrum | $X_s(f)=F_s\sum_kX(f-kF_s)$ | Impulse-sampling convention |
| Sinc recovery | $x(t)=\sum_nx[n]\operatorname{sinc}(t/T_s-n)$ | Ideal bandlimited model, infinite sum |
| Cosine alias | $f_a=\lvert((f+F_s/2)\bmod F_s)-F_s/2\rvert$ | Phase/sign require attention |
| Oversampling ratio | $\mathrm{OSR}=F_s/(2B)$ | State whether rate is modulator or output rate |
| Uniform LSB | $\Delta=V_{FS}/2^N$ | Specified span and bin convention |
| Fixed-length bits | $N=\lceil\log_2M\rceil$ | Exactly $\log_2M$ for power-of-two $M$ |
| PCM payload rate | $R_b=F_sN$ | Single channel, excludes overhead |
| Centered error variance | $\sigma_q^2=\Delta^2/12$ | Uniform nonoverloaded error model |
| Ideal sine SQNR | $6.0206N+1.7609$ dB | Full-scale sine and centered-error assumptions |
| Jitter-limited SNR | $-20\log_{10}(2\pi f_{in}\sigma_t)$ | Small, random, independent timing error |
| ENOB | $(\mathrm{SINAD}-1.76)/6.02$ | Conventional near-full-scale sine benchmark |
| DS0 | $8000\times8=64$ kbit/s | Codec/channel payload |
| T1/DS1 | $(24\times8+1)8000=1.544$ Mbit/s | Line rate |
| E1 | $32\times8\times8000=2.048$ Mbit/s | Line rate |

## References and Further Reading

Standards are normative for bit mappings and framing. Textbooks and manufacturer tutorials support theory and circuit intuition; they do not replace a particular converter's data sheet. No specific hardware measurements are claimed in these notes.

1. [ITU-T G.711 — Pulse code modulation of voice frequencies](https://www.itu.int/rec/T-REC-G.711/en): normative companded PCM mapping and coding details.
2. [ITU-T G.704 — Synchronous frame structures](https://www.itu.int/rec/T-REC-G.704/en): framing at 1544 and 2048 kbit/s and other hierarchical levels.
3. [ITU-T G.726 — ADPCM](https://www.itu.int/rec/T-REC-G.726/en): 16/24/32/40 kbit/s predictive speech coding modes.
4. [Analog Devices tutorial directory](https://developer.analog.com/docs/system-level/university/courses/tutorials/): primary manufacturer material, including MT-002 sampling, MT-020 flash and MT-021 SAR architectures, MT-022/023 sigma-delta, and MT-090 sample-and-hold.
5. [Walt Kester, MT-001 — Ideal ADC SNR and quantization noise](https://www.analog.com/media/en/training-seminars/tutorials/MT-001.pdf).
6. [Walt Kester, MT-022 — Sigma-delta ADC basics](https://www.analog.com/media/en/training-seminars/tutorials/MT-022.pdf).
7. [Bell Labs, *Telephony by Pulse Code Modulation* (1947)](https://www.nokia.com/bell-labs/publications-and-media/publications/telephony-by-pulse-code-modulation/): primary historical context.
8. [Claude Shannon, *A Mathematical Theory of Communication* (1948)](https://www.nokia.com/bell-labs/publications-and-media/publications/a-mathematical-theory-of-communication/): foundational information theory; distinguish from the 1949 sampling exposition.
9. Claude Shannon, *Communication in the Presence of Noise*, Proceedings of the IRE, 1949: classic sampling and noise treatment.
10. A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*: discrete-time spectra, sampling, filtering, and quantization.
11. Simon Haykin and Michael Moher, *Communication Systems*: analog/digital communication and PCM foundations.
12. John G. Proakis and Masoud Salehi, *Digital Communications*: detection, noise, and digital transmission.
13. Robert Schreier and Gabor C. Temes, *Understanding Delta-Sigma Data Converters*: advanced loop analysis and implementation.
14. [MathWorks `lloyds` documentation](https://www.mathworks.com/help/comm/ref/lloyds.html): quantizer partition/codebook optimization and stopping criteria.
15. [PyTorch quantization-aware training explanation](https://pytorch.org/blog/quantization-aware-training/): fake quantization during training.
16. [NVIDIA TensorRT quantized types](https://docs.nvidia.com/deeplearning/tensorrt/latest/inference-library/work-with-quantized-types.html): integer mappings, scaling, and implementation-specific precision support.

## Topics Pending Detailed Study

“Foundational coverage” means a useful introduction exists, not that a later detailed study has been completed. Change completion status only when explicitly requested by the student.

| Topic | Current status | Proposed detailed expansion |
|---|---|---|
| Companding MATLAB laboratory | Idealized eight-bit comparison added in Lesson 1.7; MATLAB batch exited 1 without output; Python arithmetic checked | Run waveforms/error/SQNR plots; compare with standard reference separately |
| G.711 bit-exact μ-law/A-law encoding | Foundational coverage; pending detailed study | Segment tables, sign conventions, inversion, zero codes, verified vectors |
| DPCM and predictor design | Lesson 1.8 derivations and educational lab added; advanced study pending | Reconstructed-regressor design, stability, coefficient regularization, lossy-channel recovery |
| Delta modulation and adaptive delta modulation | Lesson 1.8 staircase, slope and adaptive-step analysis added; further lab pending | ADM simulation, adaptation sweeps, filtered distortion measurements, channel errors |
| G.726 ADPCM | Lesson 1.8 architecture and rate calculations added; bit-exact study pending | Normative predictor/scale updates, fixed-point arithmetic, packing and reference test vectors |
| Predictive coding MATLAB laboratory | Educational PCM/DPCM/DM script added; execution status in update log | Speech inputs, bandwidth-matched output filtering, rate–distortion curves, reset/error experiments |
| Speech production and predictive speech coding | Foundational coverage; pending detailed study | LPC derivation, excitation models, coding quality and delay |
| Higher-order sigma-delta design | Overview; pending advanced study | Stability, overload, NTF synthesis, MASH, DAC mismatch and element matching |
| Nonuniform and event-driven recovery | Overview; pending advanced study | Density conditions, timestamp quantization, reconstruction algorithms |
| Lloyd–Max implementation | Both optimality conditions expanded; pending numerical lab | Distribution-specific iterations and convergence comparisons |
| Quantization MATLAB laboratory | 8/12-bit script added; MATLAB execution unverified (Section 5.11) | Extend to dither, overload sweeps, and finite-record spectral effects |
| Neural-network quantization | INT8/INT4 and QAT introduction; pending detailed study | Calibration, per-channel/block scales, accuracy evaluation, and bit-accurate deployment |
| ADC verification laboratory | Pending practical study | Coherent FFT setup, code-density tests, uncertainty and calibration |
| FPGA fixed-point implementation | Arithmetic, FFT/FIR scaling and pipeline expanded; pending HDL implementation | Verilog quantizers, saturation, rounding, and bit-accurate testbench |
| Anti-alias and reconstruction filter design | Principles covered; pending design lab | Order selection, ripple, attenuation budget, op-amp limitations |
| Line coding | Lesson 1.10 coverage and educational lab added; advanced study pending | Measured channel response, block-code implementation, disparity verification and code-error handling |
| Clock recovery | Lesson 1.10 principles and holdover example added; implementation pending | Timing error detectors, PLL/CDR loop design, acquisition, jitter tolerance and frame synchronization |
| Pulse modulation and PDM conversion laboratory | Lesson 1.9 educational script added; practical study pending | Measured ripple, alias-noise budgets, verified decimation filters and fixed-point CIC implementation |
| Pulse shaping | Pending detailed lesson | Raised-cosine/root-raised-cosine filters, roll-off, matched filtering and implementation |
| Intersymbol interference (ISI) | Pending detailed lesson | Channel impulse response, symbol-spaced interference, equalization and timing |
| Nyquist pulse criterion | Pending detailed lesson | Zero-ISI time/frequency conditions, symbol rate, excess bandwidth and practical truncation |
| Eye diagrams | Pending detailed lesson | Eye opening, sampling phase, jitter, noise, ISI and receiver measurements |
| PCM/TDM framing implementation | Rate arithmetic covered; pending protocol lab | Slot timing, frame synchronization, signaling and line coding |

## Documentation Maintenance Workflow

For future changes, read this document first, locate the appropriate chapter, and edit it incrementally. Keep useful material and resolve contradictions rather than duplicating explanations. Define conventions, assumptions, units, and signal ranges before adding calculations. Recompute worked examples when their assumptions change. Update navigation when headings change, record the update below, and keep pending-study status consistent with explicit student instructions. Modify unrelated project files only when separately authorized.

Codex instructions in [AGENTS.md](AGENTS.md) and project instructions in [CLAUDE.md](CLAUDE.md) guide maintenance. The CLAUDE.md instructions apply to Claude Code sessions operating in this directory. They do not make future ChatGPT conversations automatically visible to Claude Code. To continue elsewhere, point the assistant at this repository and describe the requested addition; it must actually edit the files before reporting success.

## Documentation Update Log

| Date | Topic added or modified | Description |
|---|---|---|
| 2026-11-07 | Initial communication-systems knowledge base | Added eight chapters, mathematical derivations, physical ADC operation, sampling and quantization examples, SAR bit trials, MATLAB snippets, Mermaid architectures, telephony rates, references, and a pending-study tracker. Added persistent project maintenance instructions in CLAUDE.md. |

| 2026-11-07 | Quantization lesson expansion | Expanded Chapter 5 in place with ADC resolution examples, explicit error-sign convention, SQNR comparisons, quantizer diagrams, Lloyd–Max derivations, dither, distortion, fixed-point/FFT/FIR precision, and INT8/INT4/QAT connections. Linked existing companding equations; added experiments/quantization_demo.m and Codex AGENTS.md; updated navigation and pending-study entries. MATLAB batch startup failed; no successful MATLAB simulation claimed. |

| 2026-11-07 | Lesson 1.7 — Companding and Speech Coding | Expanded existing Chapter 7 with quiet-speech SQNR and local-step derivations, μ-law/A-law examples, segmented versus bit-exact G.711, rate and processing comparisons, predictive residuals, applications, four conceptual Mermaid paths, and revision tables. Added experiments/companding_demo.m; updated navigation and retained DPCM/delta modulation/ADPCM as pending detailed studies. Python independently checked numerical examples and finite-record SQNR (9.3412/34.0351 dB at 0.01 peak; 24.0385/37.6771 dB at 0.05 peak, uniform/μ-law). MATLAB batch exited 1 with no MATLAB output; MATLAB execution, plots, and Mermaid rendering unverified. |

| 2026-11-08 | Lesson 1.8 — DPCM, Delta Modulation and ADPCM | Expanded Sections 7.4–7.6 with autocorrelation, normalized correlation, first/higher-order prediction and Wiener–Hopf derivations, closed-loop residual coding and worked sequence, DM staircase/slope/granular analysis, ADM step control, ADPCM adaptation and G.726 rates. Added architecture diagrams, Section 7.10 comparison/applications, navigation, pending-study refinements, and experiments/predictive_coding_demo.m. Python checked examples, simulation arithmetic, decoder synchronization, and zero DPCM residual overloads for the selected sine; checked preservation, local links, 112 anchors, fences and diagram brackets. MATLAB batch exited 1 without MATLAB output; MATLAB execution, plots, and Mermaid rendering unverified. No standard codec conformance or hardware tests performed. |

| 2026-11-08 | Lesson 1.9 — Pulse Modulation | Added Chapter 9 with analog/digital classification, PAM and PAM-4, comparator/timer PWM, PPM and optical timing, PCM/G.711 links, sigma-delta PDM and MEMS architecture, filtering/decimation and CIC derivations, nine Mermaid diagrams, numerical examples and comparison. Added experiments/pulse_modulation_demo.m; updated navigation and pending line coding/clock recovery topics. Python verified numerical examples, bounded-state PDM density (0.6000), independent FIR/decimation arithmetic (aligned sine RMS error 0.00119386), and CIC integrator/comb equivalence and 20 kHz droop (−7.917874 dB). Checked exact preservation of prior README content, 107 heading anchors, 140 internal links, local file links, TOC additions, fences, and nine new diagram structures. MATLAB batch exited 1 with no output; MATLAB execution/plots and Mermaid rendering remain unverified. No hardware or standards-conformance tests performed. |

| 2026-11-08 | Mathematical Foundations for Digital Communication and DSP | Added a dedicated chapter before Sampling Theory without renumbering existing chapters: complex geometry, phasors, Fourier series/CTFT/DTFT/DFT/FFT, leakage, Z-transform/ROC/delay/initial conditions, FIR/IIR/accumulator derivations, sigma-delta/CIC and hardware connections, notation and formula sheets, misconceptions, and 16 solved problems. Added requested communication_examples/dsp_mathematical_foundations.m and synthesizable communication_examples/dsp_foundations_hw.v; updated TOC and cross-references. Python checked worked examples, DFT/FFT normalization/leakage, delay/ROC/initial-condition identities, FIR/IIR responses, and NTF/CIC algebra. Verified exact preservation of existing README content and pre-existing file hashes, 123 anchors, 175 internal links, TOC, local paths, math delimiters and four diagram structures. Icarus Verilog passed 513 transactions across the three modules (reset, valid gaps, extrema, rounding and wrap); Yosys synthesized all three and reported zero check problems. Verilator lint passed with file-name/multiple-top and intentionally unused redundant sign-bit diagnostics suppressed. MATLAB batch exited 1 without output; MATLAB simulations/plots, optional zplane and Mermaid rendering remain unverified. No hardware timing tests performed. |

| 2026-11-08 | Lesson 1.10 — Line Coding and Clock Recovery | Added Chapter 10 with physical line coding, explicit NRZ/RZ/AMI/Manchester conventions, HDB3 and B8ZS state traces, timing recovery, DC/PSD/rectangular-pulse bandwidth derivations, modern links, eight architecture diagrams, comparisons, 15 worked exam questions, equation sheet, misconceptions and one-page revision. Added communication_examples/line_coding_demo.m; updated TOC, lesson navigation, cross-references and pending pulse shaping/ISI/Nyquist/eye-diagram topics without marking advanced study complete. Independent Python parity-based encodings matched all eight MATLAB example vectors and their means; basic decoder/inversion checks exhausted binary lengths 1–10. Independent look-ahead and retrospective HDB3/B8ZS encoders agreed and round-tripped through separate decoders on 16382 cases (all binary lengths 0–12 with both initial polarities), plus initial-parity, long-run and random tests. Checked substitution trace vectors, zero-run bounds, rectangular/Manchester Fourier identities, PSD areas, finite-periodogram Parseval normalization, bit times, averages and timing drift. Verified existing-content preservation, pre-existing file hashes, 142 unique anchors, 206 internal links, local paths, TOC additions, eight Mermaid structures, table columns, math braces, fences and whitespace. MATLAB batch exited 1 with no output; MATLAB simulation/plots, Mermaid rendering and mathematical typesetting remain unverified. No CDR, channel, BER or physical-interface conformance simulation performed. |
