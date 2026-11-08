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
- [Chapter 2 — Audio Signals and Analog Transmission](#chapter-2--audio-signals-and-analog-transmission)
  - [2.1 Acoustic Pressure, Frequency, Amplitude, and Phase](#21-acoustic-pressure-frequency-amplitude-and-phase)
  - [2.2 Microphones: Converting Motion to Electricity](#22-microphones-converting-motion-to-electricity)
  - [2.3 Voltage, Current, and Transmission Lines](#23-voltage-current-and-transmission-lines)
  - [2.4 Noise, Distortion, SNR, and Decibels](#24-noise-distortion-snr-and-decibels)
  - [2.5 Why Traditional Telephone Speech Uses About 300–3400 Hz](#25-why-traditional-telephone-speech-uses-about-3003400-hz)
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
| Line coding | Pending detailed study | NRZ, Manchester, block coding, scrambling, spectra, DC balance and transition density |
| Clock recovery | Pending detailed study | Timing error detectors, PLL/CDR loops, jitter, acquisition and PPM slot/frame synchronization |
| Pulse modulation and PDM conversion laboratory | Lesson 1.9 educational script added; practical study pending | Measured ripple, alias-noise budgets, verified decimation filters and fixed-point CIC implementation |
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
