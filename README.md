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
  - [Lesson 1.11 — Pulse Shaping and ISI](#lesson-111--pulse-shaping-and-isi)
  - [Lesson 1.12 — Digital Modulation Study Path](#lesson-112--digital-modulation-study-path)
  - [Lesson 1.13 — Error-Control Study Path](#lesson-113--error-control-study-path)
  - [Lesson 1.14 — Multiplexing Study Path](#lesson-114--multiplexing-study-path)
  - [Lesson 1.15 — Multiple-Access Study Path](#lesson-115--multiple-access-study-path)
  - [Lesson 1.16 — OFDM Study Path](#lesson-116--ofdm-study-path)
  - [Lesson 1.17 — Digital Telephony Study Path](#lesson-117--digital-telephony-study-path)
  - [Lesson 1.18 — Packet Networks Study Path](#lesson-118--packet-networks-study-path)
  - [Lesson 1.21 — Converter Performance Study Path](#lesson-121--converter-performance-study-path)
  - [Lesson 1.23 — Audio DSP Study Path](#lesson-123--audio-dsp-study-path)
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
- [Lesson 1.11 — Pulse Shaping, Inter-Symbol Interference, Nyquist Criterion and Eye Diagrams](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams)
  - [11.1 Physical Pulses, Bandwidth, and Symbol Rate](#111-physical-pulses-bandwidth-and-symbol-rate)
  - [11.2 Linear Pulse Transmission and the Sampled ISI Equation](#112-linear-pulse-transmission-and-the-sampled-isi-equation)
  - [11.3 Nyquist Zero-ISI Criterion in Time and Frequency](#113-nyquist-zero-isi-criterion-in-time-and-frequency)
  - [11.4 Ideal Sinc Pulses: Zero Crossings and Practical Limits](#114-ideal-sinc-pulses-zero-crossings-and-practical-limits)
  - [11.5 Raised-Cosine Spectrum and Excess Bandwidth](#115-raised-cosine-spectrum-and-excess-bandwidth)
  - [11.6 Raised-Cosine Time Pulse and Timing Sensitivity](#116-raised-cosine-time-pulse-and-timing-sensitivity)
  - [11.7 Root-Raised-Cosine Splitting and Receiver Architecture](#117-root-raised-cosine-splitting-and-receiver-architecture)
  - [11.8 Matched Filtering: Correlation and Maximum Sampled SNR](#118-matched-filtering-correlation-and-maximum-sampled-snr)
  - [11.9 Eye Diagrams: Building and Reading the Overlay](#119-eye-diagrams-building-and-reading-the-overlay)
  - [11.10 Channel Memory and the Z-Transform Equalizer](#1110-channel-memory-and-the-z-transform-equalizer)
  - [11.11 Mitigating ISI and Practical Pulse-Shaping Hardware](#1111-mitigating-isi-and-practical-pulse-shaping-hardware)
  - [11.12 MATLAB Demonstration and Delay Bookkeeping](#1112-matlab-demonstration-and-delay-bookkeeping)
  - [11.13 Pulse Comparison and Key Formula Sheet](#1113-pulse-comparison-and-key-formula-sheet)
  - [11.14 Examination Questions with Worked Solutions](#1114-examination-questions-with-worked-solutions)
  - [11.15 Common Misconceptions and Revision Summary](#1115-common-misconceptions-and-revision-summary)
- [Lesson 1.12 — Digital Modulation](#lesson-112--digital-modulation)
  - [12.1 Why Modulate? Baseband, Passband, and Symbols](#121-why-modulate-baseband-passband-and-symbols)
  - [12.2 Alphabet Size, Raw Rate, and Payload Throughput](#122-alphabet-size-raw-rate-and-payload-throughput)
  - [12.3 Complex Baseband and Constellation Geometry](#123-complex-baseband-and-constellation-geometry)
  - [12.4 Orthogonal I/Q Carriers and Receiver Recovery](#124-orthogonal-iq-carriers-and-receiver-recovery)
  - [12.5 ASK and On-Off Keying](#125-ask-and-on-off-keying)
  - [12.6 BFSK, Continuous Phase, Gaussian FSK, and BLE](#126-bfsk-continuous-phase-gaussian-fsk-and-ble)
  - [12.7 BPSK: Antipodal Signals and Coherent Decisions](#127-bpsk-antipodal-signals-and-coherent-decisions)
  - [12.8 Gaussian Q-Function and the BPSK BER Derivation](#128-gaussian-q-function-and-the-bpsk-ber-derivation)
  - [12.9 QPSK: Gray Mapping and Two BPSK Dimensions](#129-qpsk-gray-mapping-and-two-bpsk-dimensions)
  - [12.10 Square QAM, Energy, Normalization, and Distance](#1210-square-qam-energy-normalization-and-distance)
  - [12.11 Minimum-Distance Detection, BER, and SER](#1211-minimum-distance-detection-ber-and-ser)
  - [12.12 Eb/N0, SNR, and Complex AWGN Conventions](#1212-ebn0-snr-and-complex-awgn-conventions)
  - [12.13 Modulation Order, Raised-Cosine Bandwidth, and Adaptation](#1213-modulation-order-raised-cosine-bandwidth-and-adaptation)
  - [12.14 Wi-Fi, Cellular, OFDM, SDR, and FPGA Implementation](#1214-wi-fi-cellular-ofdm-sdr-and-fpga-implementation)
  - [12.15 MATLAB Demonstration and Statistical Interpretation](#1215-matlab-demonstration-and-statistical-interpretation)
  - [12.16 Comparison and Comprehensive Formula Sheet](#1216-comparison-and-comprehensive-formula-sheet)
  - [12.17 Questions with Worked Answers](#1217-questions-with-worked-answers)
  - [12.18 Common Misconceptions and Revision](#1218-common-misconceptions-and-revision)
- [Lesson 1.13 — Error Detection and Error Correction](#lesson-113--error-detection-and-error-correction)
  - [13.1 Why Errors Occur and What Redundancy Achieves](#131-why-errors-occur-and-what-redundancy-achieves)
  - [13.2 Code Rate, Block Codes, and Information Throughput](#132-code-rate-block-codes-and-information-throughput)
  - [13.3 Hamming Distance and Detection/Correction Bounds](#133-hamming-distance-and-detectioncorrection-bounds)
  - [13.4 Parity Bits and XOR Arithmetic](#134-parity-bits-and-xor-arithmetic)
  - [13.5 CRC Polynomials and Complete Modulo-2 Division](#135-crc-polynomials-and-complete-modulo-2-division)
  - [13.6 CRC Burst Detection and Shift Registers](#136-crc-burst-detection-and-shift-registers)
  - [13.7 Hamming (7,4) Encoding from Parity Equations](#137-hamming-74-encoding-from-parity-equations)
  - [13.8 Syndrome Decoding and SECDED](#138-syndrome-decoding-and-secded)
  - [13.9 Convolutional Encoder: Generators, Memory, and Termination](#139-convolutional-encoder-generators-memory-and-termination)
  - [13.10 Trellises and Hard-Decision Viterbi Decoding](#1310-trellises-and-hard-decision-viterbi-decoding)
  - [13.11 Soft Decoding and Log-Likelihood Ratios](#1311-soft-decoding-and-log-likelihood-ratios)
  - [13.12 Turbo Codes and Iterative Extrinsic Information](#1312-turbo-codes-and-iterative-extrinsic-information)
  - [13.13 LDPC Matrices, Tanner Graphs, and Message Passing](#1313-ldpc-matrices-tanner-graphs-and-message-passing)
  - [13.14 Polar Transforms, Frozen Bits, and Decoding](#1314-polar-transforms-frozen-bits-and-decoding)
  - [13.15 Source Coding, Modern Links, and Hardware](#1315-source-coding-modern-links-and-hardware)
  - [13.16 MATLAB Laboratory and Declared Scope](#1316-matlab-laboratory-and-declared-scope)
  - [13.17 Comparison and Formula Sheet](#1317-comparison-and-formula-sheet)
  - [13.18 Worked Examination Questions](#1318-worked-examination-questions)
  - [13.19 Common Misconceptions and Revision](#1319-common-misconceptions-and-revision)
- [Lesson 1.14 — Multiplexing](#lesson-114--multiplexing)
  - [14.1 Why Multiplexing Is Needed](#141-why-multiplexing-is-needed)
  - [14.2 FDM: Separate Frequency Bands and Guard Allocation](#142-fdm-separate-frequency-bands-and-guard-allocation)
  - [14.3 FDM Hardware, Filtering, and Historical Connections](#143-fdm-hardware-filtering-and-historical-connections)
  - [14.4 Synchronous TDM: Slots, Frames, and Alignment](#144-synchronous-tdm-slots-frames-and-alignment)
  - [14.5 PCM-TDM Rate, Frame Duration, and Overhead](#145-pcm-tdm-rate-frame-duration-and-overhead)
  - [14.6 Statistical Multiplexing: Traffic, Buffers, and Congestion](#146-statistical-multiplexing-traffic-buffers-and-congestion)
  - [14.7 WDM: Optical Wavelengths, Frequency Grids, and Capacity](#147-wdm-optical-wavelengths-frequency-grids-and-capacity)
  - [14.8 PCM-TDM Telephony: DS0, T1/DS1, and E1](#148-pcm-tdm-telephony-ds0-t1ds1-and-e1)
  - [14.9 Multiplexing Versus Multiple Access in Modern Networks](#149-multiplexing-versus-multiple-access-in-modern-networks)
  - [14.10 MATLAB Demonstration: What Is Actually Modeled](#1410-matlab-demonstration-what-is-actually-modeled)
  - [14.11 Comprehensive Comparison and Important Formulas](#1411-comprehensive-comparison-and-important-formulas)
  - [14.12 End-Semester Questions with Worked Answers](#1412-end-semester-questions-with-worked-answers)
  - [14.13 Common Misconceptions and Revision](#1413-common-misconceptions-and-revision)
- [Lesson 1.15 — Multiple Access Techniques](#lesson-115--multiple-access-techniques)
  - [15.1 Physical Resources, Orthogonality, and Scheduling](#151-physical-resources-orthogonality-and-scheduling)
  - [15.2 FDMA: Frequency Separation and Utilization](#152-fdma-frequency-separation-and-utilization)
  - [15.3 TDMA: Slots, Guards, Duty Cycle, and Throughput](#153-tdma-slots-guards-duty-cycle-and-throughput)
  - [15.4 CDMA: Chips, Spreading, and Correlation](#154-cdma-chips-spreading-and-correlation)
  - [15.5 Complete Two-User CDMA Example](#155-complete-two-user-cdma-example)
  - [15.6 OFDM Orthogonality and the FFT](#156-ofdm-orthogonality-and-the-fft)
  - [15.7 Cyclic Prefix, Equalization, and OFDMA Rate](#157-cyclic-prefix-equalization-and-ofdma-rate)
  - [15.8 Time-Frequency Resource Grids and Adaptation](#158-time-frequency-resource-grids-and-adaptation)
  - [15.9 SDMA, Beamforming, and Multiuser MIMO](#159-sdma-beamforming-and-multiuser-mimo)
  - [15.10 Power-Domain NOMA and Successive Cancellation](#1510-power-domain-noma-and-successive-cancellation)
  - [15.11 Cellular Evolution and Standards Boundaries](#1511-cellular-evolution-and-standards-boundaries)
  - [15.12 OFDMA, MIMO, Radar, and ISAC](#1512-ofdma-mimo-radar-and-isac)
  - [15.13 MATLAB Laboratory and Exact Modeling Scope](#1513-matlab-laboratory-and-exact-modeling-scope)
  - [15.14 Comparison and Examination Formula Sheet](#1514-comparison-and-examination-formula-sheet)
  - [15.15 Worked Examination Questions](#1515-worked-examination-questions)
  - [15.16 Common Misconceptions and Revision Notes](#1516-common-misconceptions-and-revision-notes)
- [Lesson 1.16 — Orthogonal Frequency Division Multiplexing](#lesson-116--orthogonal-frequency-division-multiplexing)
  - [16.1 Why Multicarrier Transmission Helps](#161-why-multicarrier-transmission-helps)
  - [16.2 Complete Orthogonality Integral and Overlapping Spectra](#162-complete-orthogonality-integral-and-overlapping-spectra)
  - [16.3 Deriving the IFFT Waveform and Its Scaling](#163-deriving-the-ifft-waveform-and-its-scaling)
  - [16.4 Fully Worked Four-Point IFFT and FFT](#164-fully-worked-four-point-ifft-and-fft)
  - [16.5 Transmitter and Receiver Architecture](#165-transmitter-and-receiver-architecture)
  - [16.6 Cyclic Prefix: From Linear to Circular Convolution](#166-cyclic-prefix-from-linear-to-circular-convolution)
  - [16.7 Deriving the Frequency-Domain Channel Model](#167-deriving-the-frequency-domain-channel-model)
  - [16.8 Zero-Forcing and MMSE Equalization](#168-zero-forcing-and-mmse-equalization)
  - [16.9 Pilot-Based Channel Estimation](#169-pilot-based-channel-estimation)
  - [16.10 Timing, CFO, Sampling Clock, Doppler, and ICI](#1610-timing-cfo-sampling-clock-doppler-and-ici)
  - [16.11 PAPR, Amplifiers, and Practical Spectra](#1611-papr-amplifiers-and-practical-spectra)
  - [16.12 LTE, NR, Scheduling, and MIMO](#1612-lte-nr-scheduling-and-mimo)
  - [16.13 OFDM Radar and ISAC: Delay, Doppler, and Resolution](#1613-ofdm-radar-and-isac-delay-doppler-and-resolution)
  - [16.14 MATLAB Transceiver, Illustrations, and Simulation Boundaries](#1614-matlab-transceiver-illustrations-and-simulation-boundaries)
  - [16.15 Comprehensive Formula Sheet](#1615-comprehensive-formula-sheet)
  - [16.16 Examination Questions with Worked Solutions](#1616-examination-questions-with-worked-solutions)
  - [16.17 Common Misconceptions and One-Page Conceptual Summary](#1617-common-misconceptions-and-one-page-conceptual-summary)
- [Lesson 1.17 — Digital Telephony and Transmission Hierarchies](#lesson-117--digital-telephony-and-transmission-hierarchies)
  - [17.1 From Exchanges and Analog Carriers to Digital Trunks](#171-from-exchanges-and-analog-carriers-to-digital-trunks)
  - [17.2 DS0: Speech, Sampling, Companding, and 64 kbit/s](#172-ds0-speech-sampling-companding-and-64-kbits)
  - [17.3 Frame Mathematics and PCM-TDM Multiplexing](#173-frame-mathematics-and-pcm-tdm-multiplexing)
  - [17.4 T1 and DS1: 24 Channels and a Framing Position](#174-t1-and-ds1-24-channels-and-a-framing-position)
  - [17.5 E1: 32 Time Slots and Configuration-Dependent Payload](#175-e1-32-time-slots-and-configuration-dependent-payload)
  - [17.6 North American Hierarchy: DS0 Through DS3](#176-north-american-hierarchy-ds0-through-ds3)
  - [17.7 E-Carrier Hierarchy: E0 Through E4](#177-e-carrier-hierarchy-e0-through-e4)
  - [17.8 PDH: Nearly Synchronous Clocks and Justification](#178-pdh-nearly-synchronous-clocks-and-justification)
  - [17.9 SONET: STS, OC, Frame Structure, and Pointers](#179-sonet-sts-oc-frame-structure-and-pointers)
  - [17.10 SONET Capacity Accounting and Optical Rates](#1710-sonet-capacity-accounting-and-optical-rates)
  - [17.11 SDH: STM-1, Virtual Containers, and SONET Relationship](#1711-sdh-stm-1-virtual-containers-and-sonet-relationship)
  - [17.12 Add/Drop, Synchronization, Monitoring, and Protection](#1712-adddrop-synchronization-monitoring-and-protection)
  - [17.13 Ethernet, IP, OTN, and Historical Versus Current Use](#1713-ethernet-ip-otn-and-historical-versus-current-use)
  - [17.14 Executable Python PCM-TDM Demonstration](#1714-executable-python-pcm-tdm-demonstration)
  - [17.15 Important Formulas and Capacity Checklist](#1715-important-formulas-and-capacity-checklist)
  - [17.16 Examination Questions with Worked Answers](#1716-examination-questions-with-worked-answers)
  - [17.17 Misconceptions and Concise Revision](#1717-misconceptions-and-concise-revision)
  - [17.18 Standards Verification Guide](#1718-standards-verification-guide)
- [Lesson 1.18 — Packet Switching, VoIP and Modern Telecommunication Networks](#lesson-118--packet-switching-voip-and-modern-telecommunication-networks)
  - [18.1 Circuit Switching: Reserving a Conversation's Resources](#181-circuit-switching-reserving-a-conversations-resources)
  - [18.2 Packet Switching, Routers, Queues and Congestion](#182-packet-switching-routers-queues-and-congestion)
  - [18.3 Internet Layers and Encapsulation](#183-internet-layers-and-encapsulation)
  - [18.4 TCP: Reliable Ordered Bytes and Their Timing Cost](#184-tcp-reliable-ordered-bytes-and-their-timing-cost)
  - [18.5 UDP and Reliable Protocols Built Above It](#185-udp-and-reliable-protocols-built-above-it)
  - [18.6 VoIP: From Microphone to Loudspeaker](#186-voip-from-microphone-to-loudspeaker)
  - [18.7 G.711 Packetization and Layer-by-Layer Rate Accounting](#187-g711-packetization-and-layer-by-layer-rate-accounting)
  - [18.8 Latency: Serialization, Distance and End-to-End Budgets](#188-latency-serialization-distance-and-end-to-end-budgets)
  - [18.9 RTP, RTCP and Media Timing](#189-rtp-rtcp-and-media-timing)
  - [18.10 SIP: Setting Up a Session, Not Carrying Its Speech](#1810-sip-setting-up-a-session-not-carrying-its-speech)
  - [18.11 Jitter Buffers: Trading Waiting Time for Continuity](#1811-jitter-buffers-trading-waiting-time-for-continuity)
  - [18.12 Packet Loss and Deadline-Aware Recovery](#1812-packet-loss-and-deadline-aware-recovery)
  - [18.13 QoS: Managing Scarce Capacity](#1813-qos-managing-scarce-capacity)
  - [18.14 Cellular Voice, WebRTC and Packet IoT](#1814-cellular-voice-webrtc-and-packet-iot)
  - [18.15 Python Demonstration and Validation Boundaries](#1815-python-demonstration-and-validation-boundaries)
  - [18.16 Formula Sheet and Worked Examination Questions](#1816-formula-sheet-and-worked-examination-questions)
  - [18.17 Common Misconceptions and Revision](#1817-common-misconceptions-and-revision)
- [Lesson 1.21 — DACs, Reconstruction Filters and ADC Performance](#lesson-121--dacs-reconstruction-filters-and-adc-performance)
  - [21.1 DAC Operation, Code Mapping and Resolution](#211-dac-operation-code-mapping-and-resolution)
  - [21.2 Binary-Weighted and R–2R Resistor DACs](#212-binary-weighted-and-r2r-resistor-dacs)
  - [21.3 Zero-Order Hold: Time-Domain Operation](#213-zero-order-hold-time-domain-operation)
  - [21.4 Full Derivation of the ZOH Sinc Response](#214-full-derivation-of-the-zoh-sinc-response)
  - [21.5 Spectral Images and Analog Reconstruction Filters](#215-spectral-images-and-analog-reconstruction-filters)
  - [21.6 Digital Interpolation and Oversampling](#216-digital-interpolation-and-oversampling)
  - [21.7 ADC Resolution, Accuracy, Offset and Gain](#217-adc-resolution-accuracy-offset-and-gain)
  - [21.8 DNL, INL, Missing Codes and Monotonicity](#218-dnl-inl-missing-codes-and-monotonicity)
  - [21.9 Full Quantization-Noise Variance Derivation](#219-full-quantization-noise-variance-derivation)
  - [21.10 Full Sine SQNR Derivation and Its Limits](#2110-full-sine-sqnr-derivation-and-its-limits)
  - [21.11 SNR, SINAD, THD, SFDR and ENOB](#2111-snr-sinad-thd-sfdr-and-enob)
  - [21.12 Sampling Jitter and Its SNR Limit](#2112-sampling-jitter-and-its-snr-limit)
  - [21.13 ADC Architecture Comparison and Engineering Applications](#2113-adc-architecture-comparison-and-engineering-applications)
  - [21.14 MATLAB Demonstrations, Figures and Model Boundaries](#2114-matlab-demonstrations-figures-and-model-boundaries)
  - [21.15 Concise Formula Sheet and Worked Examination Questions](#2115-concise-formula-sheet-and-worked-examination-questions)
  - [21.16 Common Misconceptions and Revision](#2116-common-misconceptions-and-revision)
- [Lesson 1.23 — Audio DSP: Filtering, Noise Reduction and Compression](#lesson-123--audio-dsp-filtering-noise-reduction-and-compression)
  - [23.1 Audio Representation, Channels and Raw Bit Rates](#231-audio-representation-channels-and-raw-bit-rates)
  - [23.2 Impulse Response and Convolution from First Principles](#232-impulse-response-and-convolution-from-first-principles)
  - [23.3 FIR Filters and Their Z-Domain Meaning](#233-fir-filters-and-their-z-domain-meaning)
  - [23.4 IIR Feedback, Poles and Stability](#234-iir-feedback-poles-and-stability)
  - [23.5 Low-Pass, High-Pass, Band-Pass and Notch Filters](#235-low-pass-high-pass-band-pass-and-notch-filters)
  - [23.6 Deriving and Interpreting a 50 Hz Digital Notch](#236-deriving-and-interpreting-a-50-hz-digital-notch)
  - [23.7 Desired Signal, Noise and What Filtering Cannot Infer](#237-desired-signal-noise-and-what-filtering-cannot-infer)
  - [23.8 From the FFT to the Short-Time Fourier Transform](#238-from-the-fft-to-the-short-time-fourier-transform)
  - [23.9 Windows, Leakage and Time-Frequency Resolution](#239-windows-leakage-and-time-frequency-resolution)
  - [23.10 Inverse STFT and Overlap-Add Reconstruction](#2310-inverse-stft-and-overlap-add-reconstruction)
  - [23.11 Spectral Subtraction and Noise Estimation](#2311-spectral-subtraction-and-noise-estimation)
  - [23.12 Wiener Filtering as a Minimum-MSE Estimator](#2312-wiener-filtering-as-a-minimum-mse-estimator)
  - [23.13 Lossless Compression and Predictive Residual Coding](#2313-lossless-compression-and-predictive-residual-coding)
  - [23.14 Entropy, Huffman Coding and Real Bit Counts](#2314-entropy-huffman-coding-and-real-bit-counts)
  - [23.15 Lossy Audio Coding and Psychoacoustic Masking](#2315-lossy-audio-coding-and-psychoacoustic-masking)
  - [23.16 DCT, MDCT and Lapped Transform Reconstruction](#2316-dct-mdct-and-lapped-transform-reconstruction)
  - [23.17 Coefficient Quantization and Adaptive Bit Allocation](#2317-coefficient-quantization-and-adaptive-bit-allocation)
  - [23.18 Source Coding, Channel Coding and Neural Enhancement](#2318-source-coding-channel-coding-and-neural-enhancement)
  - [23.19 Real-Time MCU and FPGA Considerations](#2319-real-time-mcu-and-fpga-considerations)
  - [23.20 Reproducible MATLAB Laboratory and Its Limits](#2320-reproducible-matlab-laboratory-and-its-limits)
  - [23.21 Formula Sheet and Solved Examination Questions](#2321-formula-sheet-and-solved-examination-questions)
  - [23.22 Misconceptions and Concise Revision](#2322-misconceptions-and-concise-revision)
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

Both chains start with a degraded signal. The digital chain adds a symbol decision and uses recovered timing to transmit a fresh pulse.

```mermaid
flowchart TB
    subgraph Analog["Analog repeater"]
        direction LR
        A["Degraded waveform"] --> G["Amplify and equalize"] --> W["Waveform still carries noise"]
    end
    subgraph Digital["Digital regenerator"]
        direction LR
        P["Distorted pulses"] --> E["Re-amplify and equalize"]
        E --> D["Re-shape by deciding symbols"]
        E --> T["Recover symbol timing"]
        T -->|Sampling instants| D
        D --> O["Re-time and transmit fresh pulses"]
        T -->|Transmit timing| O
    end
```

**Re-amplification** restores levels; **re-shaping** restores standard pulse shapes through decisions; **re-timing** aligns decisions and outgoing symbols to recovered timing. A wrong decision is regenerated as a wrong symbol. Therefore digital links still require adequate SNR, timing margin, line coding, and sometimes error correction. For independent low per-span bit error probability $p$, the chance of at least one error across $K$ spans is approximately $Kp$ when $Kp\ll1$; exact end-to-end bit error depends on coding and possible repeated flips.

**Worked decision example.** Assume ideal levels of 0 and 1 V, a 0.5 V threshold, and a recovered sampling instant at the center of each symbol. Samples of 0.18, 0.82, and 0.44 V give decisions 0, 1, and 0. The regenerator sends fresh 0, 1, and 0 V pulses. If noise raises the final sample to 0.56 V, the last decision becomes 1 and the regenerator sends a full-height pulse for that wrong bit.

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

### Lesson 1.11 — Pulse Shaping and ISI

Continue in [Lesson 1.11](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams) for pulse shaping, sampled interference, Nyquist/RC/RRC criteria, matched filtering, equalization, eye diagrams, and the MATLAB laboratory. Existing Fourier, Z-transform and line-coding lessons supply the prerequisites.

### Lesson 1.12 — Digital Modulation Study Path

Continue in [Lesson 1.12](#lesson-112--digital-modulation) for ASK/FSK/BPSK, complex I/Q, QPSK/QAM, energy and AWGN performance, bandwidth/throughput, SDR/FPGA architectures and the numerical laboratory.

### Lesson 1.13 — Error-Control Study Path

Continue in [Lesson 1.13](#lesson-113--error-detection-and-error-correction) for parity, CRC, Hamming, convolutional/Viterbi coding, LLRs, Turbo/LDPC/Polar concepts, and the MATLAB laboratory. Digital-modulation and BER conventions remain in Lesson 1.12.

### Lesson 1.14 — Multiplexing Study Path

Continue in [Lesson 1.14](#lesson-114--multiplexing) for FDM, synchronous/statistical TDM, WDM, PCM-TDM rate accounting, multiple-access distinctions, and the MATLAB laboratory. The existing sampling, PCM, line-coding and modulation chapters remain prerequisites.

### Lesson 1.15 — Multiple-Access Study Path

Continue in [Lesson 1.15](#lesson-115--multiple-access-techniques) for FDMA/TDMA, CDMA spreading and correlation, OFDMA/CP rates, spatial precoding, NOMA/SIC, cellular evolution and conceptual ISAC connections.

### Lesson 1.16 — OFDM Study Path

Continue in [Lesson 1.16](#lesson-116--orthogonal-frequency-division-multiplexing) for complete orthogonality/IFFT/CP derivations, equalization and pilots, synchronization, PAPR, standards connections, radar processing and the educational OFDM transceiver.

### Lesson 1.17 — Digital Telephony Study Path

Continue in [Lesson 1.17](#lesson-117--digital-telephony-and-transmission-hierarchies) for DS0, T1/E1, PDH tributary clocks and justification, SONET/SDH frame and payload accounting, add/drop transport and the executable Python TDM example.

### Lesson 1.18 — Packet Networks Study Path

Continue in [Lesson 1.18](#lesson-118--packet-switching-voip-and-modern-telecommunication-networks) for circuit/packet switching, Internet layers, VoIP packet budgets, SIP/RTP/RTCP, delay and jitter buffers, QoS and packet-based cellular/WebRTC connections.

### Lesson 1.21 — Converter Performance Study Path

Continue in [Lesson 1.21](#lesson-121--dacs-reconstruction-filters-and-adc-performance) for DAC mapping, resistor ladders, ZOH reconstruction, converter error metrics, quantization and jitter derivations, and the MATLAB converter demonstration.

### Lesson 1.23 — Audio DSP Study Path

Continue in [Lesson 1.23](#lesson-123--audio-dsp-filtering-noise-reduction-and-compression) for FIR/IIR filters, the 50 Hz notch, STFT reconstruction, spectral subtraction/Wiener estimation, audio source coding and implementation tradeoffs.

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

**Worked reflection example.** A line with $Z_0=100\,\Omega$ terminates in $Z_L=150\,\Omega$. The voltage reflection coefficient is $(150-100)/(150+100)=0.20$. A 1 V incident step at the load produces a 0.20 V reflected step of the same polarity, so the initial load voltage is 1.20 V. With $Z_L=50\,\Omega$, the coefficient is $-1/3$ and the initial load voltage is about 0.67 V. These are first arrivals at the load before any subsequent reflections return.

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

For the full DAC hold derivation and converter performance budgets, continue in [Lesson 1.21](#lesson-121--dacs-reconstruction-filters-and-adc-performance).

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

For filtering, enhancement, entropy and transform-audio coding, continue in [Lesson 1.23](#lesson-123--audio-dsp-filtering-noise-reduction-and-compression).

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

## Lesson 1.11 — Pulse Shaping, Inter-Symbol Interference, Nyquist Criterion and Eye Diagrams

This chapter continues [Lesson 1.10 line coding](#chapter-10--line-coding-and-clock-recovery-lesson-110): deciding which voltage levels represent bits is only part of building a physical link. The transmitter must also choose pulse shape, the channel spreads those pulses, and the receiver must decide symbols at the right times. Sections 11.1–11.15 build on the existing [Fourier analysis](#mf3-fourier-series-and-the-continuous-time-fourier-transform), [convolution and transfer functions](#mf8-lti-filters-convolution-poles-zeros-and-stability), and [Z-transform delay theorem](#mf7-delay-theorem-linearity-and-initial-conditions). All numerical results below are ideal calculations unless identified as finite-record numerical checks in the update log.

### 11.1 Physical Pulses, Bandwidth, and Symbol Rate

A digital circuit can hold a voltage for one symbol interval, generating a rectangular pulse through a register, output driver, or DAC zero-order hold. Its ideal mathematical edges are instantaneous. Real drivers have finite slew rate, and cables, transformers, RF filters, antennas, and receivers impose frequency-dependent attenuation and phase. The receiver therefore sees the convolution of the transmitted pulse with the link response rather than a perfect copy of the rectangle.

For a unit-height causal pulse $p_{rect}(t)=1$ on $0\le t<T$ and zero otherwise, the existing [rectangular-pulse derivation](#1012-rectangular-pulses-psd-and-bandwidth-derivations) gives

$$\begin{aligned}
P_{rect}(f)&=\int_0^T e^{-j2\pi ft}\,dt
=\frac{1-e^{-j2\pi fT}}{j2\pi f}\\
&=T\operatorname{sinc}(fT)e^{-j\pi fT},\qquad
\operatorname{sinc}(u)=\frac{\sin(\pi u)}{\pi u}.
\end{aligned}$$

At zero frequency the limit is $P_{rect}(0)=T$, equal to pulse area. The first positive null is $1/T$, but sidelobes extend indefinitely. An ideal rectangle is time limited and **not** strictly bandlimited. A physical low-pass channel removes high-frequency content, rounding edges and spreading the received pulse. A reflection or multipath path can add a delayed echo; a dispersive channel can spread different frequencies by different amounts.

Define symbol interval $T$ and symbol rate $R_s=1/T$ symbols/s. In this lesson, $R_b=R_s$ only for uncoded binary signaling with one bit per symbol; multilevel mappings, framing, and coding overhead change that relationship. A real low-pass baseband spectrum supported on $[-B,B]$ has **one-sided bandwidth $B$** and total two-sided width $2B$. The ideal zero-ISI lower bound is $B\ge R_s/2$, not the rectangular pulse's first-null value $R_s$. It applies to appropriately designed pulses and ideal assumptions; it is neither a general Shannon capacity formula nor a guarantee of reliable decisions in noise.

```mermaid
flowchart LR
    B[Bits and source words] --> M[Symbol mapper]
    M --> P[Transmit pulse-shaping filter p]
    P --> C[Physical channel hc]
    C --> ADD[Add channel and receiver noise]
    ADD --> R[Receive filter hr]
    R --> S[Timing recovery and symbol sampling]
    S --> D[Decisions equalization and decoding]
```

For discussion the diagram groups receiver functions; practical equalizers can operate before or after sampling, and timing and equalization can interact. Distinguish [sampling/ADC aliasing](#chapter-3--sampling-theory) from symbol overlap: a receiver can sample fast enough to avoid aliasing and still suffer symbol-rate ISI.

### 11.2 Linear Pulse Transmission and the Sampled ISI Equation

Let $a[k]$ be the symbol coefficient for integer symbol index $k$ (normalized $\pm1$ in the MATLAB demonstration), and $p(t)$ the transmit pulse. Linear modulation forms

$$\boxed{s(t)=\sum_{k=-\infty}^{\infty}a[k]p(t-kT).}$$

This follows by weighting and shifting one prototype pulse for every symbol, then adding the results. In an ordinary amplitude convention, $a[k]$ carries amplitude units and $p(t)$ is a dimensionless shape. Other conventions put energy normalization into $p$ and absorb the corresponding scale into $a$; always keep the same convention through the receiver.

Let $h_c(t)$ be the LTI channel impulse response and $h_r(t)$ the receiver-filter impulse response. Noise $n(t)$ is added at the receiver-filter input. With convolution defined by $(u*v)(t)=\int u(\tau)v(t-\tau)\,d\tau$,

$$r(t)=(s*h_c)(t)+n(t),$$

$$\begin{aligned}
y(t)&=(r*h_r)(t)=(s*h_c*h_r)(t)+(n*h_r)(t)\\
&=\sum_k a[k](p*h_c*h_r)(t-kT)+w(t),
\qquad w(t)=(n*h_r)(t).
\end{aligned}$$

Linearity allows the sum through the convolution, and time invariance keeps each shift $kT$. Define the **overall pulse**

$$\boxed{g(t)=p(t)*h_c(t)*h_r(t).}$$

The asterisks here mean convolution, not complex conjugation. Use a timing reference with the known bulk propagation/filter delay removed so the desired pulse sample occurs at $t=0$. A causal implementation with raw pulse $g_{raw}$ and delay $\tau_0$ actually samples at $mT+\tau_0$ and uses $g_{raw}(\tau_0+nT)$ in place of $g(nT)$. The centered equations are an analysis convention, not a claim of zero hardware latency.

At the decision instants, define $y[m]=y(mT)$ and $w[m]=w(mT)$. Substitution and separating the $k=m$ term give

$$\begin{aligned}
y[m]&=\sum_k a[k]g((m-k)T)+w[m]\\
&=\boxed{a[m]g(0)+\sum_{k\ne m}a[k]g((m-k)T)+w[m].}
\end{aligned}$$

Here $a[m]g(0)$ is the desired symbol times the main gain; the sum is **inter-symbol interference (ISI)** from other symbols; and $w[m]$ is filtered additive noise. If $g$ has energy at other symbol-grid samples, those samples contribute data-dependent offsets. ISI is not necessarily random thermal noise: for a fixed channel and known neighboring symbols, its value is determined. A long pulse can overlap many neighbors without causing sampled ISI if those other grid samples are zero.

```mermaid
flowchart TD
    BW[Finite channel bandwidth] --> G[Spread overall pulse g]
    MP[Reflections and multipath echoes] --> G
    DISP[Frequency-dependent delay and amplitude] --> G
    TR[Finite pulse truncation and coefficient errors] --> G
    G --> N[Nonzero off-center symbol-grid samples]
    TIM[Incorrect sampling phase] --> N
    N --> ISI[Neighboring data alter each decision sample]
```

**Adjacent-symbol example:** let $g(0)=1$, $g(T)=0.3$, and all other symbol-grid samples be zero. Then $y[m]=a[m]+0.3a[m-1]+w[m]$. If $a[m]=-1$, a previous $+1$ gives noiseless $-0.7$, while a previous $-1$ gives $-1.3$. The same current symbol produces different voltage depending on previous data. For current $+1$, the possible levels are $0.7$ and $1.3$. The noiseless vertical opening at this phase is $0.7-(-0.7)=1.4$ normalized units, compared with 2 without ISI; there need not be a decision error at threshold zero until noise or larger distortion consumes the margin.

A second example includes a precursor: $g(-T)=0.2$, $g(0)=1$, $g(T)=0.3$. For $a[m]=+1$, $a[m-1]=-1$, $a[m+1]=+1$, the sample is $1-0.3+0.2=0.9$. “Precursor” means before the main pulse peak in the centered reference; a causal filter with delay can have precursor samples without using future physical input instantaneously.

### 11.3 Nyquist Zero-ISI Criterion in Time and Frequency

To reproduce every possible symbol sequence exactly at the grid in the noiseless normalized model, the desired sample must have unit gain and all neighboring-symbol coefficients must vanish:

$$\boxed{g(nT)=\begin{cases}1,&n=0,\\0,&n\in\mathbb Z,\ n\ne0.\end{cases}}$$

**Necessity:** transmit one isolated unit symbol at $k=0$, all others zero. Its sampled output is $g(mT)$, which must be the discrete impulse $\delta[m]$. **Sufficiency:** substitute $g((m-k)T)=\delta[m-k]$ into the previous sum; only $k=m$ remains, giving $y[m]=a[m]$ without noise. A known nonzero main gain $C$ is also usable after scaling, with $g(nT)=C\delta[n]$.

This is the Nyquist **first criterion for zero ISI**. It constrains the entire transmit/channel/receive cascade, not just the transmitter filter. Pulses may overlap strongly between sample instants. What matters for symbol decisions is their value at the selected grid; forbidding all overlap would unnecessarily restrict useful pulse shapes.

To derive the frequency condition, let $G(f)$ be the CTFT of $g(t)$. From impulse sampling/Poisson summation,

$$\sum_n g(nT)e^{-j2\pi fnT}=\frac1T\sum_{\ell=-\infty}^{\infty}G(f-\ell/T).$$

If $g(nT)=\delta[n]$, the left side is 1. Therefore

$$\boxed{\sum_{\ell=-\infty}^{\infty}G(f-\ell R_s)=T.}$$

Shifted spectra must add to a flat constant, including their amplitude/phase under the chosen delay reference. For a support restricted to $|f|\le B<R_s/2$, the shifted supports leave a gap around halfway between adjacent centers. Their sum cannot equal the nonzero constant $T$ there, proving the ideal lower bound $B\ge R_s/2$. Equality is attainable with the ideal rectangular Nyquist spectrum. With more bandwidth, overlapping spectral transitions can complement one another to maintain the same sum.

This criterion differs from the sampling theorem: the latter asks how to reconstruct an arbitrary bandlimited waveform from samples; the zero-ISI criterion asks how to choose a pulse so independent symbol coefficients can be read at a specified grid. The mathematics is related, but symbol rate, ADC sample rate, and source bit rate are distinct quantities.

### 11.4 Ideal Sinc Pulses: Zero Crossings and Practical Limits

Choose the centered spectrum

$$G_0(f)=\begin{cases}T,&|f|<1/(2T),\\0,&|f|>1/(2T),\end{cases}$$

with half-height boundary values if needed for the spectral-sum identity. Its inverse transform is

$$\begin{aligned}
g_0(t)&=T\int_{-1/(2T)}^{1/(2T)}e^{j2\pi ft}\,df\\
&=T\frac{e^{j\pi t/T}-e^{-j\pi t/T}}{j2\pi t}
=\frac{\sin(\pi t/T)}{\pi t/T}
=\operatorname{sinc}(t/T).
\end{aligned}$$

Thus $g_0(0)=1$ by continuity, and $g_0(nT)=0$ for every nonzero integer $n$. This gives zero ISI with the minimum ideal one-sided bandwidth $R_s/2$. Unlike the time-domain rectangle, the sinc is bandlimited in frequency but extends to $t=\pm\infty$ in time.

An exactly centered sinc is noncausal because its response starts before the symbol occurs. Adding any finite delay still leaves an infinite negative-time tail; exact realization would require unbounded delay/storage. A practical FIR keeps a finite span, shifts it to nonnegative indices, and may apply a window. Truncation causes spectral ripple and loses strict bandlimiting; a truncated RRC pair generally has residual sampled ISI. A specially sampled/truncated direct sinc or RC pulse can retain its original integer-grid zeros, but its spectrum changes, and an additional matched filter/channel can change those zeros. Finite duration alone does not imply that every implementation loses every grid zero.

Longer filters better approximate the desired response at the cost of taps, memory, multiply/add operations, and latency. Sinc tails decay only as $1/|t|$, so the zero-roll-off limiting case is particularly demanding. A shifted/windowed approximation is an engineering compromise, not the exact ideal pulse.

### 11.5 Raised-Cosine Spectrum and Excess Bandwidth

Raised cosine (RC) replaces the abrupt spectral edge with a smooth cosine transition. Let roll-off $0\le\alpha\le1$, $T=1/R_s$, and

$$b=\frac{1-\alpha}{2T},\qquad c=\frac{1+\alpha}{2T}.$$

For $\alpha>0$, a unit-sampled-height RC pulse has frequency response

$$G_{RC}(f)=\begin{cases}
T,&|f|\le b,\\
\dfrac T2\left[1+\cos\left(\dfrac{\pi T}{\alpha}(|f|-b)\right)\right],&b<|f|\le c,\\
0,&|f|>c.
\end{cases}$$

For $\alpha=0$, take the rectangular-spectrum limit from Section 11.4. In the transition overlap, the nearest shifted spectrum has complementary cosine argument $\pi-\theta$, so the pair adds to $T[1+\cos\theta]/2+T[1-\cos\theta]/2=T$. The flat portions and zero portions complete the Nyquist spectral sum. This establishes why the raised-cosine family can be zero-ISI rather than merely “smooth.”

The outer edge is $c$, so the required **one-sided baseband bandwidth** is

$$\boxed{B=c=\frac{1+\alpha}{2T}=\frac{(1+\alpha)R_s}{2}.}$$

The total two-sided spectral width is $2B=(1+\alpha)R_s$. Relative to the minimum $R_s/2$, excess one-sided bandwidth is $\alpha R_s/2$, or fractional excess $\alpha$ (25% for $\alpha=0.25$). Increasing $\alpha$ spends bandwidth to obtain a smoother edge, faster tail decay, and usually easier finite-length implementation; it does not increase source information rate at a fixed $R_s$.

**Worked bandwidths for $R_s=1$ Msymbol/s, $T=1$ μs:**

| Roll-off $\alpha$ | Flat-region edge $b$ (MHz) | One-sided $B$ (MHz) | Total two-sided width $2B$ (MHz) | Excess above minimum |
|---|---|---|---|---|
| 0 | 0.500 | 0.500 | 1.000 | 0% |
| 0.25 | 0.375 | 0.625 | 1.250 | 25% |
| 0.5 | 0.250 | 0.750 | 1.500 | 50% |
| 1 | 0 | 1.000 | 2.000 | 100% |

For example, $B=(1+0.25)\times10^6/2=625000$ Hz. If a channel allows one-sided $B=700$ kHz at $R_s=1$ Msymbol/s, then $\alpha\le2B/R_s-1=0.4$ within this ideal family; 0.25 fits and 0.5 does not. Real masks need transition/implementation margins. These support widths are not the [first-null or percentage-occupied definitions](#1012-rectangular-pulses-psd-and-bandwidth-derivations) of a rectangular line code.

### 11.6 Raised-Cosine Time Pulse and Timing Sensitivity

Since $G_{RC}$ is real and even, its inverse transform is a cosine integral. Splitting the plateau and transition explicitly gives

$$\begin{aligned}
g_{RC}(t)={}&2T\int_0^b\cos(2\pi ft)\,df
+T\int_b^c\cos(2\pi ft)\,df\\
&+T\int_b^c\cos\left(\frac{\pi T}{\alpha}(f-b)\right)\cos(2\pi ft)\,df.
\end{aligned}$$

The first two terms combine to $T[\sin(2\pi bt)+\sin(2\pi ct)]/(2\pi t)$. For the final integral set $\kappa=\pi T/\alpha$, $\lambda=2\pi t$ and use $\cos u\cos v=[\cos(u-v)+\cos(u+v)]/2$. An antiderivative of its product is

$$\frac12\left[\frac{\sin((\kappa-\lambda)f-\kappa b)}{\kappa-\lambda}
+\frac{\sin((\kappa+\lambda)f-\kappa b)}{\kappa+\lambda}\right].$$

Evaluate at $b,c$, use $\kappa(c-b)=\pi$, and combine with the first two terms. Simplifying with the sine addition identities yields

$$\boxed{g_{RC}(t)=\operatorname{sinc}(t/T)\frac{\cos(\pi\alpha t/T)}{1-(2\alpha t/T)^2}.}$$

At $t=0$ use $g_{RC}(0)=1$; at $t=\pm T/(2\alpha)$ use the removable-singularity limit

$$g_{RC}\left(\pm\frac{T}{2\alpha}\right)=\frac\pi4\operatorname{sinc}\left(\frac1{2\alpha}\right).$$

The limit follows by differentiating the cosine numerator and quadratic denominator; their ratio approaches $\pi/4$. For $\alpha=0$, the pulse reduces to sinc. For all $\alpha$ in the family, the nonzero integer-grid values vanish, including the cases where the apparent singularity coincides with a grid point. For fixed $\alpha>0$, the far-tail envelope decays as $1/|t|^3$ rather than sinc's $1/|t|$; this helps truncation, although a specific tap budget still needs numerical verification.

With timing offset $\epsilon$, the receiver sees $g((m-k)T+\epsilon)$ rather than $g((m-k)T)$. Near a zero crossing, $g(nT+\epsilon)\approx\epsilon g'(nT)$. Therefore perfectly designed Nyquist pulses can develop ISI when sampled at the wrong phase. Roll-off, pulse slopes, filter span, channel response, and timing-loop performance jointly determine the practical timing margin; a single bandwidth number does not predict eye width.

### 11.7 Root-Raised-Cosine Splitting and Receiver Architecture

Rather than put the entire RC pulse in the transmitter and use an arbitrary receiver, split the desired response between transmitter and receiver. A centered RRC spectral factor $Q(f)$ can be chosen real/nonnegative with

$$Q(f)=\sqrt{G_{RC}(f)},\qquad |Q(f)|^2=G_{RC}(f),$$

up to the chosen gain normalization. With this convention $G_{RC}$ has area 1, so the continuous-time root pulse $q(t)$ has unit energy by Parseval. One expression, using $u=t/T$, is

$$q(t)=\frac1{\sqrt T}\frac{\sin(\pi(1-\alpha)u)+4\alpha u\cos(\pi(1+\alpha)u)}{\pi u[1-(4\alpha u)^2]}.$$

For $\alpha=0$, use $q(t)=\operatorname{sinc}(t/T)/\sqrt T$. Removable limits for $\alpha>0$ are

$$q(0)=\frac1{\sqrt T}\left[1+\alpha\left(\frac4\pi-1\right)\right],$$

$$q\left(\pm\frac{T}{4\alpha}\right)=\frac{\alpha}{\sqrt{2T}}
\left[\left(1+\frac2\pi\right)\sin\frac\pi{4\alpha}
+\left(1-\frac2\pi\right)\cos\frac\pi{4\alpha}\right].$$

This energy convention changes the units carried by the symbol coefficient; scaling $q$ and inversely scaling $a[k]$ leaves the waveform unchanged. The MATLAB model instead normalizes its finite discrete taps to $\sum_n|q[n]|^2=1$, so the matched-pair central sample is exactly 1 in that discrete model. Do not confuse unit energy with unit peak height or unit DC gain.

Let the channel be flat unity gain, timing/carrier phase known, and the receiver matched to the transmit pulse. For decision delay $\tau_0$,

$$H_r(f)=C H_{RRC}^*(f)e^{-j2\pi f\tau_0},$$

$$H_{total}(f)=C|H_{RRC}(f)|^2e^{-j2\pi f\tau_0}.$$

After removing known delay and gain, this gives the requested relationship

$$\boxed{H_{total}(f)=|H_{RRC}(f)|^2=G_{RC}(f)}$$

under the stated spectral normalization. An RRC pulse **alone** generally has nonzero neighboring symbol-grid values; the matched cascade produces the Nyquist RC pulse. A distorted channel adds its factor $H_c(f)$, so two nominal RRC filters no longer automatically guarantee zero ISI. Finite spans and coefficient quantization also leave residual errors. [MathWorks' raised-cosine documentation](https://www.mathworks.com/help/signal/ref/rcosdesign.html) describes finite, unit-energy RRC design and why a finite pair approximates rather than exactly equals an ideal RC.

```mermaid
flowchart LR
    A[Symbols a at Rs] --> U[Insert zeros: L samples per symbol]
    U --> TX[Transmit RRC FIR]
    TX --> DAC[DAC and analog reconstruction]
    DAC --> CH[Channel and noise]
    CH --> ADC[Analog front end and ADC]
    ADC --> RX[Receive matched RRC FIR]
    RX --> EQ[Channel compensation if required]
    EQ --> TIM[Timing phase and decimation to symbol rate]
    TIM --> DEC[Symbol decisions]
```

The continuous pulse includes the analog DAC/reconstruction and receiver responses in a real design. An oversampled FIR model alone is not an end-to-end analog implementation. For a symmetric FIR of $N_h$ odd taps, group delay is $(N_h-1)/2$ samples. Two identical 129-tap filters at eight samples/symbol contribute $64+64=128$ samples = 16 symbols. At $R_s=1$ Msymbol/s and $F_s=8$ Msample/s, that is 16 μs before any extra channel, synchronization, or pipeline delay. See [MathWorks' group-delay discussion](https://www.mathworks.com/help/comm/ug/group-delay.html) for alignment conventions.

### 11.8 Matched Filtering: Correlation and Maximum Sampled SNR

A matched filter accumulates received energy according to the shape expected for one pulse. If positive and negative pulse lobes are known, reversing and conjugating that pattern aligns their contributions at one output time. For received pulse template $q(t)$ and decision time $\tau_0$, use

$$h_{MF}(t)=Cq^*(\tau_0-t).$$

Convolution at $\tau_0$ then becomes

$$y(\tau_0)=C\int r(t)q^*(t)\,dt,$$

which is a correlation/inner product with the template. For a real pulse of energy $E_q=\int|q(t)|^2dt$ and a symbol amplitude $A$, the noiseless matched output has magnitude $|CA|E_q$.

**SNR derivation.** Assume real additive white Gaussian noise with two-sided PSD $N_0/2$ at the filter input, one isolated known pulse, and a linear receive filter $h(t)$ of finite energy. At decision time $\tau_0$, signal amplitude and output noise variance are

$$y_s(\tau_0)=A\int h(t)q(\tau_0-t)\,dt,\qquad
\sigma_w^2=\frac{N_0}{2}\int|h(t)|^2dt.$$

The white-noise variance follows by substituting $E[n(t)n(u)]=(N_0/2)\delta(t-u)$ into the double integral for filtered-noise power. Apply Cauchy–Schwarz:

$$\left|\int h(t)q(\tau_0-t)\,dt\right|^2
\le\left(\int|h(t)|^2dt\right)\left(\int|q(\tau_0-t)|^2dt\right)
=\left(\int|h|^2\right)E_q.$$

Therefore

$$\mathrm{SNR}_{sample}=\frac{|y_s(\tau_0)|^2}{\sigma_w^2}
\le\frac{2|A|^2E_q}{N_0},$$

with equality when $h(t)$ is proportional to $q^*(\tau_0-t)$. Gaussianity supports the usual detection interpretation; the linear SNR inequality itself only needs the specified white-noise covariance. Complex-baseband conventions can use a different PSD factor, so state whether $N_0/2$ is per real dimension before comparing formulas.

```mermaid
flowchart LR
    REF[Known received pulse q] --> REV[Time reverse conjugate and add causal delay]
    REV --> COEF[Matched-filter coefficients]
    R[Received samples with noise] --> FIR[FIR correlation accumulator]
    COEF --> FIR
    FIR --> T[Sample at expected correlation peak]
    T --> TEST[Decision statistic or detection threshold]
```

For a nonflat channel, the SNR-optimal template is the **received** pulse $q=p*h_c$, not necessarily the undistorted transmit pulse. Its matched autocorrelation can still have nonzero off-center symbol samples. Matched filtering maximizes isolated-pulse sampled SNR in white noise; it is not an inverse-channel operation and does not alone eliminate arbitrary ISI. Colored noise generally requires whitening or a spectrum-weighted matched receiver. In radar, correlation with a transmitted/expected echo waveform detects delays and supports pulse compression; autocorrelation width and sidelobes affect resolution and weak-target masking. Doppler mismatch changes that correlation, as anticipated by the [radar Fourier discussion](#mf5-fourier-analysis-in-audio-receivers-and-radar).

### 11.9 Eye Diagrams: Building and Reading the Overlay

An eye diagram overlays many short received-waveform segments aligned to a common symbol clock, typically covering two symbol periods. Different neighboring symbol patterns draw different trajectories. It is a compact way to inspect timing and amplitude margins without displaying the entire bit stream. The [Keysight eye-diagram description](https://helpfiles.keysight.com/csg/89600B/Webhelp/Subsystems/gui/content/dlg_trfmt_eye_digdemod.htm) emphasizes the symbol-clock alignment and effects of ISI, noise, and jitter.

To construct the MATLAB eyes here: determine the known combined filter delay $D$ samples, choose a steady-state symbol center $i_m=1+D+mL$ (one-based indexing, $L$ samples/symbol), extract $y[i_m-L:i_m+L]$, and overlay against relative time $[-T,T]$. Time zero in each trace is the nominal decision instant. Exclude startup/tail symbols so partial convolution records do not masquerade as steady-state eye closure. The demo assumes known timing; an operational receiver must estimate it.

| Eye feature | Physical interpretation | Qualification |
|---|---|---|
| Vertical opening / eye height | Separation between upper/lower symbol clouds at a chosen sampling phase | More opening gives noise margin; a standard measurement needs specified probabilities, thresholds and normalization |
| Horizontal opening / eye width | Time interval with adequate decision margin | Indicates timing tolerance; depends on voltage threshold and statistical measurement method |
| Vertical thickness | Additive noise, amplitude variation, and data-dependent offsets | ISI can create multiple deterministic levels even without noise |
| Horizontal spread near crossings | Timing jitter and pattern-dependent crossing shifts | Bandwidth distortion can create deterministic timing shifts; this is not all random oscillator jitter |
| Eye center / sampling instant | A phase chosen to separate decision levels robustly | Usually near maximal opening after equalization, not necessarily the transmitter's nominal bit boundary |
| Eye closure | Reduced separation from ISI, noise, timing errors, or distortion | A finite plot does not establish BER or all rare-event tails |

For the noiseless binary channel $y[m]=a[m]+\beta a[m-1]$, $0\le\beta<1$, positive samples are $1\pm\beta$, negative samples are $-1\pm\beta$. The nominal-center opening is $2(1-\beta)$: 2 at $\beta=0$, 1.4 at 0.3, and 0.6 at 0.7. At $\beta=1$ the levels touch at zero; at $\beta>1$ the two symbol classes overlap at that chosen phase. Another timing phase or a receiver using channel memory can change the situation. The eye is a diagnostic, not a proof that the information is unrecoverable.

Timing jitter moves trajectories horizontally; a small timing error also produces vertical error approximately $y'(t)\Delta t$, strongest on steep transitions. Additive noise tends to thicken traces vertically. ISI changes the set of trajectories with neighboring data. These effects can coexist and must not be assigned from a single visual feature without controlled measurements. Clock recovery, equalization, and eye inspection connect directly to [Lesson 1.10](#1011-recovering-clocks-from-transitions).

### 11.10 Channel Memory and the Z-Transform Equalizer

Use a **symbol-spaced** channel, with one sample per symbol and zero initial state:

$$H_c(z)=1+0.3z^{-1},\qquad h_c[n]=\delta[n]+0.3\delta[n-1].$$

Then $v[n]=a[n]+0.3a[n-1]$. The $z^{-1}$ term is one **symbol** of delay here, not one second. At $R_s=1$ Msymbol/s its physical delay is 1 μs. The leading tap is the direct path and the delayed tap is a 30% echo. This is the adjacent-symbol example above and uses the [bilateral delay theorem](#mf7-delay-theorem-linearity-and-initial-conditions).

For ideal zero forcing, demand $H_{eq}(z)H_c(z)=1$:

$$\boxed{H_{eq}(z)=\frac1{1+0.3z^{-1}}.}$$

If $\hat a[n]$ is equalizer output, multiplying through yields

$$\hat A(z)+0.3z^{-1}\hat A(z)=V(z),\qquad
\boxed{\hat a[n]=v[n]-0.3\hat a[n-1].}$$

The causal expansion is

$$H_{eq}(z)=\sum_{n=0}^{\infty}(-0.3)^nz^{-n},\qquad |z|>0.3.$$

The pole is $z=-0.3$, strictly inside the unit circle. Its absolute impulse-response sum is $1/(1-0.3)=10/7$, proving causal BIBO stability. Initial conditions matter; a recurrence cannot be started from an unknown previous symbol without a transient. For $a=[1,-1,1,1]$ and $a[-1]=0$, channel output is $[1,-0.7,0.7,1.3]$. Starting $\hat a[-1]=0$ gives $\hat a[0]=1$, $\hat a[1]=-0.7-0.3(1)=-1$, $\hat a[2]=0.7-0.3(-1)=1$, and $\hat a[3]=1.3-0.3(1)=1$.

With added noise $e[n]$ at the channel output, equalization gives $\hat A=A+H_{eq}E$, not a noiseless reconstruction. On the unit circle,

$$|H_{eq}(e^{j\Omega})|=\frac1{\sqrt{1.09+0.6\cos\Omega}}.$$

DC amplitude gain is $1/1.3\approx0.769231$; Nyquist gain is $1/0.7\approx1.428571$, so high-frequency noise can be amplified. For independent white input noise of variance $\sigma_e^2$, the equalized variance is

$$\sigma_{out}^2=\sigma_e^2\sum_{n=0}^{\infty}0.3^{2n}=\frac{\sigma_e^2}{1-0.09}=\frac{\sigma_e^2}{0.91}.$$

This variance expression assumes white noise at the symbol-rate equalizer input; arbitrary colored receive-filter noise needs its own covariance analysis. This particular inverse is well behaved, but channels with near-null frequencies cause much larger enhancement, and nonminimum-phase channels need a different causal/stable equalization strategy or added delay/approximation. An exact zero cannot be inverted with finite gain. Fixed-point coefficient rounding moves poles/zeros; finite state width, saturation, roundoff, channel estimation error, and initial conditions limit cancellation. A finite FIR truncation of the inverse approximates its infinite tail; a 5-tap inverse has a residual product tap $+0.3^5=0.00243$ at delay 5 in addition to the main delta.

In an $L$-samples/symbol waveform model, the same echo is $H_c(z_s)=1+0.3z_s^{-L}$, where $z_s^{-1}$ is **one waveform sample**. Using `[1,0.3]` directly at $F_s=LR_s$ would instead create a $T/L$ delay and a different physical channel. The MATLAB script deliberately places its echo tap $L$ samples after the direct tap.

```mermaid
flowchart LR
    A[Symbols] --> C[Channel with delayed echo]
    C --> N[Add noise]
    N --> MF[Receiver filtering and timing]
    MF --> EQ[Estimated inverse or MMSE equalizer]
    EQ --> DET[Symbol decisions]
    TRAIN[Training symbols and channel estimate] --> EQ
    DET --> FB[Store previous decisions and form delayed cancellation]
    FB --> DET
```

The optional feedback branch indicates a different decision-feedback architecture; its cancellation is detailed below. A zero-forcing linear inverse and a decision-feedback equalizer are not identical merely because both can be written as recurrences.

### 11.11 Mitigating ISI and Practical Pulse-Shaping Hardware

| Method | What it changes | Benefit and limitation |
|---|---|---|
| Transmit pulse shaping | $p(t)$ and its spectral support | Controls emitted bandwidth and enables a designed Nyquist cascade; cannot compensate every unknown channel by itself |
| Matched filtering | Receiver correlation template | Maximizes isolated-pulse sampled SNR under white-noise assumptions; may leave channel-induced ISI |
| Linear equalization / channel compensation | Effective channel impulse response | Zero forcing cancels estimated ISI but enhances noise; MMSE balances residual ISI against noise using a noise/channel model |
| Lower symbol rate | Increases $T$ relative to channel memory | More settling time and potentially less sampled interference; reduces throughput unless other parameters change |
| Decision-feedback equalization (DFE) | Subtracts estimated postcursor interference using previous decisions | Avoids feeding back noisy analog estimates, but wrong decisions can propagate errors |
| Sequence detection | Uses channel memory to compare candidate symbol sequences | Can handle intentional/nonzero ISI; complexity grows with alphabet size and channel memory |

For the known one-postcursor model, a simple DFE forms $d[n]=v[n]-0.3\hat a[n-1]$, then slices $\hat a[n]=\operatorname{sign}(d[n])$ for binary symbols. This differs from the linear inverse, which feeds back the unsliced equalizer output. With correct prior decisions, postcursor cancellation removes the echo; a wrong prior decision produces a cancellation error. A feedforward stage may also be required for precursor ISI or noise shaping. Maximum-likelihood sequence estimation can compare complete candidate sequences using the estimated channel and noise model rather than decide each sample in isolation. These are introductions, not implemented receiver claims.

```mermaid
flowchart LR
    A[Symbol coefficients] --> U[Upsample by L]
    U --> FIR[Transmit FIR pulse shaping]
    FIR --> LINK[DAC analog chain and channel]
    LINK --> RF[Receiver filter and compensation]
    RF --> PHASE[Select timing phase]
    PHASE --> DS[Downsample to symbol rate]
    DS --> D[Decisions and decoding]
```

A zero-insertion upsampler followed by an interpolation FIR evaluates overlapping pulses at a higher waveform rate. Polyphase implementations reorganize the same computation without explicitly multiplying inserted zeros. At the receiver, keep sufficient sample rate for timing estimation and anti-alias filtering before symbol-rate reduction. Symbol-rate decimation is appropriate only after the receive filter and sampling phase have been designed.

```mermaid
flowchart LR
    IN[Parallel symbols and valid] --> FIFO[Clock-domain FIFO]
    FIFO --> POLY[Polyphase pulse-shaping FIR]
    COEF[Quantized coefficients and scaling] --> POLY
    CLK[Clock and sample-enable schedule] --> POLY
    POLY --> DAC[DAC interface and physical link]
    DAC --> ADC[ADC interface]
    ADC --> RX[Matched FIR and optional equalizer]
    RX --> TIM[Timing phase tracker and sample selection]
    TIM --> SLICE[Symbol slicer with aligned valid]
    SLICE --> OUT[Recovered symbols and frame logic]
```

FPGA registers implement sample delays, multipliers/DSP blocks implement FIR gains, and adders accumulate taps, as developed in [MF.11](#mf11-from-delay-equations-to-synthesizable-fpga-logic). Accumulators require enough headroom for sums; coefficients require defined fractional scaling and rounding. Saturation and overflow alter the linear model. Sample-valid signals and interpolation/decimation schedules must align with the signal path and any pipeline latency. A physical clock edge is not always a new symbol, and treating a waveform-sample delay as a symbol delay changes the implemented channel/filter.

### 11.12 MATLAB Demonstration and Delay Bookkeeping

Run [communication_examples/pulse_shaping_isi_demo.m](communication_examples/pulse_shaping_isi_demo.m) from the project root:

```matlab
run('communication_examples/pulse_shaping_isi_demo.m')
```

The script uses **base MATLAB**, including explicit analytic RC/RRC formulas and manual eye overlays. It does not require `rcosdesign`, `upfirdn`, or `eyediagram`; Communications Toolbox and Signal Processing Toolbox are not dependencies. The local RRC function handles $\alpha=0$, $t=0$, and $t=\pm T/(4\alpha)$ without division by zero, truncates to a stated span, then normalizes discrete tap energy. These educational finite filters are not certified spectral-mask implementations.

The deterministic experiment uses a fixed PRNG seed, binary-to-polar mapping, $R_s=1$ Msymbol/s, eight samples/symbol, and 16-symbol RRC span. Each filter has 129 taps and 64 samples of delay; transmitter plus matched receiver gives 128 samples. Full convolutions flush the tails. Symbol $k$ is compared at MATLAB index $1+128+kL$; guard symbols at both ends are excluded from statistics and eye traces. The channel echo has amplitudes $\beta=0,0.3,0.7,1.2$ and delay exactly $L=8$ samples. The known leading-path timing reference is kept fixed even when a stronger echo could favor another timing phase.

Plots include rectangular pulse broadening, analytic RC spectra/time pulses for $\alpha=0,0.25,0.5,1$, finite RRC/matched-pair impulse responses, roll-off eye comparisons, increasingly distorted eyes, and received-symbol comparisons. Noise-free comparisons isolate ISI; a separate fixed-amplitude additive white sample-noise realization illustrates vertical eye thickness. The noise standard deviation is specified per waveform sample before the receive filter, not as an assumed $E_b/N_0$. A unit-energy discrete receive filter preserves that white input-noise variance at an interior output sample while generally correlating adjacent waveform samples. The receiver remains matched to the transmit RRC rather than redesigned for every distorted channel. This intentionally exposes the fact that a nominal matched pair alone cannot remove channel ISI.

The script also applies the stable inverse for the $\beta=0.3$ symbol-spaced case and reports finite-record errors. Any reported decision-mismatch fraction is a property of that finite record and known timing, not a validated BER curve. It does not simulate timing acquisition/jitter, DFE, sequence detection, fixed-point FPGA arithmetic, analog DAC/ADC imperfections, or standard compliance. Actual execution status is recorded in the update log; the existence of MATLAB code is not evidence that its plots ran.

### 11.13 Pulse Comparison and Key Formula Sheet

| Pulse/filter | Ideal support and sampled property | Main strength | Practical limitation |
|---|---|---|---|
| Full-symbol rectangle | Time limited; sinc spectrum with first positive null $R_s$ | Simple hold generation; no overlap before channel distortion | Infinite spectral extent; bandwidth limiting can introduce ISI |
| Ideal sinc overall pulse | Spectrum confined to $\lvert f\rvert \le R_s/2$; zeros at nonzero $nT$ | Minimum-bandwidth zero ISI | Infinite duration, slow tails, no exact finite-delay causal realization |
| Ideal RC overall pulse | One-sided support $(1+\alpha)R_s/2$; Nyquist zeros | Excess bandwidth for smoother spectrum/faster tails | Infinite duration; implementation/channel errors perturb the design |
| One ideal RRC filter | Same support as RC; generally not a Nyquist pulse alone | Spectral factor for energy-matched transmitter/receiver pair | Requires the designed cascade and gain/delay normalization |
| Finite RRC matched pair | Approximately RC with finite latency | Practical interpolation and receive filtering | Residual sampled ISI and stopband leakage depend on span, roll-off, sampling and coefficients |
| Channel-matched filter | Autocorrelation of actual received pulse after matching | Maximum isolated-pulse SNR in white noise | Not necessarily zero-ISI; colored noise changes the optimum |

| Concept | Equation | Essential assumption |
|---|---|---|
| Symbol interval/rate | $R_s=1/T$ | One symbol per $T$ seconds |
| Transmit waveform | $s(t)=\sum_k a[k]p(t-kT)$ | Linear modulation with specified pulse normalization |
| Overall pulse | $g=p*h_c*h_r$ | LTI transmit/channel/receive model |
| Sample decomposition | $y[m]=a[m]g(0)+\sum_{k\ne m}a[k]g((m-k)T)+w[m]$ | Known bulk delay removed and correct timing grid |
| Nyquist time criterion | $g(nT)=\delta[n]$ | Unit desired gain, noiseless zero ISI |
| Nyquist spectral criterion | $\sum_\ell G(f-\ell/T)=T$ | Same CTFT convention and normalization |
| Minimum one-sided bandwidth | $B\ge R_s/2$ | Ideal strict bandlimit and Nyquist signaling |
| Ideal sinc | $g(t)=\operatorname{sinc}(t/T)$ | Rectangular Nyquist spectrum |
| Raised-cosine bandwidth | $B=(1+\alpha)R_s/2$; $2B=(1+\alpha)R_s$ | One-sided versus total two-sided support |
| Raised-cosine pulse | $g_{RC}(t)=\operatorname{sinc}(t/T)\cos(\pi\alpha t/T)/[1-(2\alpha t/T)^2]$ | Use limits at removable singularities |
| RRC matched cascade | $H_{total}=\lvert H_{RRC}\rvert ^2$ | Flat channel, conjugate matching, delay/gain removed |
| Matched filter | $h(t)=Cq^*(\tau_0-t)$ | Match actual received pulse; white-noise optimum |
| Maximum sampled SNR | $2\lvert A\rvert ^2E_q/N_0$ | Real AWGN with two-sided PSD $N_0/2$ |
| FIR pair delay | $D=(N_h-1)$ waveform samples for two identical odd-length FIRs | Each contributes $(N_h-1)/2$; channel adds its own delay/distortion |
| Echo inverse | $H_{eq}=1/(1+0.3z^{-1})$ | Symbol-spaced delay, causal ROC $\lvert z\rvert >0.3$ |
| Echo-eye height | $2(1-\beta)$ | Binary $\pm1$, noiseless nominal phase, $0\le\beta<1$ |

### 11.14 Examination Questions with Worked Solutions

1. **Why does a rectangle have infinite spectral extent?** Integrating the unit rectangle on $[0,T)$ gives $P(f)=T\operatorname{sinc}(fT)e^{-j\pi fT}$. Its zeros are isolated values $m/T$, while nonzero sidelobes continue at arbitrarily large frequency. A first null at $R_s$ therefore is not a strict band edge.

2. **Derive the sampled desired/ISI/noise separation.** Form $s=\sum a[k]p(t-kT)$, convolve with channel and receive filters to define $g=p*h_c*h_r$, and add filtered noise $w=n*h_r$. Sampling gives $y[m]=\sum_k a[k]g((m-k)T)+w[m]$. Splitting off $k=m$ yields the desired term $a[m]g(0)$ and the sum of all $k\ne m$ interference terms.

3. **Calculate adjacent-symbol interference.** If $g(0)=1$, $g(T)=0.3$, current symbol is −1 and previous is +1, noiseless output is $-1+0.3=-0.7$. If previous is −1, it is $-1-0.3=-1.3$. Both represent the same current symbol; different histories change its noise margin.

4. **Include a precursor.** For $g(-T)=0.2$, $g(T)=0.3$, $a[m]=1$, previous $-1$, next $+1$, the sample is $1+(-1)(0.3)+(+1)(0.2)=0.9$. The next symbol appears because the centered overall pulse has a precursor, not because a causal hardware system knows future physical data without latency.

5. **Can overlapping pulses have zero ISI?** Yes. For $g(t)=\operatorname{sinc}(t/T)$, many shifted pulses overlap between symbols, but $g((m-k)T)=0$ whenever $k\ne m$. The sampled sum reduces to $a[m]$ under correct timing. Pulse duration alone is not the zero-ISI condition.

6. **Calculate RC bandwidths at 1 Msymbol/s.** For $\alpha=0,0.25,0.5,1$, $B=(1+\alpha)10^6/2$ gives 0.5, 0.625, 0.75 and 1 MHz one-sided. Total two-sided widths are 1, 1.25, 1.5 and 2 MHz. The corresponding excess-bandwidth fractions are 0%, 25%, 50% and 100%.

7. **Calculate a second RC example.** At $R_s=2$ Msymbol/s and $\alpha=0.25$, $T=0.5$ μs, $B=1.25$ MHz and $2B=2.5$ MHz. These widths refer to real baseband support; translating onto a real RF carrier requires a separately stated passband convention.

8. **Select roll-off for a bandwidth constraint.** At 1 Msymbol/s and available one-sided $B=700$ kHz, solve $(1+\alpha)/2\le0.7$, giving $\alpha\le0.4$. A 0.25 design fits the ideal support, while 0.5 needs 750 kHz and exceeds it. Implementation guard margins can make the usable limit smaller.

9. **Evaluate the apparent RC singularity.** For $\alpha=1$, at $t=T/2$ the direct formula has $0/0$. The limit is $(\pi/4)\operatorname{sinc}(1/2)=(\pi/4)(2/\pi)=1/2$. It is not infinity. At integer $t=T$ the pulse is zero, as required.

10. **Account for RRC filter delay.** With 16-symbol span and eight samples/symbol, each FIR has $16\times8+1=129$ taps and delay 64 samples. Two filters delay by 128 samples = 16 symbols = 16 μs at 1 Msymbol/s. The first symbol's nominal receiver center is MATLAB index $1+128=129$ when the input begins at index 1.

11. **Explain why an RRC transmitter alone is insufficient.** Its pulse is a spectral square root rather than the complete RC Nyquist response. A flat channel and conjugate-matched RRC receiver give $H_T H_T^*=|H_T|^2=G_{RC}$ after delay/gain normalization. A nonflat channel adds $H_c$ and can spoil the zero-ISI samples.

12. **Derive and apply the inverse echo equalizer.** For $v[n]=a[n]+0.3a[n-1]$, demand $H_{eq}H_c=1$, so $H_{eq}=1/(1+0.3z^{-1})$. The recurrence is $\hat a[n]=v[n]-0.3\hat a[n-1]$. Channel samples $[1,-0.7,0.7,1.3]$ recover $[1,-1,1,1]$ from zero state by direct substitution.

13. **Quantify equalizer noise enhancement.** The inverse impulse response is $(-0.3)^nu[n]$, so independent white sample noise of variance $\sigma^2$ produces variance $\sigma^2\sum_n0.09^n=\sigma^2/0.91\approx1.098901\sigma^2$. This is not the same as its worst-frequency power gain, $1/0.7^2\approx2.040816$.

14. **Compute eye height for a delayed echo.** With $\pm1$ symbols and $\beta=0.7$, positive decision samples are 0.3 or 1.7 and negative samples −1.7 or −0.3. The noiseless nominal-phase eye height is $0.3-(-0.3)=0.6$. Noise and timing errors reduce the available margin further.

15. **State the matched-filter SNR assumptions.** For a real isolated received pulse of energy $E_q$, amplitude $A$, and real white noise with two-sided PSD $N_0/2$, Cauchy–Schwarz gives maximum sampled SNR $2A^2E_q/N_0$ with $h=Cq^*(\tau_0-t)$. If $A=1$, $E_q=1$, and $N_0=0.2$ in consistent normalized units, the limit is 10, or 10 dB. Colored noise or intersymbol interference requires additional analysis; this calculation does not prove zero ISI.

### 11.15 Common Misconceptions and Revision Summary

| Misconception | Correction |
|---|---|
| Pulse overlap always causes ISI | ISI is determined by off-center samples on the decision grid; overlap between grid points can be harmless |
| An ideal rectangle is bandlimited at its first null | Sidelobes extend infinitely; a null is not a support edge |
| Nyquist bandwidth is always the bit rate | The ideal lower bound is one-sided $R_s/2$ for the stated baseband model; bit rate can differ from symbol rate |
| Zero-ISI criterion guarantees error-free reception | Noise, timing errors, finite filters, nonlinearities, and channel mismatch can still cause errors |
| Sinc is practical because it has simple zeros | Exact sinc needs infinite duration and cannot be realized with finite delay |
| More roll-off means more data at the same symbol rate | It increases excess bandwidth; source rate is unchanged |
| An RRC filter is itself generally zero-ISI | The intended matched pair gives the RC overall response under flat-channel assumptions |
| Matched filtering is the same as channel inversion | It correlates for sampled SNR; it may leave ISI |
| An inverse equalizer removes channel noise | It filters noise and can enhance it, especially near channel nulls |
| One $z^{-1}$ is always one symbol | It is one sample at the modeled rate; an oversampled symbol delay is $z^{-L}$ |
| Filter delay can be ignored in symbol comparison | Correct pulse centers, full convolution tails and guard intervals are essential |
| Eye height/width are universal numbers from any plot | Definitions depend on phase, thresholds, normalization and statistical measurement criteria |
| An open simulated eye proves a production BER | A finite idealized overlay omits rare events and many physical impairments |

**Revision:** represent the waveform as shifted pulses, convolve through the channel and receive filter, remove known bulk delay, and inspect the resulting symbol-grid samples. Zero ISI means the overall pulse equals a discrete impulse on that grid; it does not require nonoverlapping pulses. Ideal sinc achieves the minimum one-sided $R_s/2$ bandwidth with infinite duration. Raised cosine spends fractional excess bandwidth $\alpha$ to smooth the spectrum and improve time localization; an ideal matched RRC pair realizes that overall response under a flat channel. Matched filtering maximizes isolated-pulse SNR in white noise, while equalization addresses channel memory with noise/complexity tradeoffs. Eyes expose amplitude and timing margins, and meaningful simulations align delays, exclude transients, state noise normalization, and distinguish finite FIR approximations from ideal responses. Next lessons introduce carrier/keyed signaling: ASK, FSK, PSK, QPSK, and QAM.

## Lesson 1.12 — Digital Modulation

This chapter extends [line coding](#chapter-10--line-coding-and-clock-recovery-lesson-110) and [pulse shaping](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams) to carrier-based communication. Prerequisites are [complex numbers and phasors](#mf1-complex-numbers-geometry-and-eulers-formula), [sinusoids](#mf2-sinusoids-sampling-and-positive-and-negative-frequencies), and [Fourier analysis](#mf3-fourier-series-and-the-continuous-time-fourier-transform). The mappings below are explicit educational conventions, not claims of bit-exact compatibility with every radio standard.

### 12.1 Why Modulate? Baseband, Passband, and Symbols

A digital message is abstract bits; the physical channel transports a waveform. A wired baseband link may directly carry shaped voltage pulses. A radio normally translates that information to a carrier band suitable for its antenna, allocated spectrum, propagation path, and receiver filters. Carrier modulation also allows frequency-separated users. Digital modulation selects waveform parameters from a finite alphabet: amplitude for ASK, frequency for FSK, phase for PSK, or combinations of amplitude and phase for QAM.

For $s(t)=A_c\cos(2\pi f_ct+\phi)$, $t$ is seconds, $A_c$ is peak carrier amplitude (volts in a voltage model), $f_c$ is carrier frequency in Hz, and $\phi$ is phase in radians. A **baseband** representation describes variations around zero frequency; a **passband** signal occupies a band around a nonzero carrier. The physical RF waveform is real even when its baseband representation is complex. Carrier frequency is not bit rate, symbol rate, or occupied bandwidth.

Line coding maps data to constrained baseband levels/transitions. A symbol mapper instead groups bits into an alphabet; pulse shaping converts those symbols into a waveform; carrier modulation translates it. These functions can be combined in hardware but answer different questions. For example, QPSK symbols need not first be Manchester-encoded, and a PCM word does not imply one particular RF modulation. Scrambling, error correction, mapping, pulse shaping, and upconversion must be stated separately.

```mermaid
flowchart LR
    SRC[Source bits or PCM words] --> FEC[Optional framing scrambling and FEC]
    FEC --> GROUP[Group k coded bits]
    GROUP --> MAP[M-symbol mapper]
    MAP --> SHAPE[Pulse shaping and interpolation]
    SHAPE --> UP[I-Q upconversion]
    UP --> DAC[DAC and analog filtering as required]
    DAC --> RF[RF amplifier and antenna or cable]
```

This is a conceptual digital-upconversion path; an analog I/Q mixer places DACs before RF mixing instead. Transmitter power, filtering, synchronization, and channel quality remain necessary even when the mapper is logically correct.

### 12.2 Alphabet Size, Raw Rate, and Payload Throughput

A group of $k$ binary digits has two independent choices in each position, so it has $2\times2\times\cdots\times2=2^k$ possible words. A one-to-one fixed-length mapping using every symbol therefore requires

$$\boxed{M=2^k,\qquad k=\log_2M.}$$

Here $M$ is constellation/alphabet size, dimensionless, and $k$ is mapped bits/symbol. For non-power-of-two alphabets, $\log_2M$ is not automatically an integer number of fixed input bits; unused points, variable-length mapping, or other coding is needed. For uniform symbol interval $T$ seconds, symbol rate $R_s=1/T$ symbols/s, and fixed $k$,

$$\boxed{R_{b,raw}=\frac{k\ \mathrm{bits}}{T\ \mathrm{s}}=kR_s.}$$

A baud is a symbol/s. With FEC code rate $R_c$ information bits per coded bit and aggregate useful-data fraction $\eta_o$ after other overhead, a simple single-stream budget is

$$R_{payload}=\eta_oR_c kR_s.$$

Specify whether pilots, preambles, cyclic prefixes, headers, and retransmissions are included in $\eta_o$; do not count the same overhead twice. For adaptive/packet systems these quantities may be time averages rather than a constant rate.

| Mapping | $M$ | $k$ (bits/symbol) | Raw rate at $R_s=1$ Msymbol/s |
|---|---|---|---|
| BPSK | 2 | 1 | 1 Mbit/s |
| QPSK | 4 | 2 | 2 Mbit/s |
| 16-QAM | 16 | 4 | 4 Mbit/s |
| 64-QAM | 64 | 6 | 6 Mbit/s |
| 256-QAM | 256 | 8 | 8 Mbit/s |
| 1024-QAM | 1024 | 10 | 10 Mbit/s |

For 16-QAM at 1 Msymbol/s, rate $R_c=3/4$ and $\eta_o=0.8$ give useful throughput $0.8(3/4)(4\times10^6)=2.4$ Mbit/s, although the mapper handles 4 Mbit/s. Increasing $M$ adds bits/symbol, not extra symbols per second.

### 12.3 Complex Baseband and Constellation Geometry

Write a symbol as $a_m=I_m+jQ_m$, where $I_m,Q_m$ are real coordinates and $j^2=-1$. A **constellation** plots the allowed $a_m$ in the complex plane at ideal decision times. It is not the complete trajectory of a pulse-shaped waveform between decisions. Cartesian-to-polar conversion gives

$$|a_m|=\sqrt{I_m^2+Q_m^2},\qquad \theta_m=\operatorname{atan2}(Q_m,I_m),\qquad a_m=|a_m|e^{j\theta_m}.$$

For $a=3-j$, magnitude is $\sqrt{10}$ and phase is $-\tan^{-1}(1/3)\approx-18.4349^\circ$. Magnitude zero has no defined phase. These coordinates may represent normalized energy-basis coefficients rather than literal DAC-pin volts.

Let $q(t)$ be a shaping pulse and $T=1/R_s$. The complex envelope is

$$u(t)=\sum_m a_mq(t-mT)=I(t)+jQ(t).$$

For real $q$, $I(t)=\sum_m I_mq(t-mT)$ and $Q(t)=\sum_m Q_mq(t-mT)$. From Euler's identity,

$$\begin{aligned}
s(t)&=\Re\{u(t)e^{j2\pi f_ct}\}\\
&=\Re\{(I+jQ)(\cos(2\pi f_ct)+j\sin(2\pi f_ct))\}\\
&=\boxed{I(t)\cos(2\pi f_ct)-Q(t)\sin(2\pi f_ct).}
\end{aligned}$$

The minus sign follows from this $e^{+j2\pi f_ct}$ convention. Other definitions can reverse Q, but transmitter, receiver, and constellation labels must agree. For a constant symbol this is $|a|\cos(2\pi f_ct+\theta)$: I/Q jointly control amplitude and phase.

**Energy normalization matters.** The displayed voltage-envelope convention has average RF power $(E[I^2]+E[Q^2])/(2R)$ across resistance $R$, assuming carrier/envelope separation. An energy-preserving normalized convention uses $s_E(t)=\sqrt2\Re\{u(t)e^{j2\pi f_ct}\}$ into a normalized 1 Ω load. Equivalently, orthonormal signal-space basis functions can absorb this factor. Constellation energies and BER calculations below use those unit-energy basis coordinates, not the integral of an unscaled cosine voltage without its factor of two.

![Unit-average-energy BPSK, QPSK, 16-QAM and 64-QAM constellations](communication_examples/digital_modulation_constellations.png)

This figure is a Python-generated plot of analytical constellation coordinates, not measured radio data. Binary labels match the mappings defined below; 64-QAM labels are omitted for readability. All panels use average symbol energy 1, so denser alphabets visibly have smaller minimum spacing.

### 12.4 Orthogonal I/Q Carriers and Receiver Recovery

For a rectangular symbol interval $[0,T)$ and integer $f_cT$, define

$$\phi_I(t)=\sqrt{2/T}\cos(2\pi f_ct),\qquad
\phi_Q(t)=-\sqrt{2/T}\sin(2\pi f_ct).$$

Their squared integrals are 1. The cross integral vanishes because

$$\int_0^T\phi_I(t)\phi_Q(t)\,dt=-\frac1T\int_0^T\sin(4\pi f_ct)\,dt=0.$$

Thus $s_m(t)=I_m\phi_I(t)+Q_m\phi_Q(t)$ has energy $I_m^2+Q_m^2$, and projections onto each basis independently recover its coefficient in the noiseless synchronized case. Shaped-pulse implementations use matched filters and appropriate normalization rather than assuming every arbitrary finite window has exact carrier orthogonality.

```mermaid
flowchart LR
    B[Bits] --> M[Map to I and Q coefficients]
    M --> PI[I pulse-shaping filter]
    M --> PQ[Q pulse-shaping filter]
    PI --> MI[Multiply by cosine carrier]
    PQ --> MQ[Multiply by negative sine carrier]
    LO[Common oscillator and quadrature generation] --> MI
    LO --> MQ
    MI --> SUM[Sum I and Q paths]
    MQ --> SUM
    SUM --> S[Real passband waveform]
```

For the unscaled envelope equation, multiply $s(t)$ by $2\cos(2\pi f_ct)$ and low-pass filter. The desired term is $I(t)$, while double-frequency terms are rejected. Multiplying by $-2\sin(2\pi f_ct)$ similarly gives $Q(t)$. This follows from $2\cos^2\theta=1+\cos2\theta$, $2\sin^2\theta=1-\cos2\theta$, and $2\sin\theta\cos\theta=\sin2\theta$.

```mermaid
flowchart LR
    R[Received real passband signal] --> CI[Mix with twice cosine]
    R --> CQ[Mix with negative twice sine]
    LO[Recovered carrier frequency and phase] --> CI
    LO --> CQ
    CI --> LI[I low-pass and matched filter]
    CQ --> LQ[Q low-pass and matched filter]
    LI --> TS[Timing selection and complex samples]
    LQ --> TS
    TS --> D[Equalize and detect constellation points]
```

A carrier phase error rotates the recovered constellation; a frequency error causes continuing rotation. I/Q gain or phase mismatch distorts the axes and can create image leakage. Recovering carrier phase and symbol timing are different estimation problems. The AWGN theory later assumes both are correct, along with the [zero-ISI matched-pulse conditions](#117-root-raised-cosine-splitting-and-receiver-architecture).

### 12.5 ASK and On-Off Keying

Binary amplitude-shift keying selects two carrier amplitudes. For one symbol interval, $s_b(t)=A_b\cos(2\pi f_ct+\phi)$ with amplitudes $A_0,A_1$. **On-off keying (OOK)** chooses $A_0=0$, $A_1=A$. The carrier is absent for zero and present for one; general binary ASK can use two nonzero amplitudes.

For `10110010` and OOK high amplitude $A=2$ V, the amplitude sequence is `[2,0,2,2,0,0,2,0]` V. These are carrier amplitudes, not a constant 2 V DC level over each one bit. Pulse shaping or controlled switching limits spectral splatter from abrupt amplitude changes.

```mermaid
flowchart LR
    B[Binary data] --> A[Select A0 or A1 amplitude]
    A --> P[Shape amplitude transitions]
    P --> MULT[Multiply amplitude by carrier]
    LO[Carrier oscillator] --> MULT
    MULT --> RF[ASK or OOK passband signal]
```

A coherent receiver correlates with a phase-aligned carrier/template. In unit-energy real coordinates, equally likely OOK hypotheses are means $0$ and $\sqrt{E_{on}}$ with equal Gaussian variance; the equal-prior threshold is their midpoint $\sqrt{E_{on}}/2$. Different priors, losses, or channel gains change the optimum. A noncoherent envelope/square-law receiver can compare energy without knowing absolute carrier phase, but still needs symbol timing and calibrated thresholds. Its off/on statistics are not two identical scalar Gaussians, so do not reuse the coherent midpoint or BPSK BER without derivation.

Amplitude noise, AGC error, and fading directly perturb the information-bearing dimension; a deep fade can make an on pulse resemble off. OOK can be simple for optical intensity links, RFID/backscatter amplitude changes, and low-complexity remote-control links, though their physical channel models differ. An optical intensity cannot be negative, whereas RF complex-envelope coordinates can. ASK is not automatically the best choice merely because the source data are binary.

### 12.6 BFSK, Continuous Phase, Gaussian FSK, and BLE

Binary frequency-shift keying sends one of two tones, $f_0$ for 0 and $f_1$ for 1. Define center $f_c=(f_0+f_1)/2$, deviation $\Delta f=(f_1-f_0)/2>0$, and **tone separation** $f_1-f_0=2\Delta f$. Deviation and separation are different quantities.

**Example:** at $R_s=1$ Msymbol/s ($T=1$ μs), choose $f_0=9.5$ MHz and $f_1=10.5$ MHz. Here $f_c=10$ MHz, deviation is 0.5 MHz, and separation is 1 MHz. Data `10110010` select `[10.5,9.5,10.5,10.5,9.5,9.5,10.5,9.5]` MHz. This is an illustrative orthogonal-tone design, not a Bluetooth PHY configuration.

For complex tone templates, their normalized cross integral is proportional to

$$\int_0^T e^{j2\pi(f_1-f_0)t}\,dt
=T e^{j\pi(f_1-f_0)T}\operatorname{sinc}((f_1-f_0)T).$$

It is zero for nonzero integer $(f_1-f_0)T$, so separation $1/T$ is a useful orthogonal choice, including unknown-phase I/Q energy detection. Particular fixed-phase real coherent tone sets can permit smaller spacings; a universal minimum cannot be stated without phase, observation interval, and orthogonality conventions.

```mermaid
flowchart LR
    R[Received BFSK] --> B0[Correlator or bandpass branch at f0]
    R --> B1[Correlator or bandpass branch at f1]
    B0 --> E0[Coherent statistic or I-Q energy at f0]
    B1 --> E1[Coherent statistic or I-Q energy at f1]
    E0 --> CMP[Compare appropriate branch likelihoods]
    E1 --> CMP
    CMP --> D[Decoded zero or one]
```

A coherent receiver uses known-phase templates. A noncoherent receiver commonly sums squared I/Q correlations in each branch and compares their energies under equal-energy/equal-prior assumptions. A frequency discriminator instead estimates instantaneous frequency, for example from the phase increment of complex samples; it must account for frequency offset, noise, and phase wrapping. Frequency detection does not remove synchronization requirements or make an arbitrarily weak signal reliable.

Switching between independent oscillators can create phase jumps and spectral splatter. **Continuous-phase FSK (CPFSK)** instead uses

$$s(t)=A\cos\left(2\pi f_ct+\phi_0+2\pi\int_0^t\nu(\tau)\,d\tau\right),$$

where $\nu(t)$ is the baseband frequency deviation in Hz. Integrating frequency makes the phase continuous. For binary deviations $\pm\Delta f$, modulation index is $h=2\Delta f/R_s$. Gaussian FSK smooths the frequency-control waveform with a Gaussian filter; it trades transition bandwidth against controlled memory/ISI. Its $BT$ parameter is filter bandwidth times bit interval under the stated Gaussian-filter convention, not a QAM roll-off factor.

Bluetooth LE's familiar LE 1M/LE 2M PHYs use GFSK; the [Bluetooth SIG LE primer](https://www.bluetooth.com/bluetooth-le-primer/) and [Core 5.4 LE physical-layer specification](https://www.bluetooth.com/wp-content/uploads/Files/Specification/HTML/Core-54/out/en/low-energy-controller/physical-layer-specification.html) describe $BT=0.5$ and nominal modulation index about 0.5. For nominal $h=0.5$, $\Delta f=R_s/4$, so a 1 Msymbol/s example has nominal deviation 250 kHz. Qualification tolerances and coded-PHY bit mapping must follow the specification rather than this simple example. FSK/CPFSK can support efficient nonlinear power amplifiers with suitable constant-envelope implementations, but frequency separation, channel bandwidth, oscillator errors, and receiver complexity are costs. The linear RC bandwidth formula below is not a general FSK bandwidth formula.

### 12.7 BPSK: Antipodal Signals and Coherent Decisions

Binary phase-shift keying chooses two phases separated by $\pi$. This lesson maps bit 0 to phase 0 and bit 1 to phase $\pi$, giving unit-energy coordinates $a=1-2b\in\{+1,-1\}$. This labeling differs from some earlier polar line-code examples; mappings must be declared rather than inferred from a sign.

For `10110010`, phases are `[pi,0,pi,pi,0,0,pi,0]` and signs are `[-1,+1,-1,-1,+1,+1,-1,+1]`. The two signal waveforms are antipodal: $s_1(t)=-s_0(t)$. In a unit-energy basis $\phi(t)$ they are $s_b(t)=\pm\sqrt{E_b}\phi(t)$. Their Euclidean separation is $2\sqrt{E_b}$.

```mermaid
flowchart LR
    B[Bit b] --> MAP[Map to one minus twice b]
    MAP --> P[Pulse shaping]
    P --> TX[Multiply by coherent carrier]
    TX --> CH[Channel and additive noise]
    CH --> COR[Carrier recovery and matched correlation]
    COR --> SAMPLE[Sample decision statistic]
    SAMPLE --> TH[Threshold zero for equal priors]
    TH --> OUT[Positive gives zero and negative gives one]
```

For correct synchronization, equal priors, equal error costs, and AWGN, decide bit 0 if the matched-filter statistic is nonnegative, otherwise 1. An unknown $\pi$ carrier ambiguity swaps all bit labels unless training, differential methods, or framing resolves it. BPSK points have constant symbol magnitude, but an arbitrary linearly pulse-shaped BPSK waveform need not have constant envelope between symbols.

### 12.8 Gaussian Q-Function and the BPSK BER Derivation

For a standard normal random variable $Z$ with zero mean and unit variance,

$$Q(x)=P(Z>x)=\frac1{\sqrt{2\pi}}\int_x^\infty e^{-u^2/2}\,du
=\frac12\operatorname{erfc}\left(\frac{x}{\sqrt2}\right).$$

Assume uncoded equiprobable BPSK, a known flat unit-gain channel, perfect carrier phase/frequency and symbol timing, a unit-energy matched basis, and no ISI. Real passband AWGN has two-sided PSD $N_0/2$, where $N_0$ has units W/Hz = J. Projection onto the unit-energy basis gives

$$z=\begin{cases}+\sqrt{E_b}+n_I,&b=0,\\-\sqrt{E_b}+n_I,&b=1,\end{cases}
\qquad n_I\sim\mathcal N(0,N_0/2).$$

To see the variance, integrate the noise covariance $(N_0/2)\delta(t-u)$ against $\phi(t)\phi(u)$; the result is $(N_0/2)\int|\phi|^2dt=N_0/2$. The midpoint decision threshold is zero. Conditional on 0,

$$\begin{aligned}
P(error\mid0)&=P(n_I<-\sqrt{E_b})\\
&=Q\left(\frac{\sqrt{E_b}}{\sqrt{N_0/2}}\right)
=Q\left(\sqrt{\frac{2E_b}{N_0}}\right).
\end{aligned}$$

By symmetry $P(error\mid1)$ is identical, so averaging the two priors gives

$$\boxed{P_b=Q\left(\sqrt{2E_b/N_0}\right)=\tfrac12\operatorname{erfc}(\sqrt{E_b/N_0}).}$$

Here $E_b$ is energy per transmitted uncoded bit in joules. This equation is not an arbitrary fading, noncoherent, coded, phase-noisy, or ISI-channel BER formula. At $E_b/N_0=10$ dB, linear ratio is $10^{10/10}=10$, so

$$P_b=Q(\sqrt{20})\approx3.8721082\times10^{-6}.$$

That is an expected long-run probability of about 3.87 errors per million independent bits, not a guarantee of exactly four errors in a million-bit trial. A 400000-bit record has only about 1.55 expected errors at this point, making relative estimation uncertainty large. See [MathWorks' analytical error expressions](https://www.mathworks.com/help/comm/ug/analytical-expressions-used-in-berawgn-function-and-bit-error-rate-analysis-app.html) for the distinction between modulation/detection models.

### 12.9 QPSK: Gray Mapping and Two BPSK Dimensions

Quadrature PSK has four phase states, hence $k=\log_2 4=2$. Let the first bit $b_I$ control I and second bit $b_Q$ control Q:

$$a=\frac{(1-2b_I)+j(1-2b_Q)}{\sqrt2}.$$

| Bits $(b_I,b_Q)$ | Unit-average-energy coordinate | Phase |
|---|---|---|
| 00 | $(1+j)/\sqrt2$ | $\pi/4$ |
| 01 | $(1-j)/\sqrt2$ | $-\pi/4$ |
| 11 | $(-1-j)/\sqrt2$ | $-3\pi/4$ |
| 10 | $(-1+j)/\sqrt2$ | $3\pi/4$ |

Around the circle, each adjacent point differs by one bit: this is Gray coding. A different rotation or label permutation is valid only if demapping agrees. For source `10110010`, groups `10 11 00 10` map to $(-1+j),(-1-j),(1+j),(-1+j)$, each divided by $\sqrt2$.

```mermaid
flowchart LR
    B[Serial bits] --> G[Group pairs bI and bQ]
    G --> I[Map bI to I sign]
    G --> Q[Map bQ to Q sign]
    I --> N[Normalize coordinates by square root of two]
    Q --> N
    N --> P[Complex QPSK symbols and pulse shaping]
```

With known phase and independent equal-variance I/Q Gaussian noise, the detector independently thresholds I and Q at zero. Each dimension carries one bit with energy $E_s/2=E_b$, so its exact bit error probability equals coherent BPSK at the **same $E_b/N_0$**:

$$P_b=Q(\sqrt{2E_b/N_0}),\qquad
P_s=1-(1-P_b)^2=2P_b-P_b^2.$$

$P_s$ is symbol error probability: either bit being wrong makes a symbol wrong. QPSK does not have the same performance comparison at fixed $E_s/N_0$ without converting energy per bit; $E_s=2E_b$. Its unit-energy constellation spacing is $\sqrt2$, smaller than unit-energy BPSK's 2, while it carries twice the bits per symbol.

### 12.10 Square QAM, Energy, Normalization, and Distance

QAM uses independent I and Q amplitude coordinates, producing both magnitude and phase variation. Square $M$-QAM has $L=\sqrt M$ levels on each axis. The levels for a unit-step odd-integer grid are $\{\pm1,\pm3,\ldots,\pm(L-1)\}$, each with equal probability in the calculations here. Constellation points are energy-basis coordinates, not watts by themselves; physical energy/power follows from pulse scaling and symbol rate.

For **16-QAM**, use per-axis Gray labels `00 -> -3`, `01 -> -1`, `11 -> +1`, `10 -> +3`. Four input bits are split into an I pair followed by a Q pair. Thus `1001` maps to $3-j$ before normalization, or $(3-j)/\sqrt{10}$ after unit-average-energy scaling. `0000` maps to $(-3-3j)/\sqrt{10}$ and `0101` to $(-1-j)/\sqrt{10}$. Neighboring axis levels have one-bit-different labels; diagonal neighbors can differ in two bits.

**Complete energy calculation:** on either axis, uniform levels are $-3,-1,1,3$:

$$E[I^2]=\frac{(-3)^2+(-1)^2+1^2+3^2}{4}=\frac{20}{4}=5.$$

Since $|I+jQ|^2=I^2+Q^2$,

$$\boxed{E_s=E[|a|^2]=E[I^2]+E[Q^2]=5+5=10.}$$

Dividing all coordinates by $\sqrt{10}$ gives $E[|a_{norm}|^2]=10/10=1$. Individual symbol energies remain unequal: inner points have energy $2/10=0.2$, corner points $18/10=1.8$, while $3-j$ has energy 1 after scaling. Unit **average** energy is not unit radius or unit peak power.

For general even $L$, write $n=L/2$. The squared odd-level sum is

$$\sum_{r=1}^n(2r-1)^2=4\sum r^2-4\sum r+n
=\frac{n(4n^2-1)}3.$$

There are two signs for each magnitude, hence

$$E[I^2]=\frac2L\frac{(L/2)(L^2-1)}3=\frac{L^2-1}{3},\qquad
\boxed{E_s=\frac{2(M-1)}3.}$$

Unnormalized nearest-neighbor spacing is 2, so after dividing by $\sqrt{E_s}$,

$$d_{min}=\frac2{\sqrt{2(M-1)/3}}=\sqrt{\frac6{M-1}}.$$

| Modulation | Axis levels | Bits/symbol | Unnormalized average energy | Unit-energy $d_{min}$ |
|---|---|---|---|---|
| 16-QAM | $\pm1,\pm3$ | 4 | 10 | 0.632456 |
| 64-QAM | $\pm1,\pm3,\pm5,\pm7$ | 6 | 42 | 0.308607 |
| 256-QAM | Odd levels through $\pm15$ | 8 | 170 | 0.153393 |
| 1024-QAM | Odd levels through $\pm31$ | 10 | 682 | 0.076584 |

At fixed average energy, higher order packs points more closely, demanding lower noise, smaller phase/amplitude errors, and more linear amplification. Nonlinear compression can move outer points inward and create spectral regrowth; phase noise rotates points and I/Q imbalance deforms the grid. Pulse-shaped waveform peaks can exceed constellation-point magnitudes, so peak-to-average behavior is not determined solely by the point table.

### 12.11 Minimum-Distance Detection, BER, and SER

For synchronized complex observations $r=a+n$, circular AWGN has density proportional to $\exp(-|r-a|^2/N_0)$. With equal symbol priors and equal error costs, maximizing likelihood is equivalent to

$$\hat a=\arg\min_{c\in\mathcal C}|r-c|^2,$$

where $\mathcal C$ is the constellation. This is Euclidean minimum-distance detection. For a known complex flat channel $h$, use $|r-hc|^2$ or consistently compensate $h$ and noise scaling. Unequal priors require MAP likelihoods, and colored/unequal-axis noise can require a weighted distance.

```mermaid
flowchart LR
    RF[Received RF or IF] --> IQ[I-Q downconversion and filtering]
    IQ --> SYNC[Carrier and symbol timing recovery]
    SYNC --> EQ[Channel estimate and equalization]
    EQ --> MD[Nearest constellation point or soft likelihoods]
    MD --> LABEL[QAM label demapper]
    LABEL --> FEC[Optional FEC decoding and frame recovery]
```

BER counts wrong bits divided by transmitted bits; SER counts wrong symbols divided by transmitted symbols. One erroneous $k$-bit symbol can corrupt from one through $k$ bits, so $P_s/k\le P_b\le P_s$. At high SNR, Gray-labeled nearest-neighbor errors often give $P_b\approx P_s/k$, but it is not an exact universal identity. Soft decisions preserve likelihood/reliability information for a decoder rather than immediately discarding it with hard slicing.

For uniform square QAM in AWGN, an interior point on one axis has two adjacent decision boundaries, while each of the two edge levels has only one. Averaging the axis decisions gives

$$P_{axis}=2\left(1-\frac1{\sqrt M}\right)Q\left(\sqrt{\frac{3(E_s/N_0)}{M-1}}\right).$$

The Q argument is half the unnormalized spacing (1) divided by real noise standard deviation after energy scaling. Independent axis noises then give the exact symbol probability $P_s=1-(1-P_{axis})^2$. A useful **high-SNR Gray approximation**, not a universal exact BER, is

$$P_b\approx\frac4k\left(1-\frac1{\sqrt M}\right)Q\left(\sqrt{\frac{3k(E_b/N_0)}{M-1}}\right).$$

This assumes uniform square QAM, uncoded transmitted bits, coherent AWGN reception, and correct normalization. Do not apply it blindly to non-square, probabilistically shaped, coded, or fading constellations.

### 12.12 Eb/N0, SNR, and Complex AWGN Conventions

Let average received signal power be $P$ W and uncoded/raw mapped bit rate $R_b$ bit/s. Then $E_b=P/R_b$ J/bit and $E_s=P/R_s=kE_b$ J/symbol. Let $B_n$ Hz be the receiver's specified noise-equivalent bandwidth under the convention $P_n=N_0B_n$. Then

$$\mathrm{SNR}=\frac P{N_0B_n},\qquad
\boxed{\frac{E_b}{N_0}=\mathrm{SNR}\frac{B_n}{R_b}},\qquad
\boxed{\frac{E_s}{N_0}=k\frac{E_b}{N_0}}.$$

All three ratios are dimensionless. In dB,

$$\left(\frac{E_b}{N_0}\right)_{dB}=\mathrm{SNR}_{dB}+10\log_{10}(B_n/R_b),$$

$$\left(\frac{E_s}{N_0}\right)_{dB}=\left(\frac{E_b}{N_0}\right)_{dB}+10\log_{10}k.$$

The receiver bandwidth must be specified: waveform SNR over a wide measurement bandwidth is not automatically the matched-symbol statistic SNR. For a real passband with two-sided PSD $N_0/2$, integrating both conjugate RF bands each of width $B_n$ gives total noise power $N_0B_n$. Other PSD definitions need consistent factors of two.

In this lesson's normalized complex symbol model, $E_s=E[|a|^2]=1$ and

$$r=a+n,\qquad n=n_I+jn_Q,\qquad
n_I,n_Q\ \text{independent}\ \mathcal N(0,N_0/2).$$

Therefore $E[|n|^2]=N_0$, not $N_0/2$. For linear $\gamma_b=E_b/N_0$ and $k$ bits/symbol,

$$N_0=\frac1{k\gamma_b},\qquad
n=\sqrt{\frac{N_0}2}(v_I+jv_Q),\quad v_I,v_Q\sim\mathcal N(0,1).$$

BPSK uses the real decision coordinate; its unused imaginary noise does not affect the nearest-point decision. QPSK has $k=2$, so at equal unit $E_s$ and equal $E_b/N_0$, its noise variance is half the BPSK complex-noise variance. Holding noise fixed while changing $k$ instead compares equal $E_s/N_0$, a different experiment.

For code rate $R_c$, energy per information bit before other overhead is $E_{b,info}=E_{b,coded}/R_c$ at the same power. With all useful-throughput losses included, $E_{b,payload}=P/R_{payload}$. An uncoded BPSK curve uses transmitted bit energy and does not predict post-decoder BER merely by relabeling the axis. Oversampled waveform simulations additionally need pulse energy/sample-rate normalization; the present MATLAB demo is one matched decision statistic per symbol and does not add white samples to a pulse-shaped waveform.

### 12.13 Modulation Order, Raised-Cosine Bandwidth, and Adaptation

For linear PSK/QAM with the [RC/RRC assumptions of Lesson 1.11](#115-raised-cosine-spectrum-and-excess-bandwidth), complex-envelope support is $[-B_{bb},B_{bb}]$ with

$$B_{bb}=\frac{(1+\alpha)R_s}{2}.$$

For a real RF signal around $f_c>B_{bb}$, the positive-frequency band runs from $f_c-B_{bb}$ to $f_c+B_{bb}$, so its passband width is

$$W_{RF}=2B_{bb}=(1+\alpha)R_s
=\frac{(1+\alpha)R_{b,raw}}k.$$

The negative-frequency conjugate band is not a second independently allocated radio channel. Raw spectral efficiency under this convention is

$$\eta_{raw}=\frac{R_{b,raw}}{W_{RF}}=\frac{k}{1+\alpha}\ \mathrm{bit/s/Hz},\qquad
\eta_{payload}=\frac{\eta_oR_ck}{1+\alpha}.$$

These formulas assume single-stream linear modulation, specified pulse support and no uncounted guards; OFDM and real spectral masks need their own overhead accounting. They are not general M-FSK bandwidth laws or a promise that arbitrarily high $M$ works at a fixed SNR.

At $R_s=1$ Msymbol/s and $\alpha=0.25$, $B_{bb}=625$ kHz and $W_{RF}=1.25$ MHz. BPSK, QPSK, 16-QAM and 64-QAM respectively carry 1, 2, 4 and 6 Mbit/s raw, giving efficiencies 0.8, 1.6, 3.2 and 4.8 bit/s/Hz. At fixed raw 4 Mbit/s, QPSK needs $R_s=2$ Msymbol/s and $W_{RF}=2.5$ MHz, while 16-QAM needs 1 Msymbol/s and 1.25 MHz, with a tighter noise/linearity requirement. For $\alpha=0,0.25,0.5,1$ at 1 Msymbol/s, one-sided baseband widths are 0.5,0.625,0.75,1 MHz and corresponding RF widths are 1,1.25,1.5,2 MHz.

An SNR example illustrates the bandwidth convention: QPSK with raw $R_b=2$ Mbit/s, $B_n=1.25$ MHz and $E_b/N_0=10$ (10 dB) has $\mathrm{SNR}=10(2/1.25)=16$, or 12.0412 dB, while its symbol statistic has $E_s/N_0=20$, or 13.0103 dB. Noise-equivalent bandwidth is explicitly assumed here; it need not equal a practical receiver's nominal support width.

Adaptive modulation and coding (AMC) selects modulation order and FEC rate using channel quality, error targets, and system constraints. High order can increase throughput under good conditions; lower order and stronger coding can improve robustness under poor conditions. Decisions also depend on interference, fading, estimation error, latency, amplifier behavior, feedback delay and hysteresis. There are no universal SNR thresholds independent of code, receiver, target error probability and channel model.

```mermaid
flowchart TD
    CH[Channel estimates and error feedback] --> Q[Estimate quality and uncertainty]
    Q --> SEL[Select M and code rate for target reliability]
    LAT[Latency power and throughput constraints] --> SEL
    SEL --> TX[Configure encoder mapper and scheduler]
    TX --> LINK[Transmit over changing channel]
    LINK --> FB[Measure decoding outcome and update estimate]
    FB --> CH
```

### 12.14 Wi-Fi, Cellular, OFDM, SDR, and FPGA Implementation

Wi-Fi and cellular PHYs combine PSK/QAM symbol mappings with synchronization, pilots, FEC, channel estimation, and resource allocation. Wi-Fi 6/6E modes include up to 1024-QAM; supported orders, channel widths and stream counts depend on mode and implementation. [Juniper's Wi-Fi generation comparison](https://www.juniper.net/documentation/us/en/software/mist/wi-fi-7-guide/wi-fi-7/topics/concept/wi-fi-7-what-changed.html) provides an implementation-oriented comparison. [3GPP TS 38.211 via ETSI](https://www.etsi.org/deliver/etsi_TS/138200_138299/138211/19.01.00_60/ts_138211v190100p.pdf) specifies NR mapping rules including QPSK and QAM families for defined channels; this educational map should not be substituted for its exact bit ordering.

OFDM maps QPSK/QAM symbols onto many orthogonal subcarriers, then uses an IFFT to form the composite time waveform. QAM describes each subcarrier's symbol alphabet; OFDM describes multiplexing and waveform construction. They are not competing alternatives. The receiver removes its cyclic prefix under the appropriate channel-length model, FFTs the samples, equalizes subcarriers, and demaps them. Pilots, null carriers, cyclic prefix, FEC and packet framing reduce useful throughput relative to $k$ times every FFT bin. OFDM can also have large waveform peaks even if individual subcarriers use constant-modulus QPSK.

An FPGA SDR commonly performs these distinct operations:

- **Symbol mapping:** converts accepted bit groups into I/Q coefficients at symbol rate.
- **Pulse shaping/interpolation:** filters those coefficients into waveform samples, adding latency and controlling spectrum.
- **Digital upconversion:** multiplies by an NCO sequence $e^{j2\pi f_{IF}n/F_s}$ and filters/interpolates as required; a real DAC path takes the appropriate real component.
- **DAC conversion:** produces an analog sampled/held voltage or current requiring analog reconstruction and a physical output interface.
- **RF carrier generation:** uses an analog LO/mixer or a sufficiently fast direct-RF DAC architecture. A case statement producing two numbers is not an RF transmitter.

Digital downconversion performs the reverse frequency shift with $e^{-j2\pi f_{IF}n/F_s}$, low-pass filtering and decimation before symbol detection. Analog filtering and ADC headroom still matter because digital processing cannot reverse clipping or arbitrary aliasing. [AMD's RF-DAC datapath guide](https://docs.amd.com/r/en-US/pg269-rf-data-converter/RF-DAC-Digital-Datapath) gives a concrete interpolation/NCO/mixer implementation. Cross-reference [FPGA pulse shaping](#1111-mitigating-isi-and-practical-pulse-shaping-hardware) and [sampling limits](#chapter-3--sampling-theory).

The following complete Verilog-2001 mapper is also stored in [communication_examples/qpsk_symbol_mapper.v](communication_examples/qpsk_symbol_mapper.v). `bits[1]` is $b_I$, `bits[0]` is $b_Q$. It outputs approximately $\pm1/\sqrt2$ in signed Q1.15 format. Reset is synchronous active high; each asserted `in_valid` accepts one pair. Outputs hold during invalid cycles; `out_valid` marks the result after its accepting edge. No `ready` backpressure is modeled.

```verilog
module qpsk_symbol_mapper (
    input wire clk,
    input wire rst,
    input wire in_valid,
    input wire [1:0] bits,
    output reg out_valid,
    output reg signed [15:0] i_symbol,
    output reg signed [15:0] q_symbol
);
    localparam signed [15:0] POS = 16'sd23170;
    localparam signed [15:0] NEG = -16'sd23170;
    always @(posedge clk) begin
        if (rst) begin
            i_symbol <= 16'sd0;
            q_symbol <= 16'sd0;
            out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                i_symbol <= bits[1] ? NEG : POS;
                q_symbol <= bits[0] ? NEG : POS;
            end
        end
    end
endmodule
```

Here 23170/32768 $\approx0.7070923$ approximates $1/\sqrt2$; mapper symbol energy is therefore approximately 0.999959 rather than exactly 1. Coefficient/product scaling, rounding, overflow, FIR headroom, clock-domain transfer, and downstream valid/latency alignment belong to the complete design. This mapper contains no pulse-shaping FIR, DAC, oscillator, RF amplifier, carrier recovery or channel decoder.

### 12.15 MATLAB Demonstration and Statistical Interpretation

Run [communication_examples/digital_modulation_demo.m](communication_examples/digital_modulation_demo.m) from the project root:

```matlab
run('communication_examples/digital_modulation_demo.m')
```

The base-MATLAB script defines explicit BPSK, Gray QPSK and Gray 16-QAM constellations; normalizes average symbol energy; adds circular complex AWGN with variance $E[|n|^2]=N_0$; displays noisy constellations; and performs blockwise minimum-distance detection. It estimates uncoded BPSK/QPSK BER over a fixed finite record and compares it with $\tfrac12\operatorname{erfc}(\sqrt{E_b/N_0})$. The input is an ideal matched symbol statistic, with known phase/timing and no fading or ISI. It does not duplicate the waveform/delay model in [Lesson 1.11's script](communication_examples/pulse_shaping_isi_demo.m).

Noise is scaled independently for each modulation's $k$ and each $E_b/N_0$. A fixed PRNG seed makes a given environment's experiment reproducible, not a hardware measurement. Error counts and trial counts are printed; zero observed errors are omitted as zero BER on logarithmic axes and shown as a one-sided 95% upper bound. A short record at 10 dB is inadequate for a precise low-BER estimate. Agreement with theory is statistical, not an equality assertion for one random record. Execution and rendering status are reported in the documentation log rather than presumed from the code's presence.

### 12.16 Comparison and Comprehensive Formula Sheet

| Scheme | Main information dimension | Bits/symbol | Receiver issues | Typical tradeoff |
|---|---|---|---|---|
| Binary ASK/OOK | Carrier amplitude / presence | 1 | Envelope threshold or coherent amplitude estimate | Simple transmitter/detection options; amplitude noise and fading directly affect decisions |
| BFSK | Selected tone frequency | 1 | Coherent correlations, noncoherent energies or frequency discriminator | Constant-envelope options; bandwidth depends on deviation/pulse memory |
| BPSK | Two antipodal phases | 1 | Coherent phase and timing | Large binary distance at given bit energy; phase ambiguity must be resolved |
| QPSK | Four phases / two orthogonal signs | 2 | I/Q synchronization and two sign decisions | Same ideal Gray-bit BER as BPSK at equal $E_b/N_0$, higher raw bits per symbol |
| 16-QAM | Two four-level coordinates | 4 | Amplitude/phase estimation and linearity | More bits/symbol with smaller normalized spacing |
| 64/256/1024-QAM | Increasingly dense I/Q grid | 6/8/10 | Tight EVM, noise, phase, gain and amplifier budgets | Higher spectral efficiency when channel quality permits |

| Concept | Formula | Convention / units |
|---|---|---|
| Alphabet and mapped bits | $M=2^k$; $k=\log_2M$ | Full fixed-length binary labeling |
| Symbol and raw bit rates | $R_s=1/T$; $R_{b,raw}=kR_s$ | symbols/s and bit/s |
| Payload | $R_{payload}=\eta_oR_ckR_s$ | Explicit FEC/overhead model |
| Complex envelope | $u(t)=\sum_m a_mq(t-mT)=I+jQ$ | Pulse normalization stated |
| Real RF waveform | $s=\Re\{ue^{j2\pi f_ct}\}=I\cos(2\pi f_ct)-Q\sin(2\pi f_ct)$ | Unscaled voltage-envelope convention |
| Average constellation energy | $E_s=E[\lvert a\rvert ^2]$ | Unit-energy signal-space coordinates |
| Square-QAM grid energy | $2(M-1)/3$ | Uniform odd-integer grid with spacing 2 |
| Unit-energy square-QAM distance | $d_{min}=\sqrt{6/(M-1)}$ | Divide raw coordinates by square root of average energy |
| Q-function | $Q(x)=\tfrac12\operatorname{erfc}(x/\sqrt2)$ | Standard normal tail |
| BPSK and Gray QPSK BER | $P_b=Q(\sqrt{2E_b/N_0})$ | Uncoded coherent AWGN, perfect timing/phase, no ISI |
| QPSK SER | $P_s=2P_b-P_b^2$ | Independent I/Q errors |
| Symbol/bit energy | $E_s=kE_b$ | Raw transmitted bits, uncoded convention |
| Waveform SNR conversion | $E_b/N_0=\mathrm{SNR}\,B_n/R_b$ | $P_n=N_0B_n$, stated noise bandwidth |
| Complex AWGN | $n=\sqrt{N_0/2}(v_I+jv_Q)$ | Standard independent real Gaussians; total variance $N_0$ |
| Unit-energy noise scaling | $N_0=1/(k\gamma_b)$ | $\gamma_b$ is linear $E_b/N_0$ |
| Minimum-distance decision | $\hat a=\arg\min_{c\in\mathcal C}\lvert r-c\rvert ^2$ | Equal priors, synchronized circular AWGN |
| RC one-sided baseband bandwidth | $B_{bb}=(1+\alpha)R_s/2$ | Linear PSK/QAM pulse-shaping model |
| Corresponding RF width | $W_{RF}=(1+\alpha)R_s$ | Width around positive carrier, not both conjugate RF lobes |
| Raw spectral efficiency | $k/(1+\alpha)$ | bit/s/Hz under that RF convention |
| Binary CPFSK index | $h=2\Delta f/R_s$ | $\Delta f$ is deviation, tone separation $2\Delta f$ |

### 12.17 Questions with Worked Answers

1. **How many bits label 64 symbols?** Solve $2^k=64$: $k=\log_2 64=6$. At 1 Msymbol/s the raw rate is 6 Mbit/s, not 64 Mbit/s.

2. **Map ASK data `10110010`.** OOK with high carrier amplitude 2 V uses amplitudes `[2,0,2,2,0,0,2,0]`. An RF one is a carrier waveform, not a 2 V DC level. A coherent normalized OOK receiver needs an appropriate on/off threshold and channel estimate.

3. **Choose BFSK carriers.** With $f_0=9.5$ MHz and $f_1=10.5$ MHz, center is 10 MHz, deviation 0.5 MHz and separation 1 MHz. At $T=1$ μs, separation times $T$ is 1 and the complex-tone cross integral is zero. Bit 0 selects $f_0$, bit 1 selects $f_1$.

4. **Map BPSK and explain phase reversal.** Under $a=1-2b$, bits `10` map to `-1,+1`, or phases $\pi,0$. Since $\cos(\theta+\pi)=-\cos\theta$, the first waveform is the negative of the second, and zero is the equal-prior coherent decision boundary.

5. **Gray-QPSK map `10110010`.** Group `10 11 00 10`. The points are $(-1+j)/\sqrt2$, $(-1-j)/\sqrt2$, $(1+j)/\sqrt2$, $(-1+j)/\sqrt2$. Each has unit energy. Its raw rate is two bits per symbol.

6. **Derive a QAM coordinate and phase.** `1001` means I pair `10 -> +3`, Q pair `01 -> -1`; raw point is $3-j$. Magnitude is $\sqrt{10}$, phase is $-18.4349^\circ$, and normalized point $(3-j)/\sqrt{10}$ has energy 1. This individual point matching the average does not make all points equal-energy.

7. **Verify 16-QAM normalization.** Each axis has squared average $(9+1+1+9)/4=5$, so complex energy is 10. Divide all points by $\sqrt{10}$. Corners then have energy 1.8, inner points 0.2, and the full constellation still averages 1.

8. **Compare rates for four mappings.** At $R_s=2$ Msymbol/s, BPSK, QPSK, 16-QAM and 64-QAM give respectively 2,4,8,12 Mbit/s raw. They do not necessarily have equal error rate at the same energy or channel conditions.

9. **Compute coherent BPSK BER at 10 dB.** Convert to $\gamma_b=10$. Then $P_b=\tfrac12\operatorname{erfc}(\sqrt{10})=3.8721082\times10^{-6}$. The formula requires uncoded coherent AWGN with the stated energy/noise normalization and no ISI.

10. **Why can Gray QPSK equal BPSK's BER?** QPSK splits $E_s$ equally into two orthogonal bits, so each uses $E_b=E_s/2$. Each sign decision has noise variance $N_0/2$, giving the same normalized threshold distance $\sqrt{2E_b/N_0}$. At fixed $E_s/N_0$, the bit-energy comparison changes.

11. **Compute bandwidth with roll-off 0.25.** At 1 Msymbol/s, one-sided baseband width is $1.25\times10^6/2=625$ kHz. Positive-carrier RF width is 1.25 MHz. QPSK's 2 Mbit/s raw rate then gives 1.6 bit/s/Hz under this convention.

12. **Convert energy ratio to waveform SNR.** For QPSK raw 2 Mbit/s, $B_n=1.25$ MHz and $E_b/N_0=10$, SNR is $10(2/1.25)=16$ or 12.0412 dB. The matched complex symbol ratio is instead $E_s/N_0=20$ or 13.0103 dB.

13. **Set simulation noise variance.** With unit $E_s$ QPSK at 10 dB, $N_0=1/(2\times10)=0.05$. Each real component has variance 0.025 and standard deviation $\sqrt{0.025}\approx0.158114$. For unit $E_s$ BPSK at the same bit ratio, total complex variance is 0.1, with real variance 0.05.

14. **Compare QAM minimum distances.** Unit-average-energy 16-QAM has spacing $\sqrt{6/15}=0.632456$; 64-QAM has $\sqrt{6/63}=0.308607$. Doubling the axis grid density at fixed average energy shrinks the margin, even though bits/symbol increase from four to six.

15. **Compute useful throughput.** A 1 Msymbol/s 16-QAM link with FEC rate 3/4 and useful overhead fraction 0.8 has payload $4\times10^6\times(3/4)\times0.8=2.4$ Mbit/s. Mapper bit rate is still 4 Mbit/s. Decoder output reliability and retransmission losses require separate analysis.

16. **Is zero errors a measured zero probability?** No. For $N$ independent trials, $P(0\ errors)=(1-p)^N$. A one-sided 95% upper bound after zero errors is $p_{upper}=1-0.05^{1/N}\approx2.996/N$. At 400000 bits this is about $7.49\times10^{-6}$, consistent with the theoretical 10 dB BPSK probability even when no error happens in that record.

### 12.18 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| Carrier frequency equals bit rate | Carrier frequency sets RF location; symbols/bits describe information timing |
| A constellation is the whole waveform | It represents ideal symbol coordinates at decisions; shaping creates trajectories between them |
| I and Q are imaginary physical voltages | They are two real orthogonal coordinates; their complex notation compactly describes a real RF signal |
| Four phases imply four bits per symbol | Four symbols encode $\log_2 4=2$ fixed bits |
| Unit-average QAM energy means every point has unit radius | Different points have different energies; only their probability-weighted mean is normalized |
| Gray labels reduce the symbol error probability by moving points | Geometry is unchanged; labels can reduce bit damage from adjacent errors |
| BPSK and QPSK match at any definition of SNR | Their ideal bit BER matches at equal $E_b/N_0$ under the stated assumptions |
| Complex noise variance is the variance of each real component | Total $E[\lvert n\rvert ^2]=N_0$ comprises two components each of variance $N_0/2$ |
| More QAM levels always improve throughput | Required SNR, fading, FEC, errors and retransmissions can outweigh extra bits/symbol |
| Constant symbol radius guarantees constant waveform envelope | Pulse shaping and multicarrier summation can introduce envelope variation |
| OFDM is an alternative to QAM | OFDM subcarriers can carry QAM or PSK symbols |
| FPGA symbol mapping itself generates RF | Mapping, pulse shaping, DAC conversion and carrier generation are distinct functions |
| Zero counted errors proves zero BER | Finite trials provide an estimate or statistical bound, not certainty |
| A coherent AWGN BER curve predicts all coded/fading systems | Synchronization, channel model, coding and energy conventions must match |

**Revision:** choose an explicit alphabet and bit map, compute $k=\log_2M$ and raw rate $kR_s$, then account for coding and overhead to obtain useful throughput. Complex I/Q describes amplitude/phase and becomes real RF through $I\cos-Q\sin$. Normalize constellation energy before comparing distance or adding noise. Coherent BPSK and Gray QPSK share $Q(\sqrt{2E_b/N_0})$ under ideal AWGN assumptions; higher square QAM packs more points into fixed average energy and needs tighter signal-quality budgets. Pulse shape and symbol rate determine the linear-modulation bandwidth convention, while FSK additionally depends on frequency separation and memory. Practical radios combine these mappings with timing/carrier recovery, equalization, FEC, filtering and hardware. The next lessons address error detection/correction, CRC, Hamming and convolutional codes, Viterbi decoding, Turbo codes, LDPC and Polar codes.

## Lesson 1.13 — Error Detection and Error Correction

This chapter extends [digital modulation](#lesson-112--digital-modulation) from deciding noisy symbols to using **structured redundancy** across bits. Prerequisites include [BPSK BER in AWGN](#128-gaussian-q-function-and-the-bpsk-ber-derivation), [soft/noise conventions](#1212-ebn0-snr-and-complex-awgn-conventions), and [delay registers and recurrences](#mf7-delay-theorem-linearity-and-initial-conditions). All worked bit strings are transmitted left to right. CRC polynomials are MSB-first; Hamming positions are numbered from 1 at the left. Encoder/decoder state, bit ordering, and termination are part of every example, not implied by a code's name.

### 13.1 Why Errors Occur and What Redundancy Achieves

Noise, fading, interference, timing errors, residual ISI, and hardware distortion can move a received sample across a decision boundary. A hard demodulator then outputs an incorrect bit; a soft demodulator outputs a reliability estimate that may still favor the wrong value. Errors can be isolated, correlated, or burst-like. A bit-error probability from an ideal AWGN model is not a complete description of a channel with fades or lost synchronization.

An encoder restricts transmitted bit sequences to a set of valid **codewords**. Added bits are computed from information rather than appended arbitrarily; their relationships let a receiver test consistency or infer which valid sequence was most likely sent. Redundancy uses bandwidth, time, energy, memory and computation. It does not create information or guarantee recovery from every possible impairment.

- **Error detection:** identifies some corrupted words, commonly using parity or CRC, but does not necessarily locate the error.
- **Forward error correction (FEC):** uses redundancy and a decoding rule to recover information without waiting for retransmission, within its design limits.
- **Automatic repeat request (ARQ):** detects invalid/missing frames and requests or triggers retransmission using acknowledgments, timers and sequence numbers.
- **Hybrid ARQ:** combines FEC with retransmission and, in some designs, combining of received observations or additional redundancy.

```mermaid
flowchart LR
    U[Information bits from source encoder] --> CRC[Optional frame CRC]
    CRC --> ENC[Channel encoder and rate matching]
    ENC --> INT[Optional interleaver]
    INT --> MOD[Mapper pulse shaping and RF transmission]
    MOD --> CH[Noisy physical channel]
```

```mermaid
flowchart LR
    R[Received waveform] --> DEM[Timing carrier recovery and demodulation]
    DEM --> SOFT[Hard bits or soft LLRs]
    SOFT --> DEINT[Deinterleave and undo rate matching]
    DEINT --> DEC[Channel decoder]
    DEC --> CHECK[CRC and frame-validity check]
    CHECK --> OK[Deliver accepted information]
    CHECK --> BAD[Flag failure discard or trigger ARQ]
```

A decoder can output the wrong valid word, so a CRC after FEC is useful for residual-error detection. A successful check means no error was detected under that check, not proof of correctness. CRCs are not cryptographic authentication against deliberate modification.

### 13.2 Code Rate, Block Codes, and Information Throughput

A binary block encoder maps $k$ information bits to $n$ transmitted bits per codeword, with $n\ge k$. Its rate is

$$\boxed{R_c=\frac{k}{n}}$$

information bits per coded bit, dimensionless. There are $2^k$ possible information messages, mapped injectively into $2^n$ possible channel words. A systematic code retains identifiable information bits and adds check bits; a nonsystematic code can mix all positions. A linear $(n,k)$ code forms a $k$-dimensional subspace over GF(2).

A block code acts on finite groups. A convolutional encoder produces outputs from current input and stored history; its nominal rate $k_0/n_0$ is inputs per output group, but finite-frame rate also depends on termination, puncturing and framing. Modern block-code decoders may also use iterative or trellis algorithms; “block” does not mean “decoded only by one algebraic formula.”

If an $M=2^m$ modulation mapper transmits $m=\log_2M$ coded bits per symbol at $R_s$ symbols/s, then

$$R_{coded}=R_s\log_2M,\qquad
\boxed{R_{info}=R_s\log_2(M)R_c}.$$

This assumes a consistent effective code rate, no additional uncounted overhead, and all mapped bits belonging to that code stream. With other useful-data fraction $\eta_o$, $R_{payload}=\eta_oR_s\log_2(M)R_c$. Here $k$ counts block information bits, whereas $m$ counts modulation bits/symbol; they are different quantities.

For Hamming (7,4), $R_c=4/7$. QPSK at $R_s=1$ Msymbol/s supplies 2 Mbit/s of coded-bit capacity and, when continuously packed across codewords, $2\times10^6(4/7)=1.142857$ Mbit/s of information before other overhead. Fixed per-frame padding could reduce this further. At fixed raw bit rate, redundancy reduces information rate; at fixed information rate, it requires more transmitted bits unless another parameter changes.

### 13.3 Hamming Distance and Detection/Correction Bounds

For binary length-$n$ words $\mathbf x,\mathbf y$, Hamming distance counts unequal positions:

$$d_H(\mathbf x,\mathbf y)=\sum_{i=1}^{n}\mathbf1\{x_i\ne y_i\}
=w_H(\mathbf x\oplus\mathbf y),$$

where $\oplus$ is bitwise XOR and $w_H$ counts ones. For a code $\mathcal C$,

$$d_{min}=\min_{\mathbf c\ne\mathbf c',\ \mathbf c,\mathbf c'\in\mathcal C}d_H(\mathbf c,\mathbf c').$$

If an error vector $\mathbf e$ flips positions, the received hard word is $\mathbf r=\mathbf c\oplus\mathbf e$. For a linear code, differences of codewords are codewords, so $d_{min}$ equals the smallest nonzero codeword weight.

**Detection bound:** a nonzero error of weight below $d_{min}$ cannot turn one valid word into another. Thus checking code membership can guarantee detection of every pattern of up to

$$\boxed{d_{min}-1\ \text{bit errors}.}$$

At weight $d_{min}$ there is at least one error equal to a difference between closest codewords, which is undetected. Some larger-weight errors can still be detected; the bound is a worst-case guarantee, not a precise cutoff for every pattern.

**Correction bound:** to uniquely correct every pattern of up to $t$ errors, radius-$t$ Hamming balls around distinct codewords must not overlap. If a received word lay within $t$ of both $\mathbf c$ and $\mathbf c'$, the triangle inequality would give $d_H(\mathbf c,\mathbf c')\le2t$. Hence require $2t<d_{min}$, giving

$$\boxed{t=\left\lfloor\frac{d_{min}-1}{2}\right\rfloor.}$$

A single-error-correcting decoder may **miscorrect** an error outside that radius. The membership-detection guarantee does not mean the same decoder can simultaneously correct all single errors and reliably label all double errors without extra checks. Hamming (7,4), with distance 3, illustrates this distinction.

### 13.4 Parity Bits and XOR Arithmetic

GF(2) contains $\{0,1\}$, with addition modulo 2: $0+0=0$, $0+1=1$, $1+0=1$, $1+1=0$. Addition is XOR; subtraction is identical to addition. Multiplication is ordinary binary AND. There are no carries in a GF(2) sum.

For information bits $d_1,\ldots,d_k$, choose even parity

$$p_e=d_1\oplus\cdots\oplus d_k,$$

so $d_1\oplus\cdots\oplus d_k\oplus p_e=0$. Odd parity uses $p_o=1\oplus p_e$, making the complete XOR 1. These parity bits have no different “strength”; they choose different valid parity classes.

```mermaid
flowchart LR
    D[Information bits] --> X[XOR reduction]
    X --> EVEN[Even-parity bit pe]
    X --> INV[Invert for odd-parity bit po]
    D --> CAT[Append selected parity bit]
    EVEN --> CAT
    INV --> CAT
    CAT --> C[Protected block]
```

For data `1101`, three ones give $p_e=1$ and $p_o=0$. Appending at the right produces even-parity `11011` and odd-parity `11010`. For the even codeword, flipping position 2 gives `10011` with odd total parity, so the error is detected. Flipping positions 1 and 2 instead gives `00011`, whose even weight passes the check despite two errors.

Each inversion toggles the complete parity. Any odd number of flips changes it; any even number restores it. A single parity bit therefore detects all single-bit errors and all odd-weight error patterns, but cannot locate a unique erroneous position or detect every double error. The parity bit itself can be the corrupted bit. The even-parity code has minimum distance 2 and rate $k/(k+1)$; it does not provide general single-bit correction.

### 13.5 CRC Polynomials and Complete Modulo-2 Division

A cyclic redundancy check computes a polynomial remainder over GF(2). With MSB-first convention, `1101` represents

$$M(x)=x^3+x^2+1,$$

and generator `1011` represents $G(x)=x^3+x+1$, of degree $r=3$. $x$ is a formal polynomial variable, not an analog voltage or a time value. Appending $r$ zeros multiplies the message by $x^r$. Divide to obtain

$$x^rM(x)=Q(x)G(x)+R(x),\qquad \deg R<r.$$

Addition and subtraction coincide, so transmit

$$C(x)=x^rM(x)+R(x)=Q(x)G(x),$$

which has zero remainder on division by $G$. Keep exactly $r$ CRC bits, including leading zeros. $Q(x)$ is the quotient, unrelated to the Gaussian Q-function from modulation.

**Required worked example, with every aligned XOR:**

```text
Message                  1101
Generator                1011
Append three zeros       1101000

1101000 XOR 1011000 =     0110000
0110000 XOR 0101100 =     0011100
0011100 XOR 0010110 =     0001010
0001010 XOR 0001011 =     0000001

CRC remainder (3 bits)      001
Transmitted codeword     1101001
```

The quotient is `1111`, or $x^3+x^2+x+1$. Algebraically,

$$(x^3+x^2+x+1)(x^3+x+1)=x^6+x^5+x^3+1=C(x).$$

Verification applies the same division to `1101001`. The successive remainders are `0110001`, `0011101`, `0001011`, and `0000000`; the final three bits are `000`. This confirms the complete example rather than just appending the supplied answer.

If the received polynomial is $V=C+E$, its syndrome/remainder is $V\bmod G=E\bmod G$. An error is undetected exactly when $G$ divides $E$. For example, the nonzero error pattern `0001011` is $E=G$, so it changes `1101001` to `1100010`, which also passes this CRC. The check detects many errors, but not every possible corruption and not an adversary who recomputes it.

### 13.6 CRC Burst Detection and Shift Registers

Define a burst's length as the span from its first flipped bit through its last, including any unflipped interior bits. It is not the number of ones in the error mask. Let $G$ have degree $r$ and constant coefficient 1. Any nonzero burst of length $\ell\le r$ can be written $E=x^jB(x)$ with $\deg B=\ell-1<r$ and nonzero endpoints. Because $G$ is relatively prime to $x$, it could divide $E$ only if it divided $B$, impossible for this nonzero lower-degree polynomial. Therefore all such bursts are detected, subject to the declared bit order and CRC model.

At length $r+1$, an error equal to shifted $G$ can already evade detection. For arbitrary long random errors, an approximately uniform $r$-bit remainder model gives undetected probability about $2^{-r}$; that is a statistical model, not a bound for every error pattern. Detection of all odd-weight errors requires an $(x+1)$ factor in $G$, and double-error guarantees depend on generator and protected length. The example `1011` has $G(1)=1$ in GF(2), so it lacks that factor and does not guarantee all odd-weight errors; the undetected weight-3 pattern above proves it.

A serial shift register can store the partial remainder. For a degree-3 register $[r_2,r_1,r_0]$ initially `000`, process each dividend bit $b$ MSB-first. First form $xR+b$; if old $r_2=1$, reduce the $x^3$ term using $x^3=x+1$ modulo `1011`. This yields

$$r'_2=r_1,\qquad r'_1=r_0\oplus r_2,\qquad r'_0=b\oplus r_2.$$

Processing the augmented dividend `1101000` gives register states `001,011,110,110,111,101,001`. Processing the full transmitted codeword gives zero final remainder. This recurrence shifts in dividend bits and includes the three appended zeros during generation; do not silently substitute a different direct/reflected CRC algorithm.

```mermaid
flowchart LR
    B[MSB-first dividend bit b] --> SHIFT[Shift current remainder and insert b]
    REG[Degree-r remainder register] --> SHIFT
    REG --> TOP[Old top coefficient controls generator taps]
    SHIFT --> XOR[XOR lower generator coefficients when top is one]
    TOP --> XOR
    XOR --> REG
    REG --> OUT[Final remainder or zero check]
```

An LFSR-style implementation uses XOR taps, registers and a bit clock; parallel CRC logic unrolls several updates. Named real-world CRCs additionally specify polynomial degree, initial register, input/output reflection, final XOR, augmentation/direct convention, transmitted bit order and expected residue. These details can change the final bits; the small zero-initialized example is not a standards-compliant CRC-16/CRC-32 implementation. [MathWorks' CRC generator documentation](https://www.mathworks.com/help/comm/ref/generalcrcgenerator.html) distinguishes direct and indirect configurations. CRC alone normally flags failure rather than reconstructing arbitrary data; combine it with ARQ or FEC as needed.

### 13.7 Hamming (7,4) Encoding from Parity Equations

A Hamming (7,4) code carries four data bits with three even-parity bits. Number positions **left to right** from 1 through 7 and reserve powers of two for parity:

| Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Role | $p_1$ | $p_2$ | $d_1$ | $p_4$ | $d_2$ | $d_3$ | $d_4$ |
| Binary position | 001 | 010 | 011 | 100 | 101 | 110 | 111 |

Parity $p_1$ covers positions whose least-significant position bit is 1: 1,3,5,7. Parity $p_2$ covers 2,3,6,7; parity $p_4$ covers 4,5,6,7. Setting each complete check to zero gives

$$p_1\oplus d_1\oplus d_2\oplus d_4=0\ \Rightarrow\ p_1=d_1\oplus d_2\oplus d_4,$$

$$p_2\oplus d_1\oplus d_3\oplus d_4=0\ \Rightarrow\ p_2=d_1\oplus d_3\oplus d_4,$$

$$p_4\oplus d_2\oplus d_3\oplus d_4=0\ \Rightarrow\ p_4=d_2\oplus d_3\oplus d_4.$$

For information `1011`, $(d_1,d_2,d_3,d_4)=(1,0,1,1)$:

$$p_1=1\oplus0\oplus1=0,\quad p_2=1\oplus1\oplus1=1,\quad p_4=0\oplus1\oplus1=0.$$

Thus $[p_1,p_2,d_1,p_4,d_2,d_3,d_4]=[0,1,1,0,0,1,1]$, giving the requested **`0110011`**.

```mermaid
flowchart LR
    D[Four bits d1 d2 d3 d4] --> P[Compute three even-parity XOR equations]
    D --> PLACE[Place data at positions 3 5 6 7]
    P --> PACK[Place parity at positions 1 2 4]
    PLACE --> C[Assemble seven-bit codeword]
    PACK --> C
```

The parity-check matrix, with rows ordered $s_1,s_2,s_4$, is

$$H=\begin{bmatrix}
1&0&1&0&1&0&1\\
0&1&1&0&0&1&1\\
0&0&0&1&1&1&1
\end{bmatrix}.$$

For row codeword $\mathbf c$, valid words satisfy

$$\boxed{H\mathbf c^T=\mathbf0\quad\text{over GF(2)}.}$$

Each row is exactly one parity equation; matrix multiplication means XOR of selected bits, not ordinary real-valued weighted addition. A generator consistent with this placement is

$$G=\begin{bmatrix}
1&1&1&0&0&0&0\\
1&0&0&1&1&0&0\\
0&1&0&1&0&1&0\\
1&1&0&1&0&0&1
\end{bmatrix},\qquad \mathbf c=\mathbf dG\pmod2.$$

$HG^T=0$ ensures every generated word satisfies the checks. Parity-check columns are the distinct nonzero binary position labels. None is zero and no two sum to zero, excluding nonzero codewords of weight 1 or 2. Columns 1,2,3 do sum to zero, giving a weight-3 codeword. Therefore $d_{min}=3$, rate is $4/7$, and the guaranteed correction radius is 1.

### 13.8 Syndrome Decoding and SECDED

For received row $\mathbf v=\mathbf c\oplus\mathbf e$, calculate

$$\mathbf s=H\mathbf v^T=H\mathbf c^T\oplus H\mathbf e^T=H\mathbf e^T.$$

If exactly position $j$ is wrong, $\mathbf e$ is a unit vector and the syndrome equals column $j$ of $H$. Hence

$$j=s_1+2s_2+4s_4,$$

or binary string $(s_4s_2s_1)$. The numeric position decoding assumes the matrix/position convention above; other layouts need the corresponding lookup.

For received **`0110001`**, compute each check explicitly:

$$s_1=v_1\oplus v_3\oplus v_5\oplus v_7=0\oplus1\oplus0\oplus1=0,$$

$$s_2=v_2\oplus v_3\oplus v_6\oplus v_7=1\oplus1\oplus0\oplus1=1,$$

$$s_4=v_4\oplus v_5\oplus v_6\oplus v_7=0\oplus0\oplus0\oplus1=1.$$

Thus $\mathbf s=[0,1,1]^T$, binary $110$, so $j=6$. Flip the sixth bit from 0 to 1 to restore **`0110011`**, and extract positions 3,5,6,7 to recover **`1011`**. Rechecking gives zero syndrome.

```mermaid
flowchart LR
    V[Seven received bits] --> H[Compute H times received column modulo two]
    H --> S[Form syndrome s1 s2 s4]
    S --> POS[Position j equals s1 plus twice s2 plus four times s4]
    POS --> COR[If j nonzero flip position j under single-error assumption]
    COR --> DATA[Recheck parity and extract data positions]
```

A zero syndrome can also arise from an undetected nonzero codeword error. Two errors can produce a nonzero syndrome that looks like a single error at another position: flipping positions 1 and 2 gives column 1 XOR column 2 = column 3. A blind single-error decoder then flips position 3 and outputs a different valid word. This is why distance-3 detection capability must not be confused with simultaneous SECDED behavior.

**Extended Hamming SECDED:** append an overall even-parity bit $p_8=\bigoplus_{i=1}^7c_i$. The (8,4) extension has distance 4: odd-weight distance-3 differences gain a parity difference, and even-weight nonzero differences already have weight at least 4. It corrects one error and distinguishes all double errors under the at-most-two-error assumption. With $q$ equal to XOR of all eight received bits:

| Seven-bit syndrome | Overall check $q$ | Interpretation for at most two errors |
|---|---|---|
| Zero | 0 | No error detected |
| Nonzero | 1 | Single error in positions 1–7; correct the indexed bit |
| Zero | 1 | Single error in overall parity position 8 |
| Nonzero | 0 | Double error detected; do not perform single-bit correction |

For `0110011`, weight is four, so $p_8=0$ and extended word is `01100110`. Three or more errors can still cause miscorrection or undetected corruption. SECDED means a designed single-error-correction/double-error-detection capability, not arbitrary multiple-error recovery.

### 13.9 Convolutional Encoder: Generators, Memory, and Termination

Use a rate-1/2 feedforward encoder with generator bit patterns **111** and **101**. Let input $u[t]$ be a binary bit at integer trellis time $t$, and pre-input state $(m_1,m_2)=(u[t-1],u[t-2])$. Initialize state to `(0,0)`. Outputs, emitted in the order $v_0$ then $v_1$, are

$$\boxed{v_0[t]=u[t]\oplus m_1\oplus m_2,\qquad v_1[t]=u[t]\oplus m_2.}$$

After generating outputs, update $(m'_1,m'_2)=(u[t],m_1)$. With delay operator $D$, polynomials are $g_0(D)=1+D+D^2$ and $g_1(D)=1+D^2$. Here arithmetic is GF(2); this is a tapped XOR delay network, not a real-valued analog filter. Memory is two bits, constraint length $K=3$ including current input, and there are $2^{K-1}=4$ states.

```mermaid
flowchart LR
    U[Current input u] --> R1[Delay register m1]
    R1 --> R2[Delay register m2]
    U --> X0[XOR u m1 m2 for v0]
    R1 --> X0
    R2 --> X0
    U --> X1[XOR u m2 for v1]
    R2 --> X1
    X0 --> OUT[Emit v0 then v1]
    X1 --> OUT
```

**Input `1011` with zero-initialized memory:**

| Time | Input | State before | Output pair $(v_0v_1)$ | State after |
|---|---|---|---|---|
| 0 | 1 | 00 | 11 | 10 |
| 1 | 0 | 10 | 10 | 01 |
| 2 | 1 | 01 | 00 | 10 |
| 3 | 1 | 10 | 01 | 11 |
| 4 | 0, termination | 11 | 01 | 01 |
| 5 | 0, termination | 01 | 11 | 00 |

The four input bits alone produce **`11 10 00 01` = `11100001`**, ending in state 11. Two zero tail inputs flush the memory, giving **`11 10 00 01 01 11` = `111000010111`**, ending in 00. The nominal encoder rate is 1/2; this short terminated frame carries only 4 information bits in 12 transmitted bits, effective rate 1/3 before other overhead. Longer frames reduce the relative tail cost. Tail-biting is a different boundary-state construction, not equivalent to blindly initializing state zero.

### 13.10 Trellises and Hard-Decision Viterbi Decoding

A trellis repeats the encoder's state-transition graph at each input time. Label each branch with input/output. For state ID $s=2m_1+m_2$, the complete transition table is:

| State | Input | Output pair | Next state |
|---|---|---|---|
| 00 | 0 | 00 | 00 |
| 00 | 1 | 11 | 10 |
| 01 | 0 | 11 | 00 |
| 01 | 1 | 00 | 10 |
| 10 | 0 | 10 | 01 |
| 10 | 1 | 01 | 11 |
| 11 | 0 | 01 | 01 |
| 11 | 1 | 10 | 11 |

```mermaid
flowchart LR
    S0[Time 0 state 00] -->|0 / 00| A[Time 1 state 00]
    S0 -->|1 / 11| B[Time 1 state 10]
    A -->|0 / 00| C[Time 2 state 00]
    A -->|1 / 11| D[Time 2 state 10]
    B -->|0 / 10| E[Time 2 state 01]
    B -->|1 / 01| F[Time 2 state 11]
```

This shows the first two reachable stages from zero state; a full trellis continues using all four states and the transition table. Paths represent candidate input sequences. Paths reaching the same state have identical possible future encoder behavior, so only the best prefix for each state needs to survive.

For hard observations $\mathbf r_t$ of each output pair, use branch metric $b_t(s,u)=d_H(\mathbf r_t,\mathbf v(s,u))$. This is maximum likelihood for independent equally reliable bit errors with crossover probability $p<1/2$: negative log likelihood differs from Hamming distance only by a positive scale and a path-independent constant. Unequal bit reliability requires more informative metrics. This is maximum-likelihood sequence estimation (MLSE) over the permitted code paths under the memoryless channel model, not necessarily bitwise maximum-a-posteriori decoding.

Let $P_t(s)$ be the best cumulative metric after $t$ branches. Initialize $P_0(00)=0$ and other states to infinity. The add-compare-select recursion is

$$P_{t+1}(s')=\min_{(s,u):\,f(s,u)=s'}\left[P_t(s)+b_t(s,u)\right].$$

Store each winning predecessor and input bit, then traceback from a known terminated final state, or from the minimum-metric final state for an appropriate unconstrained frame. Equal-metric ties need a deterministic policy; they need not have a unique correct explanation. Exact full-frame traceback and finite-depth streaming traceback are different implementations.

**Worked corrupted terminated frame:** transmit `111000010111`, but invert its first bit to receive `011000010111`, observed pairs `01 10 00 01 01 11`. The path metrics in state order 00,01,10,11 are:

| Processed pairs | $P(00)$ | $P(01)$ | $P(10)$ | $P(11)$ |
|---|---|---|---|---|
| None | 0 | infinity | infinity | infinity |
| 01 | 1 | infinity | 1 | infinity |
| 01,10 | 2 | 1 | 2 | 3 |
| 01,10,00 | 2 | 3 | 1 | 3 |
| Through fourth pair 01 | 3 | 3 | 3 | 1 |
| Through fifth pair 01 | 4 | 1 | 4 | 3 |
| Through final pair 11 | 1 | 4 | 3 | 4 |

Traceback constrained to final state 00 gives input `101100` with total metric 1. Removing the two known tail bits recovers `1011`. This is a verified finite example, not a guarantee that any arbitrary error count in a terminated convolutional frame can be corrected. Convolutional-code performance involves path structure/free distance as well as frame boundaries; do not transfer a block-code distance bound without defining the finite code.

```mermaid
flowchart TD
    R[Receive next pair or soft observation] --> BM[Compute branch metrics]
    PM[Previous path metrics] --> ACS[Add compare and select per next state]
    BM --> ACS
    ACS --> STORE[Store survivor predecessor and input]
    ACS --> PM
    STORE --> TB[Traceback from chosen final state]
    TB --> B[Recover input sequence and remove known tails]
```

### 13.11 Soft Decoding and Log-Likelihood Ratios

A hard bit discards distance from its decision threshold. A soft observation preserves confidence; a sample barely on one side and a sample far from the threshold should not carry the same decoding weight. Soft Viterbi uses likelihood-derived or Euclidean branch metrics and still finds a most likely sequence under its channel model. It does not directly produce all posterior bit probabilities; soft-output algorithms such as BCJR/SOVA address different outputs useful in iterative decoding.

Use the sign convention

$$\boxed{L(b\mid y)=\ln\frac{P(b=0\mid y)}{P(b=1\mid y)}.}$$

Positive LLR favors zero, negative favors one, and zero indicates equal posterior probability. Magnitude expresses confidence; LLRs are dimensionless. Posterior probability follows by solving $e^L=P_0/(1-P_0)$:

$$P(b=0\mid y)=\frac1{1+e^{-L}}.$$

For BPSK map $0\to+A$, $1\to-A$, observation $y=\pm A+n$, and real $n\sim\mathcal N(0,\sigma^2)$, Bayes' rule gives

$$\begin{aligned}
L(b\mid y)&=\ln\frac{p(y\mid0)}{p(y\mid1)}+\ln\frac{P(0)}{P(1)}\\
&=\frac{(y+A)^2-(y-A)^2}{2\sigma^2}+\ln\frac{P(0)}{P(1)}\\
&=\frac{2Ay}{\sigma^2}+\ln\frac{P(0)}{P(1)}.
\end{aligned}$$

With equal priors and $\sigma^2=N_0/2$, $L=4Ay/N_0$. For $A=1$, $y=0.2$ and $N_0=0.5$, $L=1.6$ and $P(0\mid y)\approx0.832018$. With $y=-0.2$, the sign reverses. A convention defining $\ln(P_1/P_0)$ reverses all signs, so interface agreement is essential. The coded-bit amplitude/energy and noise model must match [Lesson 1.12's normalization](#1212-ebn0-snr-and-complex-awgn-conventions); post-decoder BER is not the uncoded BPSK curve.

For a trellis branch whose expected coded bits are $v_i$ and channel likelihood LLRs are $L_i$, an additive cost up to an observation-only constant is $-\tfrac12\sum_i(1-2v_i)L_i$. Equivalently use $\sum_i|y_i-A(1-2v_i)|^2$ for equal-variance AWGN. For example, expected bit 0 gives different squared errors for samples −0.05 and −2 even though both hard-slice to 1; a soft decoder distinguishes the reliability. Avoid double-counting priors or treating correlated observations as independent without a model.

### 13.12 Turbo Codes and Iterative Extrinsic Information

A common parallel turbo code uses two recursive systematic convolutional constituent encoders. The second sees an interleaved version of the same information sequence. Transmit the systematic bits once and parity streams from both encoders; this is nominal rate 1/3 before puncturing, tail bits, CRC or rate matching. The feedforward 111/101 example above is not by itself a complete recursive turbo constituent specification.

```mermaid
flowchart LR
    U[Information sequence] --> SYS[Systematic stream once]
    U --> E1[Recursive systematic constituent encoder 1]
    U --> PI[Interleaver permutation]
    PI --> E2[Recursive systematic constituent encoder 2]
    E1 --> P1[Parity stream 1]
    E2 --> P2[Parity stream 2]
    SYS --> MUX[Multiplex systematic and both parity streams]
    P1 --> MUX
    P2 --> MUX
```

At the receiver, two soft-input/soft-output constituent decoders exchange information through matching interleaver/deinterleaver permutations. A conceptual decomposition is

$$L_{post}=L_{channel}+L_{prior}+L_{extrinsic},\qquad
L_{extrinsic}=L_{post}-L_{channel}-L_{prior}.$$

The transferred message should be newly inferred **extrinsic** information, rather than merely recycling the same channel sample as independent evidence. The second decoder can resolve ambiguities left by the first using a different ordering of constraints. Iterations can improve performance, but gain is not unlimited: finite block size, interleaver design, low-weight structures, quantization, convergence, stopping rules and decoder approximations matter. Turbo decoding can approach strong performance with substantial memory/latency; it does not guarantee correction of every block below a simple error-count threshold. Interleaving rearranges errors/constraints but adds no redundancy by itself.

### 13.13 LDPC Matrices, Tanner Graphs, and Message Passing

A low-density parity-check code uses a sparse binary matrix $H$. Valid codewords satisfy $H\mathbf c^T=0$ over GF(2). If $H$ has $n$ columns and rank $r_H$, then $k=n-r_H$ and $R_c=1-r_H/n$. Counting matrix rows instead of rank is only valid when those rows are independent. Sparsity makes local parity constraints and iterative computation manageable; the matrix size, degree distribution and cycle structure strongly affect performance.

A small teaching matrix is

$$H_{toy}=\begin{bmatrix}
1&1&0&1&0&0\\
0&1&1&0&1&0\\
1&0&1&0&0&1
\end{bmatrix}.$$

Its constraints are $c_1\oplus c_2\oplus c_4=0$, $c_2\oplus c_3\oplus c_5=0$, and $c_1\oplus c_3\oplus c_6=0$. The last three columns form an identity matrix, proving row rank 3 and rate 3/6. Choosing data $(c_1,c_2,c_3)=(1,0,1)$ gives $(c_4,c_5,c_6)=(1,1,0)$, codeword `101110`. This tiny example illustrates structure, not the performance of a long optimized LDPC code.

```mermaid
flowchart LR
    V1[Variable c1] --> C1[Check 1]
    V1 --> C3[Check 3]
    V2[Variable c2] --> C1
    V2 --> C2[Check 2]
    V3[Variable c3] --> C2
    V3 --> C3
    V4[Variable c4] --> C1
    V5[Variable c5] --> C2
    V6[Variable c6] --> C3
```

This Tanner graph has a variable node per bit, check node per parity equation, and an edge for each matrix 1. Arrows show incidence; decoder messages travel in both directions. Let $\mathcal N(v)$ and $\mathcal N(c)$ be neighboring checks/variables, and $L_v$ the channel LLR using positive-for-zero convention. A sum-product LLR iteration uses extrinsic edge messages

$$L_{v\to c}=L_v+\sum_{c'\in\mathcal N(v)\setminus\{c\}}L_{c'\to v},$$

$$L_{c\to v}=2\operatorname{atanh}\left[\prod_{v'\in\mathcal N(c)\setminus\{v\}}\tanh\left(\frac{L_{v'\to c}}2\right)\right].$$

The check update expresses even-parity consistency; excluding the recipient's own previous contribution avoids immediately counting the same information twice. A hardware-friendly **min-sum** approximation is

$$L_{c\to v}\approx\left(\prod_{v'\ne v}\operatorname{sign}L_{v'\to c}\right)
\min_{v'\ne v}|L_{v'\to c}|.$$

Normalized or offset min-sum adjusts the magnitude to reduce approximation bias. Compute final bit belief $L_v^{post}=L_v+\sum_{c\in\mathcal N(v)}L_{c\to v}$, decide 0 for nonnegative LLR and 1 otherwise, then test the syndrome. A zero syndrome permits early stopping but can represent a wrong codeword; iteration limits and CRC checks remain useful. On graphs with cycles, message independence is approximate and convergence is not guaranteed. FPGA/ASIC decoders use schedules, parallel check/variable processing, quantized messages and large interconnect memories; finite precision can cause saturation and error floors.

### 13.14 Polar Transforms, Frozen Bits, and Decoding

Channel polarization combines repeated uses of a physical channel into synthesized bit channels with different reliabilities under a sequential decoding model. As block length grows, many become very reliable or very unreliable under the construction's assumptions. Information occupies selected reliable indices; other **frozen bits** are fixed and known to the decoder, usually zero. They are not zero-amplitude transmitted waveform samples. Reliability depends on channel/construction, block length and index-order convention; an arbitrary chosen set is not automatically optimal.

Over GF(2), the length-2 kernel and row-vector transform are

$$F=\begin{bmatrix}1&0\\1&1\end{bmatrix},\qquad
[x_0,x_1]=[u_0,u_1]F=[u_0\oplus u_1,u_1].$$

```mermaid
flowchart LR
    U0[Input u0] --> XOR[XOR upper and lower inputs]
    U1[Input u1] --> XOR
    XOR --> X0[Output x0 equals u0 XOR u1]
    U1 --> X1[Output x1 equals u1]
    X0 --> REC[Recursively combine kernels for longer blocks]
    X1 --> REC
```

For $N=2^m$, repeated kernels give $F^{\otimes m}$, with any specified bit-reversal/permutation handled consistently. Here use **no bit reversal**. At $N=4$,

$$F^{\otimes2}=\begin{bmatrix}
1&0&0&0\\1&1&0&0\\1&0&1&0\\1&1&1&1
\end{bmatrix},$$

so $x_0=u_0\oplus u_1\oplus u_2\oplus u_3$, $x_1=u_1\oplus u_3$, $x_2=u_2\oplus u_3$, $x_3=u_3$. As an algebra-only example, freeze $u_0=u_1=0$ and insert information $(u_2,u_3)=(1,1)$: `0011` transforms to `0101`. The chosen frozen set is illustrative; a real construction chooses it from channel reliability and standard rules.

Successive-cancellation (SC) decoding processes synthesized bits in order, inserts known frozen values, and uses prior decisions to compute later likelihoods. At the basic kernel, LLR operations include

$$f(a,b)=2\operatorname{atanh}(\tanh(a/2)\tanh(b/2)),\qquad
g(a,b,\hat u)=b+(1-2\hat u)a.$$

Here $a,b$ are input LLRs and $\hat u$ is an earlier binary decision; these are not constellation coordinates. A wrong early SC decision can affect later ones. Successive-cancellation list decoding retains several candidate paths, trading memory/computation for better finite-length performance; CRC-aided list decoding can select a candidate passing an outer CRC, still with residual failure probability. See [Arıkan's original polarization paper](https://arxiv.org/abs/0807.3917) for the asymptotic construction and assumptions. Finite-length practical performance and rate matching require more than quoting the capacity-achieving result.

### 13.15 Source Coding, Modern Links, and Hardware

[G.711](#62-g711-8-khz-8-bits-and-ds0) and [G.726 ADPCM](#76-adpcm-g726-and-rateerror-tradeoffs) represent/compress speech samples. Their codewords are not in themselves a guarantee of channel-error correction. Source coding exploits signal structure or quantizes it; channel coding adds structured redundancy for transport. A radio can channel-code the bits from either speech codec, and a correctly decoded radio packet still contains the source codec's original quantization loss.

Wireless links combine channel coding with the modulation, channel estimates, soft demapping and [AMC](#1213-modulation-order-raised-cosine-bandwidth-and-adaptation) already covered. A meaningful coding comparison states information-bit energy, effective rate, block length, decoder iterations/complexity, channel model, and BER or block-error target. Adding redundancy without specifying fixed power/rate/bandwidth conventions is not a complete coding-gain claim. Bursts from fades may motivate interleaving; it redistributes errors while increasing latency, rather than correcting them alone.

[3GPP TS 38.212 V19.2.0](https://www.etsi.org/deliver/etsi_ts/138200_138299/138212/19.02.00_60/ts_138212v190200p.pdf), Tables 5.3-1/5.3-2 and the relevant coding clauses, specifies LDPC for NR shared transport data such as UL-SCH/DL-SCH, and Polar coding for broadcast-channel transport and specified control functions such as DCI. UCI can use Polar or small-block coding depending on the defined payload/procedure. Do not simplify this to “all 5G control bits use Polar.” Here BCH denotes the NR **broadcast transport channel**, not necessarily a Bose–Chaudhuri–Hocquenghem code. CRC attachment, segmentation, lifting/base graphs, interleaving, puncturing and rate matching are integral to compliant implementations.

Satellite/space links use error control to operate with weak signals and costly retransmission delay. Convolutional, concatenated, Turbo and LDPC schemes appear in CCSDS telemetry specifications; the [2022 telemetry synchronization/channel-coding issue](https://ccsds.org/Pubs/131x0b4s.pdf) is a historical primary example, not the current implementation target. Consult the [CCSDS publication catalog](https://ccsds.org/publications/) and the mission profile for the applicable version and code. A short 111/101 teaching encoder is not automatically a satellite-standard modem.

FPGA/ASIC parity/CRC encoders use XOR networks and shift registers. Hamming decoders use syndrome logic and bit selection. Viterbi implementations require branch metrics, add-compare-select units, path-metric storage/normalization, survivor memory and traceback. Turbo/LDPC/list-Polar decoders add substantial iterative or path memory and routing. Throughput, block latency, quantized LLR range, saturation, iteration caps, resets, accepted-bit timing and codeword alignment must be designed together. Integer path metrics should not overflow silently; subtracting a common minimum preserves relative path ordering. These are architecture connections, not measured implementation results or new HDL modules in this lesson.

### 13.16 MATLAB Laboratory and Declared Scope

Run [communication_examples/error_control_coding_demo.m](communication_examples/error_control_coding_demo.m) from the project root:

```matlab
run('communication_examples/error_control_coding_demo.m')
```

The base-MATLAB script implements even/odd parity, MSB-first zero-initialized CRC division and an independent serial remainder recurrence, Hamming (7,4) encoding/syndrome correction, the 111/101 convolutional encoder, and a full-frame hard Viterbi decoder. Its state convention is $s=2m_1+m_2$ with zero start and explicit final state for terminated examples; branch output order is $v_0,v_1$. Ties keep the first incoming path visited in ascending state/input order. All worked examples are assertions, not merely printed expected strings.

The script enumerates all 16 Hamming messages and all seven single-bit positions, computes minimum distances of ordinary/extended Hamming words, checks CRC single-bit and short-burst detection plus a deliberately undetected polynomial multiple, and checks convolutional/Viterbi round trips. A path-metric plot for the corrupted terminated example is educational; no random-channel coding gain, BER curve, soft Viterbi, Turbo/LDPC/Polar decoder, hardware timing or standard conformance is claimed. MATLAB execution and rendering status are recorded in the log; independent Python checking is reported separately and does not establish that MATLAB ran.

### 13.17 Comparison and Formula Sheet

| Mechanism | Detects errors? | Corrects without retransmission? | Main cost or limitation |
|---|---|---|---|
| Parity check | All odd-weight patterns under declared parity | Not general single-bit correction | Even-weight errors can pass; no unique position information |
| CRC | Generator/length-dependent, with guaranteed bounded burst detection | Normally used for detection | Some nonzero multiples of generator pass; convention details matter |
| Hamming (7,4) | Distance-3 membership checks | One bit guaranteed | Blind correction can miscorrect multiple errors |
| Extended Hamming SECDED | Single errors and all doubles under designed model | One bit, with double-error flag | Higher-weight errors remain possible |
| Convolutional + Viterbi | Decoder can choose likely sequences; CRC often added | Yes, under metric/channel assumptions | State complexity, termination, survivor memory and noise dependence |
| Turbo | Outer check can detect residual failures | Iterative FEC | Interleaver/block latency, iterations and error floors |
| LDPC | Parity checks and optional outer CRC | Iterative FEC | Graph/code design, convergence, memory and quantization |
| Polar | Frozen constraints and optional CRC-aided selection | SC/list FEC | Reliability construction, finite-length behavior and list complexity |
| ARQ | Requires an error/loss detection mechanism | Recovery uses retransmission | Feedback, extra airtime, latency and timeout management |

| Concept | Formula | Qualification |
|---|---|---|
| Block rate | $R_c=k/n$ | Effective frame rate includes tails and other redundancy |
| Information rate | $R_{info}=R_s\log_2(M)R_c$ | No uncounted noncoding overhead |
| Hamming distance | $d_H(\mathbf x,\mathbf y)=w_H(\mathbf x\oplus\mathbf y)$ | Equal-length binary words |
| Guaranteed detection | $d_{min}-1$ | Code-membership testing, not a simultaneous decoder promise |
| Guaranteed correction | $\lfloor(d_{min}-1)/2\rfloor$ | Unique decoding for every pattern within radius |
| Even / odd parity | $p_e=\bigoplus_i d_i$; $p_o=1\oplus p_e$ | Append at the declared position |
| CRC generation | $R=x^rM\bmod G$; $C=x^rM+R$ | GF(2), degree-$r$ generator and explicit CRC convention |
| CRC error test | $(C+E)\bmod G=E\bmod G$ | Undetected exactly when $G$ divides $E$ |
| Linear-code validity | $H\mathbf c^T=0$; $HG^T=0$ | Modulo-2 matrix arithmetic |
| Syndrome | $\mathbf s=H\mathbf v^T=H\mathbf e^T$ | Valid transmitted codeword |
| Hamming position | $j=s_1+2s_2+4s_4$ | This chapter's left-to-right positions and row order |
| Convolutional outputs | $v_0=u\oplus m_1\oplus m_2$; $v_1=u\oplus m_2$ | State update $(m_1,m_2)\leftarrow(u,m_1)$ |
| Viterbi update | $P_{t+1}(s')=\min[P_t(s)+b_t(s,u)]$ | Minimize over valid predecessor branches |
| Positive-for-zero LLR | $L=\ln(P_0/P_1)$; $P_0=1/(1+e^{-L})$ | State whether likelihood or posterior includes priors |
| AWGN BPSK LLR | $L=2Ay/\sigma^2=4Ay/N_0$ | Equal priors, $0\to+A$, real variance $N_0/2$ |
| LDPC dimension | $k=n-\operatorname{rank}_{GF(2)}H$ | Rows may be dependent |
| Polar kernel | $[x_0,x_1]=[u_0\oplus u_1,u_1]$ | GF(2), declared bit ordering |

### 13.18 Worked Examination Questions

1. **Calculate code rate and throughput.** A (7,4) block code has $R_c=4/7$. QPSK at 1 Msymbol/s carries 2 Mbit/s coded and $8/7\approx1.142857$ Mbit/s of information before other overhead. Codeword-to-symbol packing must avoid uncounted padding.

2. **Calculate Hamming distance.** For `101101` and `100001`, XOR gives `001100`, weight 2, so distance is 2. A distance is a count of differing bit positions, not their numeric binary-value difference.

3. **Derive correction capability for distance 5.** Detection-only membership checking guarantees up to 4 errors. Unique correction of every pattern is limited to $\lfloor(5-1)/2\rfloor=2$, because two radius-2 balls cannot overlap when centers are distance at least 5.

4. **Generate both parities for `1101`.** Its XOR is 1, hence even-parity append bit is 1 and odd-parity append bit is 0. Resulting words `11011` and `11010` have four and three ones respectively. Two inversions can preserve either parity class.

5. **Compute the required CRC.** `1101` becomes dividend `1101000` under generator `1011`. Aligned XORs give `0110000`, `0011100`, `0001010`, `0000001`; take final three bits `001`. Transmit `1101001`; division of that full word yields remainder `000`.

6. **Give an undetected CRC error.** Add error `0001011`, a generator multiple, to codeword `1101001` to obtain `1100010`. Its remainder is still zero. The degree-3 generator nevertheless detects every nonzero burst spanning at most three positions under the stated convention.

7. **Encode Hamming information `1011`.** Data occupy 3,5,6,7. Even parities are $p_1=1\oplus0\oplus1=0$, $p_2=1\oplus1\oplus1=1$, $p_4=0\oplus1\oplus1=0$. Assembly yields `0110011`.

8. **Correct received `0110001`.** Checks give $(s_1,s_2,s_4)=(0,1,1)$. Position is $0+2+4=6$; flip the sixth bit to restore `0110011`, then extract `1011`. The numeric syndrome only works with the declared bit/matrix convention.

9. **Why can a Hamming decoder miscorrect two errors?** Positions 1 and 2 together have syndrome column 1 XOR column 2 = column 3. A single-error decoder flips position 3, producing a wrong valid codeword. Detection-only distance guarantees do not automatically survive forced correction.

10. **Use SECDED checks.** For nonzero seven-bit syndrome and overall eight-bit parity 0, classify as a double error under the at-most-two-error model and do not flip a single position. Zero seven-bit syndrome with overall parity 1 indicates the added parity bit itself is wrong.

11. **Encode `1011` convolutionally.** Start 00, use outputs $(u\oplus m_1\oplus m_2,u\oplus m_2)$ and shift after each input. Output pairs are `11 10 00 01`; final state is 11. Appending two zero inputs adds `01 11`, returning to 00. Effective terminated payload rate is $4/12=1/3$.

12. **Decode a damaged convolutional frame.** Received pairs `01 10 00 01 01 11` are one bit from the terminated reference. Hard Viterbi ending in 00 has final metric 1 and traceback input `101100`. Remove the two known tails to obtain `1011`; metric 1 is not proof that every one-error example under every boundary convention behaves identically.

13. **Interpret an LLR.** With $A=1,y=0.2,N_0=0.5$ and equal priors, $L=4(1)(0.2)/0.5=1.6$. Positive favors 0 and $P_0=1/(1+e^{-1.6})\approx0.832018$. Using the opposite log-ratio convention reverses the sign but not the underlying probabilities.

14. **Check the toy LDPC word.** For `101110`, the three parity sums are $1\oplus0\oplus1=0$, $0\oplus1\oplus1=0$, and $1\oplus1\oplus0=0$. Thus it is valid. With three independent checks on six bits, rate is $(6-3)/6=1/2$.

15. **Apply a Polar kernel and extension.** Inputs $(u_0,u_1)=(1,1)$ give $(0,1)$. At length 4 under the no-bit-reversal matrix, input `0011` gives `0101`. Frozen locations are a construction choice; the algebra alone does not establish their reliability.

16. **Distinguish source coding, FEC and ARQ.** G.711/G.726 produce speech representations. FEC adds transport redundancy so the receiver can infer likely transmitted bits locally. ARQ retransmits after detected errors/loss. A system can use all three; channel correction does not undo the original speech quantization loss.

### 13.19 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| More repeated bits always means an efficient code | Useful redundancy must be structured and judged with rate, energy, bandwidth and decoder cost |
| A parity bit locates a single error | It flags a parity change but does not uniquely identify its position |
| CRC division uses ordinary subtraction or carries | It uses GF(2) XOR arithmetic |
| Every CRC detects every odd error count | That guarantee requires appropriate generator factors; the example generator lacks the factor $x+1$ |
| A zero CRC or syndrome proves no corruption | Nonzero undetected codeword/generator-multiple errors exist |
| A code with distance 3 safely corrects singles and flags all doubles | A forced single-error decoder can miscorrect doubles; SECDED adds an overall check |
| Syndrome binary order is universal | Matrix row order and bit-position numbering determine the lookup |
| Constraint length equals number of memory bits | For this rate-1/2 encoder, memory 2 gives constraint length 3 |
| Nominal convolutional rate includes all tail overhead | Effective short-frame rate can be lower |
| Viterbi always returns correct bits | It selects a most likely path under a metric/model and boundary assumptions |
| Soft decoding means only using nonbinary numbers | Values must represent meaningful likelihood/reliability with consistent signs and scaling |
| Interleaving itself corrects errors | It rearranges positions and can assist a code, but adds no redundancy alone |
| LDPC rate is always one minus row count divided by columns | Rank, not raw row count, determines dimension when checks are dependent |
| Frozen Polar bits mean no transmitted energy at those positions | They are known encoder inputs; the transform mixes them into transmitted coded bits |
| All NR control bits use Polar coding | Specified functions use Polar; some UCI payloads use small-block coding |
| Speech companding or ADPCM is channel FEC | Those are source representations; protection of their transported bits is a separate function |

**Revision:** noise can corrupt decisions, so channel codes constrain valid transmitted sequences with computable redundancy. Rate $k/n$ trades redundancy against information throughput. Minimum distance bounds guaranteed detection/correction, but decoding outside a guaranteed radius can miscorrect. Parity checks odd-weight changes; CRC computes a GF(2) polynomial remainder with generator/length/convention-dependent guarantees. Hamming (7,4) uses three position-label checks to locate a single error; adding overall parity gives SECDED under its error model. Convolutional codes add memory, and Viterbi keeps survivor paths in a trellis using hard or soft metrics. LLRs preserve reliability for iterative Turbo/LDPC and SC/list-Polar decoding. Real systems combine source coding, modulation, FEC, CRC and sometimes ARQ; performance and hardware claims require explicit rate, noise, state, framing and validation conventions.

## Lesson 1.14 — Multiplexing

This chapter expands the introduction in [Section 1.5](#15-multiplexing-pcm-and-milestones) while preserving the existing [PCM and telephony derivations](#chapter-6--pcm-and-digital-telephony). Prerequisites include [sampling](#chapter-3--sampling-theory), [line coding](#chapter-10--line-coding-and-clock-recovery-lesson-110), [carrier modulation](#lesson-112--digital-modulation), and [coding-rate/overhead accounting](#132-code-rate-block-codes-and-information-throughput). The central question is how independent streams share one physical resource without losing their identities or exceeding what the link can transport.

### 14.1 Why Multiplexing Is Needed

A separate cable, fiber or radio chain for every source can be expensive and wasteful, especially when sources are slow or intermittent. A **multiplexer (MUX)** combines distinguishable input streams into an aggregate signal. A **demultiplexer (DEMUX)** uses the corresponding frequency plan, slot schedule, wavelength selection or packet identifiers to recover the intended outputs. Combining signals without a separation rule merely creates interference.

```mermaid
flowchart LR
    A[Source A] --> M[Multiplexer]
    B[Source B] --> M
    C[Source C] --> M
    M --> L[Shared physical link]
    L --> D[Demultiplexer]
    D --> OA[Recovered A]
    D --> OB[Recovered B]
    D --> OC[Recovered C]
    PLAN[Shared allocation timing or identifiers] --> M
    PLAN --> D
```

The resource may be frequency, time, wavelength, spatial mode, or a combination. Multiplexing improves utilization and infrastructure sharing; it does not create unlimited channel capacity. If payload input rates are $R_i$ bit/s, total offered payload is $R_{offered}=\sum_iR_i$. A link of physical line rate $C_{line}$ bit/s and useful-payload fraction $\eta$ has service budget $C_{payload}=\eta C_{line}$. Sustained offered load above that budget causes growing backlog or loss unless sources are throttled. Bursty sources may have peak sum above the link rate even when mean load is below it.

For independently usable parallel channels with achievable rates $C_i$, their aggregate nominal rate is $\sum_i C_i$ under those operating assumptions. This is not proof that one fixed-bandwidth/noise-limited channel can transport any arbitrary sum. Analog channel bandwidths in Hz and digital rates in bit/s must not be added as if they were the same quantity; conversion depends on modulation, pulse shaping, coding, SNR and overhead.

**Multiplexing versus multiple access:** multiplexing describes combining/separating streams, whereas multiple access describes how distinct users or stations obtain shared transmission resources. Frequency or time partitioning can serve either purpose. A centralized combiner is common in multiplexing examples, but the distinction is functional rather than an absolute rule that one must have exactly one transmitter box.

### 14.2 FDM: Separate Frequency Bands and Guard Allocation

Frequency division multiplexing (FDM) places different signals into allocated frequency bands simultaneously. Carrier modulation translates each baseband spectrum. The receiver selects a band and translates it back. For real double-sideband suppressed-carrier modulation,

$$s(t)=\sum_{i=1}^{N}x_i(t)\cos(2\pi f_{c,i}t),$$

$$S(f)=\frac12\sum_{i=1}^{N}\left[X_i(f-f_{c,i})+X_i(f+f_{c,i})\right].$$

Here $x_i(t)$ is channel $i$'s baseband waveform, $X_i(f)$ its CTFT, $f_{c,i}$ its carrier in Hz, and $N$ the number of channels. If $x_i$ is low-pass with one-sided bandwidth $W_i$, its positive-carrier DSB allocation is approximately $B_i=2W_i$ Hz before any additional mask/transition allowance. SSB can use about $W_i$ instead; shaped digital channels have their own occupied-bandwidth definitions. Use the actual modulated allocation $B_i$, not automatically the unmodulated audio bandwidth.

Guard bands allow practical filters and oscillator errors to fit between channels. Order allocated bands on a positive-frequency axis. Let channel $i$ occupy $[l_i,u_i]$, width $B_i=u_i-l_i$, and let internal gap $g_i=l_{i+1}-u_i\ge0$. Optional lower/upper edge guards are $g_L,g_R$. Telescoping the intervals gives

$$u_N-l_1=\sum_{i=1}^{N}(u_i-l_i)+\sum_{i=1}^{N-1}(l_{i+1}-u_i),$$

$$\boxed{B_{total}=\sum_{i=1}^{N}B_i+\sum_{i=1}^{N-1}g_i+g_L+g_R.}$$

Thus total guard allocation is $G_{total}=\sum_i g_i+g_L+g_R$. For equal channel width $B$ and equal internal guard $g$,

$$B_{total}=NB+(N-1)g+g_L+g_R.$$

There are $N-1$ **internal** gaps, not $N$, unless a separately stated edge/periodic allocation justifies another. If the stated channel spacing already includes its transition/guard allowance, do not add the same guard again. For band centers $f_{c,i}$, adjacent separation must be at least $(B_i+B_{i+1})/2+g_i$ under this nonoverlapping allocation model.

**Numerical frequency plan:** three baseband channels each have $W_i=3$ kHz and use DSB, so $B_i=6$ kHz. Allocate the bands below, with 1 kHz internal gaps and 0.5 kHz at each outer edge:

| Resource | Frequency interval (kHz) | Width (kHz) |
|---|---|---|
| Lower edge guard | 9.5–10 | 0.5 |
| Channel 1, carrier 13 kHz | 10–16 | 6 |
| Internal guard 1 | 16–17 | 1 |
| Channel 2, carrier 20 kHz | 17–23 | 6 |
| Internal guard 2 | 23–24 | 1 |
| Channel 3, carrier 27 kHz | 24–30 | 6 |
| Upper edge guard | 30–30.5 | 0.5 |

```text
Frequency increases to the right (kHz; schematic spacing):
9.5  10          16  17          23  24          30  30.5
 |edge| channel 1 |gap| channel 2 |gap| channel 3 |edge|
```

Payload allocations total $3\times6=18$ kHz, guards total $2\times1+0.5+0.5=3$ kHz, and the full span is **21 kHz**. This 21 kHz is the width of the bandpass allocation from 9.5 to 30.5 kHz, not a 21 kHz upper cutoff measured from DC. Ordinary low-pass sampling must account for the highest passed frequency; intentional bandpass sampling needs the additional conditions in Section 3.9. The negative-frequency image exists for a real waveform; it is not a second independently allocated positive-frequency band. Ideal rectangular pulses have infinite spectral tails, so an actual allocation needs a spectral mask/occupied-bandwidth and filtering convention, as explained in [Lesson 1.11](#111-physical-pulses-bandwidth-and-symbol-rate).

### 14.3 FDM Hardware, Filtering, and Historical Connections

A channel bank bandlimits each source, modulates it onto its assigned carrier, filters unwanted images/sidebands, then sums the channels. The aggregate driver and channel must remain sufficiently linear: clipping or intermodulation can place distortion products into other users' bands. Guard bands alone do not remove such in-band distortion.

```mermaid
flowchart LR
    X1[Baseband source 1] --> LP1[Input low-pass filter]
    LP1 --> M1[Carrier modulator at fc1]
    M1 --> BP1[Transmit bandpass filter 1]
    X2[Baseband source 2] --> LP2[Input low-pass filter]
    LP2 --> M2[Carrier modulator at fc2]
    M2 --> BP2[Transmit bandpass filter 2]
    BP1 --> SUM[Sum and aggregate line driver]
    BP2 --> SUM
    SUM --> CH[Shared channel]
    CH --> RB1[Receive bandpass filter 1]
    CH --> RB2[Receive bandpass filter 2]
    RB1 --> D1[Demodulate with matching carrier]
    RB2 --> D2[Demodulate with matching carrier]
    D1 --> O1[Low-pass and recovered source 1]
    D2 --> O2[Low-pass and recovered source 2]
```

Receive bandpass filters suppress other allocations before detection. Carrier recovery or a coherent reference may be needed; gain, phase and frequency mismatch affect recovery. An analog or digital implementation can perform the same frequency-selection logic. Adjacent-channel selectivity and image rejection must be designed for the worst-case neighboring signal, not merely for equal-amplitude examples.

Historical analog telephone carrier systems used SSB translation, channel banks and hierarchies of frequency groups to share wire/coaxial/microwave trunks. A familiar basic group comprises twelve voice channels on 4 kHz channel spacing, nominally 48 kHz as a group; that spacing already includes filtering/allocation allowance rather than implying 4 kHz of full-quality voice plus another identical guard. [Bell Telephone Laboratories' 1959 transmission text](https://www.bitsavers.org/communications/westernElectric/books/BTL_Transmission_Systems_for_Communications_Vol_1_1959.pdf) provides primary historical channel-bank context. Modern examples include cable/radio channelization and frequency-separated subbands. Orthogonal OFDM subcarriers can overlap spectrally under their orthogonality conditions, so they should not be analyzed by assuming every conventional nonoverlapping-FDM guard rule applies unchanged.

### 14.4 Synchronous TDM: Slots, Frames, and Alignment

Time division multiplexing (TDM) gives streams different intervals on one shared link. In **synchronous TDM**, a repeating frame has a fixed allocation even when a source has nothing useful to send; an idle/filler value may occupy that source's slot. Slot position identifies the stream once the receiver knows the frame boundary and allocation map.

A two-source conceptual schedule is:

| Frame number | Frame start | Slot A | Slot B | Next frame |
|---|---|---|---|---|
| 0 | $0$ | $A[0]$ | $B[0]$ | $T_f$ |
| 1 | $T_f$ | $A[1]$ | $B[1]$ | $2T_f$ |
| 2 | $2T_f$ | $A[2]$ | $B[2]$ | $3T_f$ |

```text
Frame 0: [sync][A0][B0][C0][D0]
Frame 1: [sync][A1][B1][C1][D1]
Frame 2: [sync][A2][B2][C2][D2]
                 time proceeds ->
Fixed user slots recur once in each frame; an idle C still owns its C slot.
```

This diagram declares a conceptual sync field; actual protocols can distribute framing information over many frames instead. For equal slots, frame duration is $T_f=N_sT_{slot}$ if all synchronization overhead is included among those $N_s$ slots. More generally,

$$T_f=\sum_iT_{slot,i}+T_{sync}+T_{guard},\qquad F_f=1/T_f,$$

where each duration is in seconds and $F_f$ is frames/s. Do not count a sync field twice as both a slot and a separate duration. Time guards and framing bits are different resources; either must be included explicitly if used.

```mermaid
flowchart LR
    A[Input A buffer] --> SW[Slot-controlled multiplexer]
    B[Input B buffer] --> SW
    CLOCK[Frame clock and slot counter] --> SW
    SW --> SERIAL[Shared serial or sampled stream]
    SERIAL --> ALIGN[Recover timing and frame phase]
    ALIGN --> SEL[Slot-controlled demultiplexer]
    SEL --> OA[Output A buffer]
    SEL --> OB[Output B buffer]
    CLOCK --> MAP[Known slot allocation]
    MAP --> SEL
```

Clock recovery locates bit/sample timing; frame synchronization locates which bit or slot begins a frame. Correct clock frequency alone does not prevent a one-slot error from exchanging channels. Receivers search for framing patterns and validate their recurrence across frames to avoid mistaking payload for alignment. Independently clocked inputs may require buffering, clock adaptation or justification/stuffing; the simple model below assumes common rate and one sample from each source per frame.

### 14.5 PCM-TDM Rate, Frame Duration, and Overhead

Let $N$ equally sampled channels each generate $q$ coded PCM bits/sample at $F_s$ samples/s. If a frame carries one sample from each source, its frame rate is $F_f=F_s$, hence

$$\boxed{T_f=1/F_s.}$$

There are $L_p=Nq$ source bits/frame. Add $H$ framing/signaling bits/frame that have not already been counted among those source bits:

$$L_f=Nq+H,\qquad R_{payload}=NqF_s,$$

$$\boxed{R_{serial}=L_fF_s=(Nq+H)F_s,\qquad R_{overhead}=HF_s.}$$

Each rate is bit/s. Equivalently, $T_f=L_f/R_{serial}$ for a contiguous serialized frame. The payload fraction and line-overhead fraction are

$$\eta_p=\frac{Nq}{Nq+H},\qquad \eta_{oh}=\frac H{Nq+H}.$$

The increase relative to payload is instead $H/(Nq)$; it has a different denominator. These equations assume no further uncounted FEC, block-line-code expansion, packet headers or time gaps. A wire line rate equals $R_{serial}$ only when all relevant physical coding/framing overhead is already included. [Line coding](#101-from-binary-information-to-a-physical-link), [digital modulation](#122-alphabet-size-raw-rate-and-payload-throughput) and [channel coding](#132-code-rate-block-codes-and-information-throughput) explain those additional layers.

**Complete numerical example:** four channels, 8 bits/sample, 8 ksample/s, and 8 overhead bits/frame:

$$T_f=1/8000=125\,\mu\mathrm{s},\quad L_p=4\times8=32\ \mathrm{bits},\quad L_f=32+8=40\ \mathrm{bits},$$

$$R_{payload}=32\times8000=256000\ \mathrm{bit/s},$$

$$R_{serial}=40\times8000=320000\ \mathrm{bit/s},\quad R_{overhead}=64000\ \mathrm{bit/s}.$$

Line overhead is $8/40=20\%$, whereas increase over payload is $8/32=25\%$. With one 8-bit header slot plus four 8-bit user slots, each slot lasts $8/320000=25$ μs and five slots fill 125 μs. Bit duration is $1/320000=3.125$ μs. Each source still delivers one sample every 125 μs, not every 25 μs.

For two floating-point sample sequences at 8 ksample/s with no sync field, conceptual interleaving sends 16000 **values/s** in two 62.5 μs slots per 125 μs frame. It is not 16 kbit/s. If an independently specified encoder produced 8 bits per value, binary PCM-TDM would need $2\times8\times8000=128$ kbit/s before overhead. MATLAB `double` storage and transmitted PCM resolution are separate choices.

### 14.6 Statistical Multiplexing: Traffic, Buffers, and Congestion

Statistical multiplexing assigns transmission opportunities to streams that currently have data rather than preserving every source's fixed slot. Packet headers, labels, virtual-channel identifiers or an agreed schedule let the receiver distinguish users when position alone no longer does. Four possible source identities need at least $\lceil\log_2 4\rceil=2$ identifier bits in an ideal fixed-label abstraction; real packet formats also need lengths, addressing, integrity and other fields.

```mermaid
flowchart LR
    A[Bursty user A] --> QA[Queue A]
    B[Bursty user B] --> QB[Queue B]
    C[Bursty user C] --> QC[Queue C]
    D[Bursty user D] --> QD[Queue D]
    QA --> S[Scheduler and packet identifiers]
    QB --> S
    QC --> S
    QD --> S
    S --> L[Shared capacity-limited link]
    L --> P[Parse identifiers and packet boundaries]
    P --> O[Deliver to matching destinations]
```

**Four-user example:** each user offers 1 Mbit/s while active, independently active with probability $p=0.2$ in each 1 ms interval. Assume independent activity across users/intervals and an ideal 2 Mbit/s shared service link; ignore headers and other overhead in these initial calculations. Total peak demand is 4 Mbit/s, but mean demand is

$$E[R_{offered}]=4p(1\ \mathrm{Mbit/s})=0.8\ \mathrm{Mbit/s},\quad \rho=0.8/2=0.4.$$

The link is lower capacity than the sum of peaks yet exceeds the mean. The active-user count $K$ is binomial, so instantaneous demand exceeds 2 Mbit/s if $K\ge3$:

$$P(K\ge3)=\binom43(0.2)^3(0.8)+(0.2)^4=0.0256+0.0016=0.0272.$$

This **2.72% overload-event probability is not a packet-loss probability**. A buffer can absorb a short excess and drain later; correlated/long bursts change the model. At exactly two active users the link is fully occupied, leaving no spare service to drain an existing backlog.

For a simple fluid/net-load interval model, let $Q_j$ be queued bits at an interval start, $A_j$ incoming bits during interval duration $\Delta$, and $C\Delta$ service bits. With an infinite buffer,

$$Q_{j+1}=\max(0,Q_j+A_j-C\Delta).$$

Here arrival rate is constant inside each interval and simultaneous service is allowed; packet arrival order/serialization can require a finer model. With finite buffer size $B_q$ bits, cap this net backlog at $B_q$ and count excess as discarded bits under that same fluid convention. A four-interval trace starts at zero with active counts 4,3,0,0 and service 2000 bits/interval:

| Interval | Active users | Arrivals (bits) | Infinite-buffer end backlog (bits) | End backlog with $B_q=2000$ (bits) | Discarded bits in finite-buffer model |
|---|---|---|---|---|---|
| 1 | 4 | 4000 | 2000 | 2000 | 0 |
| 2 | 3 | 3000 | 3000 | 2000 | 1000 |
| 3 | 0 | 0 | 1000 | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |

An infinite-buffer 3000-bit backlog takes $3000/(2\times10^6)=1.5$ ms of service to drain if no new traffic arrives. It is a backlog drain time, not an unconditional latency guarantee for every packet. Real schedulers introduce per-user fairness, priority and packetization effects. Headers reduce payload service capacity, and sustained congestion produces queue growth, delay, packet drops or source backpressure. Mean offered load below service is a basic stability condition under appropriate stationary traffic assumptions, not a guarantee of zero loss or bounded instantaneous delay.

Synchronous TDM spends fixed resources on idle sources but offers predictable periodic service. Statistical multiplexing can use idle capacity efficiently for bursty sources, at the cost of identifiers, variable delay, buffers and congestion management. Neither is universally superior for every traffic/reliability requirement.

### 14.7 WDM: Optical Wavelengths, Frequency Grids, and Capacity

Wavelength division multiplexing sends independent optical carrier channels through one fiber. Separate lasers/transponders modulate different wavelengths; an optical MUX combines them, and wavelength-selective filters/DEMUX devices separate them. Each wavelength may itself carry a digital modulation format, TDM aggregate or packet stream. WDM is frequency sharing in an optical setting; naming channels by wavelength does not make time or electrical bit rate into optical frequency.

For optical **vacuum wavelength** $\lambda$ meters and frequency $f$ Hz,

$$\boxed{f=\frac{c_0}{\lambda},\qquad \lambda=\frac{c_0}{f},\qquad c_0=299792458\ \mathrm{m/s}.}$$

Frequency is unchanged on entering the fiber; the wavelength inside the medium differs because phase velocity differs. Optical-grid wavelengths normally refer to vacuum, so do not insert a fiber refractive index into that grid conversion. For $\lambda=1550$ nm $=1.55\times10^{-6}$ m,

$$f=\frac{299792458}{1.55\times10^{-6}}\approx1.93414489\times10^{14}\ \mathrm{Hz}=193.414489\ \mathrm{THz}.$$

Differentiating gives $df/d\lambda=-c_0/\lambda^2$. Thus for a small separation,

$$|\Delta f|\approx\frac{c_0}{\lambda^2}|\Delta\lambda|,\qquad
|\Delta\lambda|\approx\frac{\lambda^2}{c_0}|\Delta f|.$$

At 1550 nm, 100 GHz corresponds locally to about 0.8014 nm. The exact finite-separation expression is $|f_2-f_1|=c_0|\lambda_2-\lambda_1|/(\lambda_1\lambda_2)$. Equal wavelength intervals therefore are not exactly equal frequency intervals, especially over a wide range.

```mermaid
flowchart LR
    D1[Electrical data stream 1] --> T1[Optical transmitter at lambda1]
    D2[Electrical data stream 2] --> T2[Optical transmitter at lambda2]
    T1 --> M[Optical wavelength MUX]
    T2 --> M
    M --> F[Fiber span and optional optical amplifiers]
    F --> D[Optical wavelength DEMUX]
    D --> R1[Receiver selected for lambda1]
    D --> R2[Receiver selected for lambda2]
    R1 --> O1[Recovered data 1]
    R2 --> O2[Recovered data 2]
```

**CWDM** uses comparatively coarse wavelength allocations; [ITU-T G.694.2](https://www.itu.int/rec/T-REC-G.694.2/en) defines a 20 nm wavelength grid. Coarser spacing can permit looser wavelength-control/filter requirements, but does not remove temperature drift or filtering constraints. **DWDM** uses denser frequency-grid allocations, including familiar fixed 100 GHz or 50 GHz examples and flexible-grid arrangements. [ITU-T G.694.1](https://www.itu.int/rec/T-REC-G.694.1/en) defines its frequency-grid framework anchored at 193.1 THz; a 100 GHz illustration is $f_n=193.1+n(0.1)$ THz for integer $n$ within the supported system band. These are grid examples, not a promise that every fiber/equipment combination supports every channel or rate.

Optical filters have finite passbands, insertion loss and adjacent-channel leakage. Dense grids require control of center frequency, linewidth and drift relative to signal width and filter shape. Cascaded filters, chromatic dispersion, polarization effects, attenuation, amplifier noise/gain bandwidth and fiber nonlinearities limit reach, power and channel count. Optical signal-to-noise ratio (OSNR) describes signal relative to optical noise under a stated measurement bandwidth. Raising launch power or adding wavelengths cannot increase usable throughput without bound. Channel spacing is not itself per-wavelength bit rate.

For $N_\lambda$ independent wavelength channels in one direction with nominal line rates $R_i$, aggregate nominal line capacity is

$$\boxed{R_{WDM,line}=\sum_{i=1}^{N_\lambda}R_i,\qquad
R_{WDM,payload}=\sum_{i=1}^{N_\lambda}\eta_iR_i.}$$

$\eta_i$ includes whichever FEC/framing/protocol overhead has not already been removed from $R_i$. For 80 wavelengths each at a stated gross 100 Gbit/s, the sum is $80\times100=8000$ Gbit/s = **8 Tbit/s per direction**. If each has useful fraction 0.9, payload sum is **7.2 Tbit/s** under that assumption. Do not count 100 Gbit/s as both already-net service and gross rate, or double the result for two directions without declaring the fiber/directional arrangement.

### 14.8 PCM-TDM Telephony: DS0, T1/DS1, and E1

The [existing Chapter 6](#chapter-6--pcm-and-digital-telephony) remains the shared telephony foundation. The following calculations show how its rates arise specifically from synchronous multiplexing. For ordinary narrowband voice, [8 kHz sampling](#35-worked-aliasing-and-telephone-examples) provides an interval

$$T_s=\frac1{8000}=0.000125\ \mathrm{s}=125\ \mu\mathrm{s}.$$

Eight-bit PCM words at that rate give

$$R_{DS0}=8\ \mathrm{bits/sample}\times8000\ \mathrm{samples/s}=64000\ \mathrm{bit/s}=64\ \mathrm{kbit/s}.$$

G.711 uses specified companded eight-bit mappings; 8-bit uniform quantization at the same rate is not automatically G.711. A DS0 is a digital channel-rate unit, not inherently restricted to voice or proof of any particular line code.

**T1/DS1:** one frame carries 24 eight-bit slots plus one framing bit:

$$L_{DS1}=24(8)+1=193\ \mathrm{bits/frame},\quad F_f=8000\ \mathrm{frames/s},$$

$$\boxed{R_{DS1}=193(8000)=1544000\ \mathrm{bit/s}=1.544\ \mathrm{Mbit/s}.}$$

Nominal slot aggregate is $24(64)=1536$ kbit/s; framing-bit positions account for $1(8000)=8$ kbit/s. The sum is 1544 kbit/s. Framing overhead as a fraction of line bits is $1/193\approx0.5181\%$. Robbed-bit signaling in applicable formats reuses some slot bits, so 1.536 Mbit/s of nominal slots is not universally unrestricted user data. T1 names a carrier system; DS1 names the signal hierarchy, although everyday usage often conflates them.

**E1:** one frame carries 32 eight-bit slots:

$$L_{E1}=32(8)=256\ \mathrm{bits/frame},\qquad
\boxed{R_{E1}=256(8000)=2048000\ \mathrm{bit/s}=2.048\ \mathrm{Mbit/s}.}$$

Each slot lasts $125/32=3.90625$ μs, and one line bit lasts $1/(2.048\times10^6)=0.48828125$ μs. In a common 30-voice-channel arrangement, TS0 is reserved for framing/management functions and TS16 for signaling, leaving TS1–15 and TS17–31 as 30 bearer slots:

$$R_{voice}=30(8)(8000)=1920000\ \mathrm{bit/s}=1.920\ \mathrm{Mbit/s},$$

$$R_{reserved}=2(8)(8000)=128000\ \mathrm{bit/s},\qquad
1.920+0.128=2.048\ \mathrm{Mbit/s}.$$

Those two reserved slots represent $2/32=6.25\%$ of line bits in this configuration. Not every E1 time slot is user voice payload, and E1 does **not always mean exactly 30 voice channels**. Slot use can differ in other framed/data/signaling configurations; an unframed service also requires different accounting. [ITU-T G.704](https://www.itu.int/rec/T-REC-G.704/en) defines relevant frame structures and alignment details.

```text
DS1/T1 basic frame, repeating every 125 us:
[F:1 bit][CH1:8][CH2:8] ... [CH24:8]  = 193 bits

E1 frame, common 30-voice-slot configuration, every 125 us:
[TS0:8][TS1:8] ... [TS15:8][TS16:8][TS17:8] ... [TS31:8]
 framing        voice       signaling          voice       = 256 bits
```

These field diagrams show allocation, not the full multiframe framing/signaling pattern or exact electrical pulse waveform. Clock recovery and [AMI/HDB3/B8ZS line coding](#106-bipolar-ami-and-deliberate-violations) operate beneath the word/slot allocation; they do not replace frame alignment.

| Quantity | DS0 | T1/DS1 basic frame | E1 common 30-voice configuration |
|---|---|---|---|
| Frame/sample interval | 125 μs/sample | 125 μs/frame | 125 μs/frame |
| Bits per sample/frame | 8 | $24\times8+1=193$ | $32\times8=256$ |
| Nominal physical/hierarchy rate | 64 kbit/s channel | 1.544 Mbit/s | 2.048 Mbit/s |
| Nominal voice-slot sum | 64 kbit/s if used for voice | 1.536 Mbit/s | 1.920 Mbit/s |
| Qualification | Source mapping and framing elsewhere | Robbed bits may reduce transparent data | TS0/TS16 reserved in this stated mode |

### 14.9 Multiplexing Versus Multiple Access in Modern Networks

| Shared resource | Multiplexing view | Multiple-access view |
|---|---|---|
| Frequency bands | FDM combines streams into different bands | FDMA allocates different bands to users/stations |
| Time intervals | TDM combines streams into slots/frames | TDMA gives different users transmission slots with timing coordination |
| Optical wavelength | WDM combines optical carrier streams | Network access can additionally schedule users on those wavelengths |
| Time/frequency subcarriers | OFDM forms an orthogonal multi-subcarrier waveform | OFDMA allocates subcarriers/resource blocks across users |
| Codes | Code-domain separation can combine spread streams | CDMA uses distinguishable spreading codes for users sharing time/frequency |
| Space | Spatial multiplexing carries separable spatial streams | SDMA separates users with beams/antenna-channel structure |

FDMA/TDMA emphasize who is allowed to transmit and how allocation is coordinated. Separate uplink transmitters need frequency/time control and possibly guards to avoid interfering at the receiver. A downlink can also serve multiple users from one base station, so counting physical transmitters alone does not define multiple access.

CDMA recovery correlates/despreads against a user's code; cross-correlation, multipath, synchronization and near–far power differences limit separation. OFDMA assigns orthogonal subcarrier groups and time resources, but orthogonality depends on synchronization and channel treatment. SDMA relies on sufficiently distinguishable spatial channels, antenna arrays and beamforming, with residual multiuser interference. NOMA is tracked for a later detailed lesson; it permits specified nonorthogonal sharing and typically needs additional multiuser detection/cancellation rather than assuming perfect isolation.

```mermaid
flowchart LR
    U[Wireless users] --> RAN[Radio scheduling: frequency time and spatial access]
    RAN --> P[Packet aggregation and routing]
    P --> T[Optical transponders carrying packet or TDM aggregates]
    T --> W[WDM optical MUX]
    W --> F[Shared fiber network]
    F --> D[Optical DEMUX and receivers]
    D --> CORE[Packet core and destination networks]
```

For example, user packets can be statistically multiplexed into a backhaul stream, transported on a wavelength within a WDM fiber, then scheduled onto OFDMA/time/spatial radio resources. These techniques operate at different layers and can coexist. OFDM subcarriers may carry QPSK/QAM symbols as discussed in [Lesson 1.12](#1214-wi-fi-cellular-ofdm-sdr-and-fpga-implementation); QAM is not itself a user-allocation policy. Header/framing, FEC, modulation, line coding and multiplexing overhead must each be accounted for at the correct layer, as emphasized in [Lesson 1.13](#132-code-rate-block-codes-and-information-throughput).

### 14.10 MATLAB Demonstration: What Is Actually Modeled

Run [communication_examples/multiplexing_demo.m](communication_examples/multiplexing_demo.m) from the project root:

```matlab
run('communication_examples/multiplexing_demo.m')
```

The base-MATLAB script has two separate educational models:

1. **FDM:** two analytic baseband tones at 1 kHz and 2 kHz, amplitudes 0.8 and 0.6, sampled at 256 ksample/s for 50 ms. DSB-SC carriers are 20 kHz and 60 kHz. Positive sidebands lie at 19/21 kHz and 58/62 kHz. Receiver bandpass allocations are $f_c\pm3$ kHz; coherent mixing by twice the matching cosine and a 3 kHz low-pass recover the original tones. FFT bin spacing is $1/0.05=20$ Hz, and all tones fit the record exactly. The sample rate also keeps the relevant doubled-carrier mixing products below its 128 kHz Nyquist boundary.
2. **Conceptual TDM:** two floating-point source sequences at 8 ksample/s are interleaved `[A0,B0,A1,B1,...]`. Frame interval is 125 μs, aggregate value interval is 62.5 μs, and a known frame start lets odd/even array positions recover the sources exactly. B's value is buffered into the second slot; both sources' original indices refer to their common source/frame grid, not a single uniformly sampled physical voltage waveform at the slot rate.

The FDM receiver uses **ideal frequency masks applied to an entire periodic finite record**. This is zero-phase circular/block filtering, not a causal real-time bandpass/FIR implementation. Exact coherent-tone recovery in this special model does not verify practical filter delay, edge transients, leakage with arbitrary records, synchronization, noise rejection or a hardware channel. [FFT leakage and frequency-grid conventions](#mf4-dtft-dft-fft-bins-and-leakage) explain why a different record/window can change a plotted spectrum.

The TDM part includes no quantizer, bit serializer, framing code, noisy clock or channel. It interleaves MATLAB numbers and verifies their demultiplexing; it does not transmit binary G.711/PCM words. The optional rate calculation of 128 kbit/s assumes a separately defined eight-bit representation, not MATLAB `double` storage. Actual MATLAB execution/rendering status is reported in the update log rather than presumed from assertions in the source.

### 14.11 Comprehensive Comparison and Important Formulas

| Technique | Shared coordinate | Separation and identity | Main overhead / cost | Timing and traffic characteristics |
|---|---|---|---|---|
| FDM | Frequency bands used simultaneously | Bandpass selection and matching demodulation | Guard/transition bands, filters, oscillators, linearity | Continuous allocations; frequency stability and selectivity matter |
| Synchronous TDM | Repeated fixed time slots | Known slot position after frame alignment | Frame fields, idle reserved slots, timing/buffering | Predictable periodic service, even for inactive sources |
| Statistical multiplexing | Dynamically scheduled packets/resources | Packet/flow identifier and boundaries | Headers, queues, scheduler and congestion control | Efficient for burstiness; variable delay and possible loss |
| WDM | Optical carrier wavelength/frequency | Optical wavelength-selective MUX/DEMUX and receiver | Optical grid/filter allowance, lasers, power/OSNR/dispersion budget | Simultaneous wavelength channels; each may carry TDM/packets |

| Quantity | Formula | Essential convention |
|---|---|---|
| Offered aggregate payload | $R_{offered}=\sum_iR_i$ | Same units and layer for every input |
| Payload service budget | $C_{payload}=\eta C_{line}$ | Count overhead once |
| FDM channel widths | $B_i\approx2W_i$ for DSB, about $W_i$ for SSB | $W_i$ is one-sided source bandwidth; actual masks/roll-off apply |
| Total FDM guards | $G_{total}=\sum_{i=1}^{N-1}g_i+g_L+g_R$ | $N-1$ internal gaps |
| Total FDM span | $\sum_iB_i+G_{total}$ | Allocated positive-frequency span |
| General frame duration | $T_f=\sum_iT_{slot,i}+T_{sync}+T_{guard}$ | Do not count included fields twice |
| Frame rate | $F_f=1/T_f$ | frames/s |
| One sample per source/frame | $F_f=F_s$, $T_f=1/F_s$ | Common source sample rate |
| TDM source bits/frame | $L_p=Nq$ | $q$ bits/sample, $N$ source channels |
| Serialized frame rate | $R_{serial}=(Nq+H)F_s$ | $H$ additional bits/frame; no other expansion |
| Aggregate TDM payload | $R_{payload}=NqF_s$ | Source-word payload before other deductions |
| TDM overhead | $HF_s$ bit/s; fraction $H/(Nq+H)$ | Fraction of line bits, not excess relative to payload |
| DS0 | $8(8000)=64000$ bit/s | Eight-bit words at 8 ksample/s |
| T1/DS1 | $(24\times8+1)8000=1544000$ bit/s | Basic 193-bit framing |
| E1 | $(32\times8)8000=2048000$ bit/s | Basic 256-bit framing |
| Common E1 voice-slot payload | $30(8)(8000)=1920000$ bit/s | TS0 and TS16 reserved in this arrangement |
| Optical conversion | $f=c_0/\lambda$ | Vacuum wavelength in meters and frequency in Hz |
| Small optical spacing conversion | $\lvert \Delta\lambda\rvert \approx(\lambda^2/c_0)\lvert \Delta f\rvert $ | Local approximation |
| WDM gross/payload sums | $\sum_iR_i$; $\sum_i\eta_iR_i$ | Explicit per-channel rate layer and direction |
| Fluid queue update | $Q_{j+1}=\max(0,Q_j+A_j-C\Delta)$ | Stated within-interval arrival/service convention |

### 14.12 End-Semester Questions with Worked Answers

1. **Why use multiplexing instead of one link per source?** Shared infrastructure can carry several lower-rate streams, reducing separate-link cost and using idle resources more efficiently. A MUX needs a separation/allocation rule and a DEMUX needs its counterpart; link capacity and overhead still limit the aggregate.

2. **Derive FDM bandwidth with guards.** Add each occupied allocation $B_i$ and every intervening gap. There are $N-1$ internal gaps for $N$ ordered bands. Including outer guards gives $B_{total}=\sum_i B_i+\sum_i g_i+g_L+g_R$, or $NB+(N-1)g+g_L+g_R$ for equal widths/gaps.

3. **Calculate the three-channel FDM plan.** Three 3 kHz one-sided baseband signals use DSB, requiring $3(2\times3)=18$ kHz of channel allocations. Add two 1 kHz gaps and two 0.5 kHz edge guards: $18+2+1=21$ kHz total. Treating 3 kHz as each DSB width would undercount by a factor of two.

4. **Predict demo FDM sidebands.** A 1 kHz cosine multiplied by a 20 kHz cosine gives tones at 19 and 21 kHz. The 0.8 source amplitude splits into 0.4 peak at each positive-frequency tone. A 0.6 cosine at 2 kHz on a 60 kHz carrier gives 0.3 peak tones at 58 and 62 kHz. The negative-frequency partners exist in the real waveform's two-sided FFT.

5. **Calculate synchronous TDM rate and overhead.** Four eight-bit sources at 8 ksample/s plus eight overhead bits/frame give 40-bit frames every 125 μs. Serial rate is 320 kbit/s, source payload 256 kbit/s, overhead 64 kbit/s. Overhead is 20% of line bits but 25% relative to payload.

6. **Find slot timing in that frame.** One overhead octet and four source octets create five equal slots. Each lasts $8/320000=25$ μs; five fill 125 μs. A source receives one slot/frame, so its sampling interval remains 125 μs rather than 25 μs.

7. **Derive DS0 and T1.** A voice word of eight bits every 125 μs gives $8\ \mathrm{bits}/(125\ \mu\mathrm{s})=64$ kbit/s. T1/DS1 packs 24 such words plus one bit: $193\ \mathrm{bits}/(125\ \mu\mathrm{s})=1.544$ Mbit/s. Its nominal slot sum is 1.536 Mbit/s; applicable robbed-bit signaling prevents assuming all of it is transparent user data.

8. **Derive E1 and common voice payload.** Thirty-two octets/frame give $256\times8000=2.048$ Mbit/s. Reserving TS0 and TS16 in a common voice arrangement leaves $30\times64000=1.920$ Mbit/s of voice words. The remaining 128 kbit/s is reserved slot capacity, not automatically user voice. Other slot configurations require their own accounting.

9. **Analyze four bursty users.** With four independent users each active at 1 Mbit/s with probability 0.2, mean offered rate is 0.8 Mbit/s. An ideal 2 Mbit/s link has mean utilization 0.4 and instantaneous overload probability $4(0.2)^3(0.8)+(0.2)^4=0.0272$. This does not equal a packet-loss rate; buffering and burst duration matter.

10. **Calculate fluid backlog.** Starting empty, 4000 arriving bits in a 1 ms interval with 2000 service bits leave 2000 queued. A following 3000-bit interval leaves $2000+3000-2000=3000$ queued in an infinite buffer. A 2000-bit net-backlog cap discards 1000 bits under this stated fluid convention. Real packet timing may change overflow details.

11. **Convert optical wavelength to frequency.** At 1550 nm in vacuum, $f=299792458/(1550\times10^{-9})=193.414489$ THz approximately. The wavelength in glass is shorter, but the grid uses vacuum wavelength and the carrier frequency is unchanged on entering the fiber.

12. **Convert a local DWDM spacing.** At 1550 nm, a 100 GHz frequency separation corresponds to $\Delta\lambda\approx(1.55\times10^{-6})^2(10^{11})/299792458=0.8014$ nm. This is local; equal nanometer intervals over a broad range do not imply equal GHz spacing.

13. **Calculate WDM aggregate capacity.** Eighty channels each at gross 100 Gbit/s give 8 Tbit/s in one direction. If useful fraction per channel is 0.9, payload is 7.2 Tbit/s. Do not subtract the same FEC overhead twice if the stated 100 Gbit/s already represents net service.

14. **Distinguish FDM/FDMA and TDM/TDMA.** FDM/TDM describe combining streams by frequency/time; FDMA/TDMA describe allocating those resources among users. A single radio can multiplex many user streams, and an uplink can coordinate many separate transmitters. The resource division and access-control problem are related but not identical.

15. **Explain the MATLAB TDM rate.** Interleaving two 8 ksample/s numeric sequences yields 16 kvalues/s, with 62.5 μs slots and 125 μs frames. Demultiplexing known odd/even positions recovers the same values. A separately specified eight-bit PCM representation would need 128 kbit/s before overhead; a floating-point MATLAB slot is not itself one bit.

### 14.13 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| Multiplexing creates arbitrary extra channel capacity | It shares resources subject to bandwidth, SNR, rate and overhead constraints |
| Source bandwidth equals its DSB allocation | DSB translation of a one-sided $W$ generally occupies about $2W$ around a positive carrier |
| $N$ FDM bands always need $N$ internal guards | They have $N-1$ internal gaps; edge allowances are separate |
| A guard band fixes every interference mechanism | Nonlinearity and in-band interference can remain |
| Synchronous TDM only sends active sources | Fixed slots can remain reserved and carry idle/filler values |
| Recovering bit clock establishes frame boundaries | Clock phase/rate and word/slot alignment are separate |
| Every TDM slot is one bit | It can be a sample, octet, multi-bit block or protocol-defined interval |
| Mean load below service guarantees no loss | Bursts, finite buffers, correlations and scheduling can still cause delay/loss |
| The overload probability is the packet-loss probability | Buffer evolution, burst timing and packetization determine loss |
| E1 always provides 32 user voice channels | TS0 and often TS16 serve other roles; usable slots depend on configuration |
| A DS0 rate implies G.711-compatible samples | Exact source mapping and bit conventions are separately specified |
| 100 GHz optical spacing means 100 Gbit/s per channel | Grid spacing and digital modulation/coding rate are different quantities |
| The same nm spacing always means the same GHz spacing | Frequency is inversely proportional to vacuum wavelength |
| WDM and packet/TDM aggregation are alternatives | A wavelength can carry a packet or TDM aggregate |
| OFDMA is just a QAM constellation | It allocates subcarriers across users; QAM labels symbols on them |
| Exact floating-point demultiplexing proves a PCM link works | It tests indexing without quantization, bit errors, clock recovery or framing hardware |

**Revision:** a MUX combines streams using a separation rule; a DEMUX applies the matching frequency, timing, wavelength or identifier rule. FDM sums allocated bands plus internal/edge guards, and carrier modulation determines each channel's actual width. Synchronous TDM repeats fixed slots and needs both clock and frame alignment; PCM rates follow bits/frame times frames/s. At 8 kHz, frames/samples recur every 125 μs: eight-bit DS0 is 64 kbit/s, T1/DS1 is $193\times8000=1.544$ Mbit/s, and E1 is $256\times8000=2.048$ Mbit/s with configuration-dependent user payload. Statistical multiplexing exploits burstiness but needs identifiers, buffers and congestion control. WDM shares fiber among optical carriers, using $f=c_0/\lambda$ and explicitly gross/net per-direction rate sums. Modern systems combine packet aggregation, WDM and time/frequency/spatial multiple access; keep bandwidth, sample/value rate, bit rate and payload throughput distinct.

## Lesson 1.15 — Multiple Access Techniques

Multiple access answers **which users may share a link, and how the receiver separates them**. Start with [FDM](#142-fdm-separate-frequency-bands-and-guard-allocation) and [TDM](#144-synchronous-tdm-slots-frames-and-alignment), then review [complex numbers](#mf1-complex-numbers-geometry-and-eulers-formula), [Fourier/FFT analysis](#mf4-dtft-dft-fft-bins-and-leakage), [QAM](#1210-square-qam-energy-normalization-and-distance) and [pulse shaping](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams). These supply the waveform tools; access adds user allocation and coordination. Numerical models below are educational examples, not standard-compliant air interfaces or measured ISAC results.

### 15.1 Physical Resources, Orthogonality, and Scheduling

A radio receiver observes a superposition of electromagnetic fields. It cannot recover independent messages simply because the transmitters have different owners. Spectrum, permitted transmit power, time and useful spatial degrees of freedom are limited. Allocation and receiver processing must make the messages distinguishable while controlling interference.

**Multiplexing** combines streams onto a shared transport; **multiple access** coordinates users/stations sharing that transport. Both may occur in a downlink transmitted by one base station, or an uplink combining separate user transmitters. The difference concerns user access and coordination, not just the number of transmitter boxes. See [Lesson 1.14](#149-multiplexing-versus-multiple-access-in-modern-networks).

```mermaid
flowchart TD
    A[Multiple access: shared radio resources] --> F[FDMA: frequency bands]
    A --> T[TDMA: time slots]
    A --> C[CDMA: spreading codes]
    A --> O[OFDMA: orthogonal subcarrier and time allocation]
    A --> S[SDMA: spatial channels and beams]
    A --> N[NOMA: deliberately nonorthogonal streams]
    N --> P[Power-domain example: superposition and SIC]
```

Orthogonal waveforms have zero inner product over a specified interval. Orthogonality can be in time, frequency or code space; spatial precoding can suppress cross-user responses. It requires a defined observation interval and appropriate channels/synchronization. Nonorthogonal sharing permits nonzero cross responses and requires interference-aware detection, cancellation or coding. Even nominally orthogonal allocation experiences leakage with imperfect filtering, timing, frequency offsets or multipath.

A cellular scheduler uses channel estimates/reports, queued data, latency, fairness, interference and power constraints to choose users, time/frequency resources, spatial layers, modulation order and coding rate. Higher instantaneous sum rate is not the only objective: edge users and deadlines matter. Control messages must communicate assignments. Scheduling overhead, pilots, retransmissions and idle resources reduce payload throughput.

### 15.2 FDMA: Frequency Separation and Utilization

FDMA assigns separate frequency bands to users. Each user modulates its carrier; a receiver selects a band with frequency-selective filtering, translates it to baseband and demodulates it. Users can transmit simultaneously. Guard bands allow realizable filter transitions and oscillator error; adjacent-channel leakage and receiver blocking remain important.

```mermaid
flowchart LR
    A[User A bits] --> MA[Mapper and pulse shaping at carrier A]
    B[User B bits] --> MB[Mapper and pulse shaping at carrier B]
    MA --> AIR[Shared radio channel]
    MB --> AIR
    AIR --> FA[Band selection A and downconversion]
    AIR --> FB[Band selection B and downconversion]
    FA --> DA[User A demodulator]
    FB --> DB[User B demodulator]
```

For $U$ users with allocated signal widths $B_u$ Hz, internal guards $G_i$ Hz, and edge allowances $G_L,G_H$ Hz, summing disjoint frequency intervals gives

$$
B_{\mathrm{total}}=\sum_{u=1}^{U}B_u+\sum_{i=1}^{U-1}G_i+G_L+G_H.
$$

If all user widths are $B$ and all internal guards are $G$, this becomes $UB+(U-1)G+G_L+G_H$. Define the frequency-fill fraction $\eta_f=\sum B_u/B_{\mathrm{total}}$. This is an allocation fraction, whereas spectral efficiency $\sum R_{\mathrm{payload},u}/B_{\mathrm{total}}$ has units bit/s/Hz. They are different quantities.

**Example:** four 200 kHz bands, three 50 kHz internal guards and no edge allowances require $4(200)+3(50)=950$ kHz. Their bands, relative to the lower edge, are 0–200, 250–450, 500–700 and 750–950 kHz. Thus $\eta_f=800/950=0.8421$. If each carries 100 kbit/s useful data, aggregate spectral efficiency is $400/950=0.4211$ bit/s/Hz. Additional outer guards would increase the denominator.

For an isolated ideal AWGN band of width $B_u$, received signal power $S_u$ and in-band noise power $N_u$, Shannon's bound is $C_u=B_u\log_2(1+S_u/N_u)$ bit/s. It is not a guaranteed payload rate or a model for unaccounted intercell interference. FDMA divides bandwidth; it does not eliminate the need for sufficient SNR. Fixed allocations can waste capacity when users are silent, unless reassigned. Early analog cellular systems used FDMA; modern systems still partition carriers/bands while combining other access mechanisms.

### 15.3 TDMA: Slots, Guards, Duty Cycle, and Throughput

TDMA lets users share a carrier in different time intervals. A frame repeats an allocation of slots. Uplink transmitters must arrive within their slots despite different propagation delays; timing advance/alignment and guard intervals prevent overlap. Burst acquisition, training and switching also consume time. A user may receive more than one slot, and assignments may change between frames.

Let $N_s$ slots each last $T_s$ seconds, with frame-level overhead $T_h$ seconds. If user $u$ gets $q_u$ slots, each with $T_g$ seconds of guard/training time excluded from data, then

$$
T_F=N_sT_s+T_h,\qquad
D_{u,\mathrm{slot}}=\frac{q_uT_s}{T_F},\qquad
D_{u,\mathrm{data}}=\frac{q_u(T_s-T_g)}{T_F}.
$$

The nominal slot duty cycle differs from useful data duty cycle. For raw coded burst rate $R_{\mathrm{burst}}$ bit/s during data intervals, FEC rate $r_c$ information bits per coded bit and additional payload fraction $\eta_p$,

$$
\overline R_{u,\mathrm{payload}}
=D_{u,\mathrm{data}}R_{\mathrm{burst}}r_c\eta_p.
$$

This follows because one frame carries $q_u(T_s-T_g)R_{\mathrm{burst}}r_c\eta_p$ payload bits, divided by $T_F$. Do not subtract training twice if already excluded in $T_g$.

**Example:** eight 1 ms slots, no frame overhead, one slot per user, and 0.1 ms nondata per slot give $T_F=8$ ms, nominal duty $1/8=12.5\%$, data duty $0.9/8=11.25\%$. A 1 Mbit/s burst with $r_c=\eta_p=1$ carries 900 bits/user/frame, or **112.5 kbit/s per user**, and 900 kbit/s aggregate. With rate-3/4 FEC alone, information rate becomes 84.375 kbit/s/user. Idle waiting also adds latency. This example is not GSM framing.

```text
Time (ms): 0        1        2        3             7        8
Frame:     | U1 .9 G | U2 .9 G | U3 .9 G | ...       | U8 .9 G |
Next:      | U1 .9 G | ...                                      |
Each slot: 0.9 ms data + 0.1 ms nondata; G includes the assumed allowance.
```

GSM combines frequency-separated carriers and eight-slot TDMA frames. Its actual frame is approximately 4.615 ms, with slots approximately 577 μs; logical traffic/control allocation and burst fields prevent interpreting every slot as unrestricted payload. These structures and timing alignment are specified in [ETSI GSM 05.02](https://www.etsi.org/deliver/etsi_gts/05/0502/03.08.00_60/gsmts_0502sv030800p.pdf).

### 15.4 CDMA: Chips, Spreading, and Correlation

In direct-sequence CDMA, a data symbol $b_u\in\{+1,-1\}$ multiplies a faster chip sequence $c_u[\ell]\in\{+1,-1\}$. For $L$ chips per binary data symbol, chip duration is $T_c=T_b/L$ and

$$
\mathrm{SF}=L=\frac{R_{\mathrm{chip}}}{R_b},\qquad
v_u[\ell]=b_uc_u[\ell],\quad 0\leq\ell<L.
$$

Here $T_b$ is bit duration, $R_b=1/T_b$ bit/s and $R_{\mathrm{chip}}=1/T_c$ chip/s. Code rate for FEC is a different ratio. Faster chips expand occupied bandwidth for a fixed pulse family. A 100 kbit/s source with $L=4$ produces 400 kchip/s before other overhead; this does not create four information bits per chip. Nominal processing gain is often expressed as $10\log_{10}L$ dB against specified interference models; spreading alone does not improve AWGN performance at a fixed bit energy by that amount.

```mermaid
flowchart LR
    BA[Data A] --> SA[Multiply by code A]
    BB[Data B] --> SB[Multiply by code B]
    SA --> SUM[Channel adds chip waveforms]
    SB --> SUM
    SUM --> SY[Chip and symbol synchronization]
    SY --> CA[Multiply by code A and sum over L chips]
    SY --> CB[Multiply by code B and sum over L chips]
    CA --> DA[Normalize by L and decide A]
    CB --> DB[Normalize by L and decide B]
```

For aligned real chip vectors of length $L$, define normalized correlation

$$
\rho_{uv}=\frac{1}{L}\sum_{\ell=0}^{L-1}c_u[\ell]c_v[\ell].
$$

Each code has $\rho_{uu}=1$. Orthogonality means $\rho_{uv}=0$ for different users at the assumed alignment. With unit chip amplitudes and an ideal unit-gain channel, received samples are $r[\ell]=\sum_u b_uc_u[\ell]+n[\ell]$. Multiplication and summation give

$$
\widehat b_v=\frac{1}{L}\sum_\ell r[\ell]c_v[\ell]
=b_v+\sum_{u\ne v}b_u\rho_{uv}
+\frac{1}{L}\sum_\ell n[\ell]c_v[\ell].
$$

The second term is multiuser interference; the third is despread noise. With different received amplitudes $A_u$, replace $b_u$ by $A_ub_u$ and estimate the desired gain before deciding. A powerful interfering user with even small nonzero correlation can overwhelm a weak one: the **near–far problem**. Uplink power control manages received power/interference; real codes, multipath receivers and multiuser detection also matter. Equal powers are not mathematically necessary when effective codes remain perfectly orthogonal, but real uplinks rarely preserve that ideal.

### 15.5 Complete Two-User CDMA Example

Use $\mathbf c_A=[1,1,-1,-1]$, $\mathbf c_B=[1,-1,1,-1]$, $b_A=+1$, $b_B=-1$, $L=4$:

| Chip index | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| Code A | 1 | 1 | −1 | −1 |
| Code B | 1 | −1 | 1 | −1 |
| A's transmitted chips | 1 | 1 | −1 | −1 |
| B's transmitted chips | −1 | 1 | −1 | 1 |
| Received sum | **0** | **2** | **−2** | **0** |
| Received times code A | 0 | 2 | 2 | 0 |
| Received times code B | 0 | −2 | −2 | 0 |

First, $\mathbf c_A\mathbf c_B^T=1-1-1+1=0$. Then

$$
\widehat b_A=(0+2+2+0)/4=+1,\qquad
\widehat b_B=(0-2-2+0)/4=-1.
$$

Perfect recovery here assumes common chip/symbol timing, aligned integration boundaries, noiseless sampling, no frequency/phase error, known unit gains, a linear channel and no multipath or pulse distortion that changes effective correlations. Zero-lag code orthogonality does **not** imply zero correlation for every shifted waveform. In asynchronous uplinks, adjacent symbols and shifted codes enter the correlator; a simple aligned block example does not model those effects. WCDMA/cdma2000 use much more elaborate codes, synchronization, channel estimation and interference handling.

### 15.6 OFDM Orthogonality and the FFT

OFDM forms one waveform from many orthogonal subcarriers; **OFDMA allocates those subcarriers and time intervals to different users**. QPSK/QAM describes each subcarrier symbol, not the access policy. With useful symbol duration $T_u$ seconds, consider complex carriers $\phi_k(t)=e^{j2\pi k\Delta f t}$ over $0\leq t<T_u$. Their normalized inner product is

$$
\begin{aligned}
\langle\phi_k,\phi_\ell\rangle
&=\frac{1}{T_u}\int_0^{T_u}e^{j2\pi(k-\ell)\Delta f t}\,dt\\
&=\frac{e^{j2\pi(k-\ell)\Delta f T_u}-1}
{j2\pi(k-\ell)\Delta f T_u},\quad k\ne\ell.
\end{aligned}
$$

It is zero when $\Delta f T_u=1$ (also for larger positive integer spacings). The smallest uniform spacing is therefore

$$
\boxed{\Delta f=1/T_u}.
$$

For $k=\ell$ the integral equals one. Individual finite-duration subcarrier spectra are sinc-shaped and overlap, but other subcarrier centers lie at their zeros. This is orthogonality over the useful interval, not nonoverlapping rectangular frequency bands. Review [Fourier analysis](#mf3-fourier-series-and-the-continuous-time-fourier-transform) and [rectangular-pulse spectra](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams).

For FFT length $N$ and sample rate $F_s$ sample/s, $T_u=N/F_s$ and $\Delta f=F_s/N$. One convenient unitary convention is

$$
x[n]=\frac{1}{\sqrt N}\sum_{k=0}^{N-1}X[k]e^{j2\pi kn/N},\qquad
X[k]=\frac{1}{\sqrt N}\sum_{n=0}^{N-1}x[n]e^{-j2\pi kn/N}.
$$

Here $X[k]$ is the complex symbol assigned to bin $k$, and $x[n]$ is the complex baseband sample. MATLAB's convention requires `sqrt(N)*ifft(X)` and `fft(x)/sqrt(N)`. Centered frequency plots use `fftshift`; DC and guard bins are often unused. The FFT is the efficient DFT algorithm, not a different transform.

### 15.7 Cyclic Prefix, Equalization, and OFDMA Rate

A cyclic prefix copies the last $N_g$ useful samples to the front. Let $T_{\mathrm{CP}}=N_g/F_s$ and $T_{\mathrm{sym}}=T_u+T_{\mathrm{CP}}$. The prefix carries no new independent QAM symbols, so

$$
\eta_{\mathrm{CP}}=\frac{T_u}{T_u+T_{\mathrm{CP}}}
=\frac{N}{N+N_g}.
$$

For a time-invariant discrete channel with $L_h$ taps, $N_g\geq L_h-1$, correctly placed FFT windows and negligible frequency offset, discarding the CP leaves circular convolution. The DFT diagonalizes it:

$$
Y[k]=H[k]X[k]+W[k],\qquad
\widehat X[k]=Y[k]/\widehat H[k].
$$

$H[k]$ is the channel frequency response, $W[k]$ is transformed noise and $\widehat H[k]$ is its estimate from known pilots/training and interpolation. Zero-forcing division enhances noise near channel nulls; MMSE equalization accounts for signal/noise power. A CP does not fix a channel longer than its guard, strong time variation, carrier-frequency offset or synchronization failure. Separate uplink users need alignment to preserve orthogonality at the receiver.

```mermaid
flowchart LR
    U[Scheduled user bits and FEC] --> Q[QPSK or QAM mapping]
    Q --> G[Allocate user bins with pilots and nulls]
    G --> I[IFFT]
    I --> CP[Copy cyclic prefix]
    CP --> RF[DAC and RF transmission]
    RF --> C[Multipath radio channel]
    C --> R[RF receiver and ADC]
    R --> SY[Timing and frequency correction]
    SY --> RC[Remove prefix]
    RC --> F[FFT]
    F --> E[Channel estimation and per-bin equalization]
    E --> D[Select user bins and demap and decode]
```

Suppose user $u$ has $N_{d,u}$ **data-bearing** subcarriers each symbol, modulation order $M$, and FEC rate $r_c$. With $k=\log_2M$ coded bits per QAM symbol, the approximate information rate is

$$
R_{u,\mathrm{info}}\approx\frac{N_{d,u}\log_2(M)r_c}{T_u+T_{\mathrm{CP}}}.
$$

This counts one spatial layer and continuous scheduling. Pilots/nulls are excluded from $N_{d,u}$. Time allocation, variable modulation/layers, control, headers, retransmissions and idle intervals need separate accounting; application throughput is smaller. For scheduled fraction $d_u$, multiply by $d_u$ if the other assumptions are unchanged.

**Worked example:** $N=64$, $F_s=960$ ksample/s, $N_g=16$ give $\Delta f=15$ kHz, $T_u=66.6667$ μs, $T_{\mathrm{CP}}=16.6667$ μs and $T_{\mathrm{sym}}=83.3333$ μs. CP efficiency is $64/80=80\%$; CP time is 25% of useful duration but 20% of transmitted duration. A user assigned 12 bins, two of them pilots, has $N_d=10$. QPSK with $r_c=3/4$ carries $10(2)(3/4)=15$ information bits per OFDM symbol, hence **180 kbit/s**. With 16-QAM at the same code rate it is **360 kbit/s**. At 50% scheduling duty, rates halve. The 12-bin allocation spans $12(15)=180$ kHz on the grid; this grid width is not an exact out-of-band spectral mask. These illustrative numbers do not implement an LTE/NR resource block or its full overhead.

### 15.8 Time-Frequency Resource Grids and Adaptation

A resource grid indexes subcarrier (vertical) and OFDM-symbol interval (horizontal). Allocated rectangles may change with time; some cells carry known pilots or control rather than data. Users with different channel quality can receive different QAM/FEC choices. More bits per symbol require more reliable symbol decisions; the scheduler cannot raise modulation order without considering BER/BLER and interference. See [modulation adaptation](#1213-modulation-order-raised-cosine-bandwidth-and-adaptation) and [coding-rate accounting](#132-code-rate-block-codes-and-information-throughput).

![Educational FDMA allocation, TDMA slots, exact CDMA chips and conceptual OFDMA user grid](communication_examples/multiple_access_resource_grids.png)

The figure is generated from specified allocations and the exact chip example, not measured RF data. White FDMA gaps/TDMA gaps are guard allowances; OFDMA user colors identify assigned bins, while zero-valued rows are unallocated/DC/edge bins. The MATLAB demo marks pilot rows separately. Time and frequency resources can be combined with spatial layers; a grid alone does not capture every MIMO dimension.

### 15.9 SDMA, Beamforming, and Multiuser MIMO

An antenna array samples/transmits a field through multiple ports. Relative complex weights set relative amplitude and phase, changing directional response. SDMA serves users whose spatial channels are sufficiently distinguishable; users may share the same time/frequency cells. A beam is not a perfectly bounded cone: sidelobes, multipath, channel correlation and estimation error create interference.

For one narrowband subcarrier of a downlink with $N_t$ transmit ports and $K$ single-antenna users, define

- $\mathbf x\in\mathbb C^{N_t\times1}$: transmitted port samples;
- $\mathbf H\in\mathbb C^{K\times N_t}$: channel matrix, whose entry $H_{ki}$ maps transmit port $i$ to user $k$;
- $\mathbf n\in\mathbb C^{K\times1}$: receiver noise; $\mathbf y$ is the vector of user observations.

Superposition at each receiver gives $y_k=\sum_{i=1}^{N_t}H_{ki}x_i+n_k$, which stacks into

$$
\boxed{\mathbf y=\mathbf H\mathbf x+\mathbf n}.
$$

Let $\mathbf s\in\mathbb C^{K\times1}$ contain unit-average-energy independent user symbols and $\mathbf W\in\mathbb C^{N_t\times K}$ be the precoder. Each column weights one user's symbol across ports:

$$
\boxed{\mathbf x=\mathbf W\mathbf s},\qquad
\boxed{\mathbf y=\mathbf H\mathbf W\mathbf s+\mathbf n}.
$$

Writing $\mathbf H\mathbf W=\mathbf A$, $y_k=A_{kk}s_k+\sum_{j\ne k}A_{kj}s_j+n_k$ explicitly separates desired and interfering streams. Since $E[\mathbf s\mathbf s^H]=\mathbf I$, total average transmitted power in normalized units is $E[\mathbf x^H\mathbf x]=\operatorname{tr}(\mathbf W\mathbf W^H)=\lVert\mathbf W\rVert_F^2$. Superscript $H$ denotes conjugate transpose, and $\lVert\cdot\rVert_F$ is the square root of the sum of squared entry magnitudes.

For $K\leq N_t$ and full row rank, zero-forcing uses

$$
\mathbf W_0=\mathbf H^H(\mathbf H\mathbf H^H)^{-1},\quad
\mathbf H\mathbf W_0=\mathbf I,\quad
\mathbf W=\beta\mathbf W_0,\quad
\beta=\sqrt{P_{\mathrm{tx}}/\lVert\mathbf W_0\rVert_F^2}.
$$

The identity follows by multiplying $\mathbf H\mathbf H^H$ by its inverse. Thus ideal received signals are $\beta\mathbf s+\mathbf n$, not necessarily unit gain after power normalization. $P_{\mathrm{tx}}$ is the chosen total average power budget. Nearly dependent channel rows make the inverse ill-conditioned, increase the unnormalized power demand and reduce $\beta$ at fixed power. Regularized/MMSE precoders trade interference suppression against these penalties. Uplink processing instead combines multiple receive-antenna observations; it uses different matrix dimensions but the same linear-channel principles.

```mermaid
flowchart LR
    S[Independent user symbols] --> W[Complex precoder W]
    W --> A[Multiport antenna array and RF chains]
    A --> H[Propagation and antenna channel H]
    H --> U1[User 1: desired stream and residual interference]
    H --> U2[User 2: desired stream and residual interference]
    U1 --> FB[Channel estimates or feedback]
    U2 --> FB
    FB --> W
```

**Practical multiport antennas:** port isolation, impedance matching, radiation efficiency, polarization and embedded radiation patterns influence achievable channels. Mutual coupling changes port currents and patterns; spatial correlation describes similarity of effective propagation channels. They are related design concerns but not identical, and a favorable isolation number alone does not prove high MIMO throughput. Array calibration, RF-chain phase error, finite phase resolution, CSI age and per-port power constraints affect precoding. The simple matrix demo below does not simulate electromagnetic coupling or the project's antenna designs.

### 15.10 Power-Domain NOMA and Successive Cancellation

Power-domain downlink NOMA intentionally superposes users on the same time/frequency resource. For independent zero-mean unit-average-energy symbols $s_1,s_2$ and allocated powers $P_1,P_2$,

$$
x=\sqrt{P_1}s_1+\sqrt{P_2}s_2.
$$

Expanding $E[|x|^2]$ yields $P_1E[|s_1|^2]+P_2E[|s_2|^2]+2\sqrt{P_1P_2}\operatorname{Re}E[s_1s_2^*]=P_1+P_2$. The cross term vanishes under the stated independence/zero-mean assumptions. Instantaneous energy need not equal this average. In this model power is in consistent normalized units (or watts with correspondingly normalized symbols).

User $i$ receives $y_i=h_ix+n_i$ with scalar channel $h_i$ and noise variance $\sigma_i^2=E[|n_i|^2]$. Typically user 1 has the weaker effective channel and is allocated more power; this is a design choice subject to both users' decodability, not an unconditional rule. User 1 decodes its own signal treating user 2 as interference. User 2 first decodes user 1, reconstructs its waveform, subtracts it, then decodes its own stream: **successive interference cancellation (SIC)**.

$$
\gamma_1=\frac{|h_1|^2P_1}{|h_1|^2P_2+\sigma_1^2},\qquad
\gamma_{2\to1}=\frac{|h_2|^2P_1}{|h_2|^2P_2+\sigma_2^2},\qquad
\gamma_2^{\mathrm{ideal}}=\frac{|h_2|^2P_2}{\sigma_2^2}.
$$

These are signal-to-interference-plus-noise power ratios, not BER formulas. User 1's coding/modulation must allow decoding at both its own receiver and user 2. If an average fraction $\epsilon$ of user 1's received power remains after cancellation, a simplified residual model is $\gamma_2=|h_2|^2P_2/(\epsilon|h_2|^2P_1+\sigma_2^2)$. Actual decoder errors produce more structured residuals.

```mermaid
flowchart LR
    S1[Weak-user symbols scaled by square root P1] --> ADD[Superposition]
    S2[Strong-user symbols scaled by square root P2] --> ADD
    ADD --> C[Radio channel]
    C --> W[Weak user decodes own stream with interference]
    C --> D[Strong user decodes weak stream first]
    D --> RE[Re-encode and reconstruct weak waveform]
    RE --> SUB[Subtract from buffered received samples]
    SUB --> OWN[Decode strong-user stream]
```

**Example:** $P_1=0.8$, $P_2=0.2$, $s_1=+1$, $s_2=-1$ give $x=\sqrt{0.8}-\sqrt{0.2}=0.447214$. Instantaneous energy is 0.2; the average over independent equiprobable signs is 1. For unit channel gain and noise power 0.01, ideal post-SIC user-2 SINR is $0.2/0.01=20$; if $\epsilon=0.05$, it falls to $0.2/(0.05(0.8)+0.01)=4$. This compares idealized cancellation models, not a promised achievable rate.

Potential benefits include serving unequal channel strengths on shared resources and flexible allocation. Costs include SIC latency/complexity, error propagation, channel/power estimation, fairness constraints and sensitivity to residual interference. OFDMA also offers scheduling, adaptive coding and spatial reuse with different receiver complexity. NOMA is not a universal replacement. [3GPP TR 38.812](https://portal.3gpp.org/desktopmodules/Specifications/SpecificationDetails.aspx?specificationId=3236) is explicitly a **study** of NOMA for NR; a study report is not proof that this textbook two-user power-domain scheme is mandatory or generally deployed in NR. Code-domain NOMA proposals also exist and should not all be equated with this particular SIC example.

### 15.11 Cellular Evolution and Standards Boundaries

These are representative families, not a claim that every system of one generation uses the same method. Duplexing (FDD/TDD) separates directions; it is distinct from allocating users, even when time/frequency resources serve both purposes.

| Family | Representative access/waveform organization | Qualification |
|---|---|---|
| 1G analog cellular, such as AMPS | FDMA voice channels with analog modulation | Frequency reuse and duplex allocation coexist; modulation and access differ |
| 2G GSM | Frequency-separated carriers plus TDMA slots | Eight basic slots per TDMA frame; hopping and logical-channel schedules add structure |
| 2G IS-95/cdmaOne | Direct-sequence CDMA within assigned carriers | Not every 2G system was TDMA |
| 3G WCDMA/UMTS and cdma2000 | CDMA-family radio interfaces, with carrier/duplex/time structure | Distinct families; not identical spreading codes or chip rates |
| 4G LTE | Downlink OFDMA; uplink SC-FDMA, implemented with DFT-spread OFDM | Scheduled frequency/time allocation and MIMO coexist |
| 5G NR | Downlink CP-OFDM; uplink CP-OFDM with optional DFT spreading in specified configurations | OFDMA/time allocation, beamforming and multiuser MIMO combine; waveform alone does not specify scheduler policy |

Primary references supporting these distinctions: [ITU spectrum-planning presentation including AMPS/FDMA](https://www.itu.int/en/ITU-D/Regional-Presence/AsiaPacific/SiteAssets/Pages/Events/2016/Aug-WBB-Iran/Wirelessbroadband/ICT%20wireless%20broadband%20roadmap-Spectrum%20Planning%20for%20Wireless%20Broadband%20fin.pdf); [ETSI GSM 05.02](https://www.etsi.org/deliver/etsi_gts/05/0502/03.08.00_60/gsmts_0502sv030800p.pdf); [Qualcomm's historical identification of IS-95 A/B as cdmaOne](https://www.qualcomm.com/news/releases/2001/02/qualcomm-cdma-technologies-announces-new-family-multimode-and-multiband); [ITU IMT-2000 radio-interface overview](https://www.itu.int/ITU-D/tech/MobileCommunications/IMT_Advanced/IMT_RadioAccess.html); [3GPP TS 36.300, sections 5.1–5.2, via ETSI](https://www.etsi.org/deliver/etsi_ts/136300_136399/136300/17.07.00_60/ts_136300v170700p.pdf); and [3GPP TS 38.300, section 5.1, via ETSI](https://www.etsi.org/deliver/etsi_ts/138300_138399/138300/17.02.00_60/ts_138300v170200p.pdf). These references establish the listed structures; they do not establish vendor deployment statistics or NOMA performance claims.

### 15.12 OFDMA, MIMO, Radar, and ISAC

OFDMA chooses time/frequency allocations, MIMO chooses spatial mappings, QAM chooses symbol alphabets and adaptive coding chooses redundancy. Beamforming changes desired and interfering spatial responses; scheduling coordinates the combination. In an FPGA SDR, resource mapping and IFFT/CP insertion operate on digital complex samples; RF conversion and antenna radiation are subsequent physical stages. Clock/sample synchronization, data-valid handling and fixed-point scaling must respect block boundaries.

Radar also uses arrays, matched filtering, FFTs and deliberately designed waveforms. A conceptual OFDM-based integrated sensing and communication (ISAC) transmitter shares waveform generation and possibly array hardware. A communication receiver estimates symbols, while a sensing receiver compares echoes to known transmitted symbols and processes frequency/time/array variation for delay, Doppler and direction. Communication data must be known or reliably reconstructed for such processing; null bins and uncertain symbols need treatment.

```mermaid
flowchart LR
    Q[User queues and channel or sensing estimates] --> S[Joint time frequency and spatial scheduler]
    S --> G[QAM symbols and known pilots on OFDM grid]
    G --> I[IFFT and cyclic prefix]
    I --> B[Beamforming and RF array]
    B --> U[Communication users: synchronize FFT equalize decode]
    B --> T[Targets and propagation echoes]
    T --> E[Sensing receiver: ADC and leakage mitigation]
    G --> K[Known transmitted symbol reference]
    K --> P[Echo processing across bins symbols and antennas]
    E --> P
    P --> R[Conceptual range Doppler and angle estimates]
    R --> Q
```

This is an architecture, not a validated implementation. Delay/Doppler ambiguity, target motion, clutter, self-interference, synchronization, PAPR and communication/sensing resource conflicts constrain it. CP-based communication assumptions may fail for echoes beyond its delay coverage. A primary research example discussing actual OFDM radar implementation challenges is [Barneto et al., Full-Duplex OFDM Radar With LTE and 5G NR Waveforms](https://arxiv.org/abs/1908.03418); no numerical performance result from that work is asserted here. Multiport antenna design affects the effective sensing/communication channels, but the present lesson does not evaluate this project's antennas or invent ISAC gains.

### 15.13 MATLAB Laboratory and Exact Modeling Scope

Run [communication_examples/multiple_access_demo.m](communication_examples/multiple_access_demo.m) from the project root. It uses base MATLAB and separate labeled figures:

1. Four FDMA allocation intervals with explicit guards, not synthesized RF spectra.
2. Eight TDMA slots and their nondata allowances; duty and throughput arithmetic.
3. The exact two-user CDMA example, all four data-sign combinations, orthogonality and correlation assertions.
4. A conceptual centered 64-bin, eight-symbol OFDMA grid with four user groups, known pilot rows, DC/edge nulls, and QPSK data. A separate noiseless 64-point IFFT/CP/three-tap channel/FFT/equalization round trip verifies bin recovery with a 16-sample prefix.
5. A two-user complex channel, full-rank zero-forcing precoding and total-power normalization. It asserts the matrix identities and noiseless symbol recovery, and compares the unnormalized precoder norm for a nearly dependent channel.

The CP example uses $F_s=960$ ksample/s, unitary transforms and channel taps `[1, 0.2, 0.1j]` at one-sample intervals. It assumes exact channel knowledge and timing. It is not a channel estimator. The MIMO example has independent unit-energy symbols, no noise and a known constant channel; it does not produce radiation patterns or measure antenna isolation. There is no standards framing, RF impairment, scheduler optimization, fading BER experiment or hardware/conformance test.

The linked static figure was generated using Python/Matplotlib from analytical allocations. Execution status of the MATLAB program is recorded in the update log; source assertions do not establish that MATLAB execution succeeded.

### 15.14 Comparison and Examination Formula Sheet

| Technique | Separation resource | Receiver operation | Main limitations | Typical connection |
|---|---|---|---|---|
| FDMA | Assigned frequency bands | Band selection and demodulation | Guards, filtering, oscillator error, idle allocation | Analog cellular; carrier partitioning |
| TDMA | Assigned time intervals | Burst synchronization and slot selection | Guards, timing advance, burst rate and latency | GSM; time-domain scheduling |
| CDMA | Chip sequences sharing a band | Correlation/despreading and channel processing | Near–far, nonzero correlations, multipath | IS-95, WCDMA, cdma2000 |
| OFDMA | Orthogonal subcarriers allocated over time | CP removal, FFT, channel equalization and user selection | CFO/time variation, CP/pilots, PAPR and scheduling | LTE downlink; NR resource allocation |
| SDMA | Distinguishable spatial channels | Precoding/combining across array ports | Channel correlation, CSI error, calibration and RF constraints | Multiuser MIMO and beamforming |
| Power-domain NOMA | Different power-weighted streams on shared resources | Interference-aware decoding and SIC | Error propagation, residual interference, complexity and rate constraints | Studied access strategies; not mandatory NR baseline |

| Formula | Meaning and conditions |
|---|---|
| $B_{\mathrm{total}}=\sum B_u+\sum G_i+G_L+G_H$ | Disjoint FDMA bands and separately counted guards, Hz |
| $T_F=N_sT_s+T_h$ | Frame duration, seconds |
| $D_{u,\mathrm{data}}=q_u(T_s-T_g)/T_F$ | Useful TDMA duty with stated nondata allowance |
| $\overline R_u=D_{u,\mathrm{data}}R_{\mathrm{burst}}r_c\eta_p$ | Payload bit/s under the stated duty/FEC/overhead model |
| $\mathrm{SF}=L=R_{\mathrm{chip}}/R_b$ | Chips per binary symbol in this spreading model |
| $\rho_{uv}=L^{-1}\sum c_u[\ell]c_v[\ell]$ | Real aligned code correlation |
| $\widehat b_v=L^{-1}\sum r[\ell]c_v[\ell]$ | Ideal unit-gain despreader output |
| $\Delta f=1/T_u=F_s/N$ | Minimum uniform OFDM spacing under useful-window orthogonality |
| $\eta_{\mathrm{CP}}=N/(N+N_g)$ | Fraction of transmitted duration carrying useful samples |
| $R_{u,\mathrm{info}}\approx N_{d,u}\log_2(M)r_c/(T_u+T_{\mathrm{CP}})$ | One layer, continuous allocation, pilots excluded from data bins |
| $\mathbf y=\mathbf H\mathbf W\mathbf s+\mathbf n$ | Narrowband/subcarrier multiuser downlink model |
| $\mathbf W_0=\mathbf H^H(\mathbf H\mathbf H^H)^{-1}$ | Full-row-rank zero-forcing precoder before power normalization |
| $x=\sqrt{P_1}s_1+\sqrt{P_2}s_2$ | Two-user power-domain superposition with unit-energy symbols |

For linear single-carrier pulse shaping, [raised-cosine bandwidth](#115-raised-cosine-spectrum-and-excess-bandwidth) is $B=(1+\alpha)R_s/2$ one-sided baseband. This is not a substitute for an OFDMA allocation/mask calculation. In all rate formulas, raw modulation bits, FEC information bits and application payload are different quantities.

### 15.15 Worked Examination Questions

1. **How does FDMA differ from FDM?** FDM describes combining frequency-separated streams; FDMA allocates bands to users and coordinates access. One base-station downlink can perform both.
2. **Four 200 kHz users have 50 kHz internal guards. Find the span and frequency fill.** There are three guards: $B=800+150=950$ kHz. With no edge allowance, fill is $800/950=84.21\%$.
3. **Find duty and throughput for the eight-slot example.** $T_F=8$ ms; useful duty is $0.9/8=0.1125$. At 1 Mbit/s, $R=112500$ bit/s; multiplying by FEC rate 3/4 gives $84375$ information bit/s before other overhead.
4. **A user receives two of those slots. What changes?** Data time is 1.8 ms/frame, so duty is 22.5% and uncoded user rate is 225 kbit/s. Other users cannot simultaneously use those same time/frequency resources in orthogonal TDMA.
5. **At 100 kbit/s and spreading factor four, find chip rate.** $R_{\mathrm{chip}}=4(100000)=400000$ chip/s and chip duration is 2.5 μs. Nominal processing-gain ratio is four, or 6.0206 dB, under the relevant interference model.
6. **Prove the supplied CDMA codes are orthogonal.** Dot product is $1-1-1+1=0$; both squared norms are four. Normalized self-correlations are one and cross-correlation is zero.
7. **Recover both data signs from the given combined chips.** $\mathbf r=[0,2,-2,0]$. Correlation with A gives $4/4=+1$; with B gives $-4/4=-1$. These calculations presume aligned ideal channels, not arbitrary asynchronous CDMA.
8. **Why can near–far interference survive spreading?** An interferer's correlator term is $A_ub_u\rho_{uv}$. If amplitude is 10 times the desired amplitude and correlation is 0.2, the interference magnitude is twice the desired unit-amplitude symbol. Perfect zero correlation would remove this particular term, but is not generally preserved by the link.
9. **Derive spacing for $T_u=66.6667$ μs.** Orthogonality requires $\Delta f T_u=1$, hence approximately 15000 Hz. For $F_s=960000$ and $N=64$, the exact calculation is $F_s/N=15000$ Hz.
10. **A 64-sample useful symbol has a 16-sample prefix. What overhead is present?** Efficiency is $64/80=0.8$; prefix/transmitted duration is $16/80=20\%$, whereas prefix/useful duration is $16/64=25\%$. State the denominator.
11. **Compute the example OFDMA user rate for 16-QAM.** Ten data bins each carry four coded bits; rate-3/4 FEC leaves 30 information bits/symbol. Divide by $80/960000$ seconds to obtain 360 kbit/s before other overhead.
12. **Does a 16-sample CP support a 20-tap channel?** No: memory is 19 samples, so at least 19 prefix samples are required in this ideal discrete model. A 17-tap channel just meets the 16-sample requirement, assuming correctly aligned windows and other conditions.
13. **What are matrix dimensions for four ports and two single-antenna users?** $\mathbf H$ is $2\times4$, $\mathbf W$ is $4\times2$, $\mathbf s$ is $2\times1$, $\mathbf x$ is $4\times1$ and $\mathbf y$ is $2\times1$. $\mathbf H\mathbf W$ is a $2\times2$ effective user channel.
14. **Show why identical user channels defeat two-stream zero forcing.** Identical rows make $\mathbf H$ rank deficient, so $\mathbf H\mathbf H^H$ is singular. Independent interference-free streams cannot be recovered by this inverse. The scheduler can separate those users in time/frequency instead.
15. **Compute the NOMA residual-interference penalty.** With $P_1=0.8$, $P_2=0.2$, unit gain and noise 0.01, post-SIC SINR is 20 ideally; a residual fraction 0.05 yields denominator $0.04+0.01=0.05$ and SINR four. These ratios are approximately 13.0103 dB and 6.0206 dB.
16. **Is every 4G/5G link simply OFDMA?** No. LTE uses DFT-spread OFDM/SC-FDMA uplink, and NR supports the specified optional uplink DFT spreading. Time allocation, duplexing, MIMO, control and coding coexist with the multicarrier resource organization.

### 15.16 Common Misconceptions and Revision Notes

| Misconception | Correction |
|---|---|
| Each cellular generation has exactly one access method | Families differ and combine frequency, time, code, spatial and duplex structures |
| Orthogonal codes separate users at any timing offset | Orthogonality is defined for specific alignment and effective channels |
| Spreading creates free AWGN SNR gain | Energy per bit, chip normalization and the interference model must be stated |
| OFDM and OFDMA are interchangeable | OFDM is waveform construction; OFDMA allocates its resources among users |
| OFDM subcarriers require empty bands between each sinc spectrum | Spectra may overlap while useful-window inner products vanish |
| A cyclic prefix increases useful information per symbol | It repeats samples to support channel handling and reduces time efficiency |
| More antenna ports guarantee independent user channels | Effective rank, correlation, embedded patterns, efficiency and CSI determine separability |
| Zero forcing has no power or noise penalty | Ill-conditioned channels demand large weights or reduce gain at fixed transmit power |
| NOMA always beats OFDMA | Gains depend on channel/power/rate assumptions and cancellation quality; complexity and overhead matter |
| A NOMA study report proves mandatory 5G deployment | Study, normative specification and commercial implementation are different evidence |
| An OFDMA grid width equals a guaranteed emission mask | Practical pulse/window/filter and RF behavior determine out-of-band emissions |

**Revision:** identify the shared resource, then state the separation assumptions. FDMA selects bands; TDMA selects synchronized intervals; CDMA correlates chip codes; OFDMA combines orthogonal FFT bins with user scheduling; SDMA exploits channel rank and complex spatial weights; NOMA deliberately superposes streams and uses interference-aware decoding. Count guards, prefix, pilots, FEC and scheduling duty at the correct level before calculating throughput. For an ISAC design, the same waveform and array may serve communication and sensing, but their timing, interference and resource objectives still require explicit analysis. Detailed OFDM, channel estimation, PAPR and resource scheduling remain separate pending lessons.

## Lesson 1.16 — Orthogonal Frequency Division Multiplexing

OFDM turns a wideband frequency-selective channel into many narrowband symbol channels that can often be equalized one complex coefficient at a time. It does so through orthogonal waveforms, block processing and a carefully chosen cyclic prefix—not by removing multipath from the physical environment.

Prerequisites: [complex numbers and Euler's formula](#mf1-complex-numbers-geometry-and-eulers-formula), [Fourier transforms](#mf3-fourier-series-and-the-continuous-time-fourier-transform), [DFT/FFT](#mf4-dtft-dft-fft-bins-and-leakage), [Z-transforms and delays](#mf7-delay-theorem-linearity-and-initial-conditions), [QPSK/QAM](#129-qpsk-gray-mapping-and-two-bpsk-dimensions), [pulse shaping](#lesson-111--pulse-shaping-inter-symbol-interference-nyquist-criterion-and-eye-diagrams), [multiplexing](#lesson-114--multiplexing), [multiple access](#lesson-115--multiple-access-techniques) and [channel coding](#lesson-113--error-detection-and-error-correction). Lesson 1.15's OFDMA introduction remains intact; this lesson develops the underlying transceiver in detail.

### 16.1 Why Multicarrier Transmission Helps

At high single-carrier symbol rates, symbol duration becomes short compared with significant multipath delays. A receiver then sees the current symbol together with delayed versions of earlier ones: inter-symbol interference (ISI). Reflections from buildings, ground and objects produce differently delayed, attenuated and phase-shifted paths. Delay spread measures the distribution of these arrivals; an RMS delay spread is not the same as the maximum channel memory used in a strict CP condition.

For aggregate QAM symbol rate $R_s$, splitting symbols across $N_a$ parallel streams gives roughly $R_s/N_a$ symbols/s per stream before guards and overhead. Each symbol lasts longer, so the same physical delay occupies a smaller fraction of it. More precisely, OFDM chooses a useful duration $T_u$ and sends one symbol per active subcarrier during that interval. A prefix then handles the remaining boundary interference. Narrow subcarriers sample the frequency-selective channel; deep fades still require coding, equalization and possibly adaptation.

```mermaid
flowchart TD
    B[Same information stream] --> S[Single carrier: short symbols at high rate]
    B --> P[Parallel symbols across slower subcarriers]
    S --> E[Channel memory may span many symbol intervals]
    P --> O[OFDM: long useful symbol with cyclic prefix]
    E --> EQ[Temporal equalization required]
    O --> FE[FFT and per-subcarrier equalization under stated conditions]
```

Conceptually, early multicarrier transmission required banks of oscillators and filters; digital DFT/IFFT processing makes a large bank practical. The CP makes channel equalization especially convenient. This is motivation for the architecture, not a claim that single-carrier systems cannot equalize multipath or use frequency-domain equalization.

```mermaid
flowchart LR
    T[Transmitting antenna] --> D[Direct path: delay 0 and complex gain h0]
    T --> B[Building reflection: delay tau1 and gain h1]
    T --> G[Ground reflection: delay tau2 and gain h2]
    D --> R[Receiving antenna: sum of delayed fields]
    B --> R
    G --> R
    R --> M[Effective multipath impulse response]
```

**Conventional FDM** usually separates bands sufficiently for practical channel-select filters, with guards. **OFDM** places carriers on an orthogonal grid. Their finite-duration sinc spectra overlap, but the receiver's matched Fourier projections separate them in the ideal model. Orthogonality does not imply finite spectral support or automatic compliance with emission masks. Windowing, filtering and RF reconstruction remain relevant, as in [pulse-shaping theory](#111-physical-pulses-bandwidth-and-symbol-rate).

### 16.2 Complete Orthogonality Integral and Overlapping Spectra

Let $j^2=-1$, $T_u>0$ be useful duration in seconds, $\Delta f$ be spacing in hertz, and $k,\ell$ be integer subcarrier indices. From Euler's formula, $\phi_k(t)=e^{j2\pi k\Delta f t}$ is a rotating unit phasor. A receiver multiplies by the **conjugate** of its desired phasor and integrates:

$$
\begin{aligned}
\langle\phi_k,\phi_\ell\rangle
&=\frac{1}{T_u}\int_0^{T_u}\phi_k(t)\phi_\ell^*(t)\,dt\\
&=\frac{1}{T_u}\int_0^{T_u}e^{j2\pi(k-\ell)\Delta f t}\,dt\\
&=\begin{cases}
1,&k=\ell,\\
\displaystyle\left[\frac{e^{j2\pi(k-\ell)\Delta f t}}
{j2\pi(k-\ell)\Delta f T_u}\right]_{0}^{T_u},&k\ne\ell
\end{cases}\\
&=\frac{e^{j2\pi(k-\ell)\Delta f T_u}-1}
{j2\pi(k-\ell)\Delta f T_u},\quad k\ne\ell.
\end{aligned}
$$

The conjugate changes the subtraction of phases: matching carriers become a constant; mismatched ones rotate. Their integral vanishes when they complete a nonzero integer number of cycles. Choosing the smallest positive uniform spacing gives

$$
\boxed{\Delta fT_u=1,\qquad \Delta f=1/T_u}.
$$

Larger integer multiples also work but leave a sparser grid. Without conjugation the exponent would contain $k+\ell$, which is not the desired test of matching frequencies.

For a unit rectangular useful-time window on $[0,T_u)$, the CTFT of subcarrier $k$ is

$$
\Phi_k(f)=T_u e^{-j\pi(f-f_k)T_u}\operatorname{sinc}((f-f_k)T_u),\quad
f_k=k\Delta f,\quad \operatorname{sinc}(v)=\frac{\sin(\pi v)}{\pi v},
$$

with $\operatorname{sinc}(0)=1$. The transform follows by integrating $e^{-j2\pi(f-f_k)t}$ over the window. At another carrier center, $(f_\ell-f_k)T_u=\ell-k$, a nonzero integer, so its contribution is zero. The pulses overlap between centers. A transmitted CP extends the block; the useful FFT window—not the entire CP-extended interval—is the orthogonality interval in this derivation.

```mermaid
flowchart LR
    R[Received sum of subcarriers] --> C[Multiply by conjugate carrier ell]
    C --> I[Integrate over useful interval Tu]
    I --> M[Matching carrier: constant contribution]
    I --> Z[Other ideal grid carriers: zero net contribution]
```

Frequency offset, substantial Doppler variation during a symbol, phase noise and inappropriate window placement can break the cancellation. A small timing shift entirely within the valid CP window instead gives a correctable phase ramp; it need not cause ICI. See the synchronization section for that distinction.

### 16.3 Deriving the IFFT Waveform and Its Scaling

Choose sample rate $F_s$ sample/s and FFT size $N$, so $T_u=N/F_s$ and $\Delta f=F_s/N$. Let $X[k]$ be the complex QPSK/QAM coefficient in bin $k$, $0\leq k<N$. Sampling a sum of carriers at $t=n/F_s$ gives $e^{j2\pi k(F_s/N)n/F_s}=e^{j2\pi kn/N}$. With MATLAB's convention,

$$
\boxed{x[n]=\frac{1}{N}\sum_{k=0}^{N-1}X[k]e^{j2\pi kn/N}},\quad 0\leq n<N.
$$

The forward transform is $X[k]=\sum_{n=0}^{N-1}x[n]e^{-j2\pi kn/N}$. Substituting the inverse expression gives

$$
\sum_nx[n]e^{-j2\pi\ell n/N}
=\frac{1}{N}\sum_kX[k]\sum_ne^{j2\pi(k-\ell)n/N}=X[\ell],
$$

because the inner geometric sum is $N$ for matching indices and zero otherwise. In MATLAB use `x=ifft(X,N,1)` and `X=fft(x,N,1)` when rows index samples/bins and columns index successive symbols.

IFFT scaling matters. Parseval with this convention is

$$
\sum_n|x[n]|^2=\frac{1}{N}\sum_k|X[k]|^2.
$$

For all $N$ bins carrying independent symbols with average energy $E_s$, expected useful-sample power is $E_s/N$. [Lesson 1.15](#156-ofdm-orthogonality-and-the-fft) instead used $1/\sqrt N$ in both directions, giving a unitary pair. Both are valid; changing conventions without changing noise and gain calculations is not.

Bins above $N/2$ represent negative baseband frequencies in MATLAB ordering. `fftshift` reorders a plot around DC. Arbitrary QAM bins give **complex-valued samples**, representing two real DAC streams I and Q. After reconstruction, real RF is

$$
s_{\mathrm{RF}}(t)=\Re\{x_{\mathrm{bb}}(t)e^{j2\pi f_ct}\}
=I(t)\cos(2\pi f_ct)-Q(t)\sin(2\pi f_ct).
$$

Here $f_c$ is RF carrier frequency in hertz and $x_{\mathrm{bb}}=I+jQ$ is interpolated/filtered complex baseband. A real RF waveform does not require a real-valued baseband IFFT; Hermitian symmetry is needed only if the IFFT output itself must be real, as in some other multicarrier applications. Parallel-to-serial conversion sends one sample after another from successive IFFT blocks.

### 16.4 Fully Worked Four-Point IFFT and FFT

Take $N=4$, $\mathbf X=[1,1,-1,-1]$ in unshifted bin order. Since $e^{j\pi/2}=j$, each row below is the sum before dividing by four:

| Sample | Four contributions to the IFFT sum | Output |
|---|---|---|
| $n=0$ | $1+1-1-1=0$ | $x[0]=0$ |
| $n=1$ | $1+j+1+j=2+2j$ | $x[1]=(1+j)/2$ |
| $n=2$ | $1-1-1+1=0$ | $x[2]=0$ |
| $n=3$ | $1-j+1-j=2-2j$ | $x[3]=(1-j)/2$ |

Only $n=1,3$ contribute to the FFT. Write $a=(1+j)/2$, $b=(1-j)/2$:

$$
\begin{aligned}
X'[0]&=a+b=1,\\
X'[1]&=(-j)a+jb=(1-j)/2+(1+j)/2=1,\\
X'[2]&=-a-b=-1,\\
X'[3]&=ja-jb=(-1+j)/2+(-1-j)/2=-1.
\end{aligned}
$$

Thus $\operatorname{FFT}(\operatorname{IFFT}(\mathbf X))=\mathbf X$. Input energy sum is four; output energy sum is one. The useful-sample average power is $1/4$ and the sampled peak power is $1/2$, so its four-sample PAPR is two (3.0103 dB). This small example also shows why real frequency coefficients need not produce real time samples.

### 16.5 Transmitter and Receiver Architecture

```mermaid
flowchart LR
    B[Information bits] --> C[Channel coding]
    C --> R[Interleaving and rate matching as specified]
    R --> Q[QPSK or QAM mapper]
    Q --> A[Subcarrier allocation]
    A --> P[Insert known pilots and null bins]
    P --> I[IFFT: frequency symbols to time samples]
    I --> CP[Copy cyclic prefix and serialize]
    CP --> D[I and Q DACs with reconstruction filters]
    D --> RF[RF upconversion and power amplifier]
    RF --> CH[Radio channel]
    CH --> RX[RF downconversion and ADC]
    RX --> S[Timing and carrier synchronization]
    S --> RM[Block extraction and CP removal]
    RM --> F[FFT]
    F --> E[Channel estimation and equalization]
    E --> DM[Select data bins and soft demap]
    DM --> DEC[Rate recovery deinterleave and channel decode]
```

Coding adds structured redundancy; interleaving distributes related bits across resources and rate matching selects/repeats coded bits for an allocation. Their exact ordering and details are system-specific. The mapper assigns complex symbols, allocation chooses data locations, and pilots supply known references. IFFT combines carriers, CP protects block boundaries under stated assumptions, and the DAC/RF chain produces the physical waveform. Receiver processing reverses the appropriate operations; equalization precedes reliable symbol/bit interpretation.

The educational link below implements the uncoded QPSK/IFFT/CP/channel/FFT/ZF/demapper path, with perfect timing and known channel. It does not silently claim to implement the coding, acquisition or pilot-estimation blocks in this full architecture. For FPGA implementation, coefficient/sample widths, FFT block scaling, buffering, sample-valid timing and clipping must be designed explicitly; [delay registers and DSP hardware](#mf11-from-delay-equations-to-synthesizable-fpga-logic) provide the foundation.

### 16.6 Cyclic Prefix: From Linear to Circular Convolution

A finite impulse-response channel with taps $h[\ell]$, $0\leq\ell<L_h$, produces linear convolution $r[q]=\sum_\ell h[\ell]u[q-\ell]$ of the serialized transmitted samples $u[q]$. Tap spacing is $1/F_s$ seconds. The first $L_h-1$ samples after a new unprotected block begins may depend on the previous block. A zero guard prevents some overlap but does not by itself make the useful block a periodic extension.

Copy the final $N_{\mathrm{CP}}$ samples from the **same** block:

$$
x_{\mathrm{CP}}=[x[N-N_{\mathrm{CP}}],\ldots,x[N-1],x[0],\ldots,x[N-1]].
$$

Relative to the useful-block start, samples at negative indices now satisfy $x[n]=x[n\bmod N]$ for the needed prefix interval. If $N_{\mathrm{CP}}\geq L_h-1$, the channel is effectively time invariant over the block, and the FFT window is correctly placed, then every retained sample satisfies

$$
y[n]=\sum_{\ell=0}^{L_h-1}h[\ell]x[(n-\ell)\bmod N]+w[n],\quad 0\leq n<N.
$$

The receiver has discarded the corrupted leading boundary and kept a **circular convolution** of the current block. Multipath still adds samples; the copied suffix makes their wraparound match the DFT model. Physical analog filters and fractional-delay paths must also be included when determining the effective channel memory.

```mermaid
flowchart LR
    X[Useful block x0 through xN-1] --> T[Copy final Ncp samples]
    T --> P[Prefix followed by entire useful block]
    P --> H[Linear multipath convolution]
    H --> D[Discard prefix with valid timing]
    D --> C[Circular convolution on N retained samples]
```

**Eight-sample example:** let $x=[1,2,3,4,5,6,7,8]$ and $N_{\mathrm{CP}}=2$. Transmit `[7,8,1,2,3,4,5,6,7,8]`. For $h=[1,0.5,0.25]$ (memory two samples), the first retained sample is $1+0.5(8)+0.25(7)=6.75$; the second is $2+0.5(1)+0.25(8)=4.5$. All retained samples are

$$
\mathbf y=[6.75,4.5,4.25,6,7.75,9.5,11.25,13].
$$

These equal the eight-point circular convolution of $x$ with zero-padded $h$. They do not equal the first eight samples of an unprefixed, zero-initialized linear convolution. Prior-block transients affect the discarded prefix rather than these useful samples under the stated memory condition.

Each block occupies $(N+N_{\mathrm{CP}})/F_s$ seconds but carries only $N$ useful samples. Therefore

$$
\boxed{\eta_{\mathrm{CP}}=\frac{T_u}{T_u+T_{\mathrm{CP}}}
=\frac{N}{N+N_{\mathrm{CP}}}},\qquad T_{\mathrm{CP}}=N_{\mathrm{CP}}/F_s.
$$

The eight-plus-two example has efficiency $8/10=80\%$. A 64-plus-16 block has the same efficiency: prefix is 20% of transmitted time, or 25% of useful time. Increasing prefix length reduces net rate; shortening it below effective channel memory risks ISI/ICI. It is not an error-correcting code or a cure for arbitrary channel variation.

### 16.7 Deriving the Frequency-Domain Channel Model

Apply the unnormalized FFT to the circular-convolution equation. Substitute $m=(n-\ell)\bmod N$, so $e^{-j2\pi kn/N}=e^{-j2\pi k(m+\ell)/N}$:

$$
\begin{aligned}
Y[k]&=\sum_{n=0}^{N-1}\sum_{\ell=0}^{L_h-1}
 h[\ell]x[(n-\ell)\bmod N]e^{-j2\pi kn/N}+W[k]\\
&=\left(\sum_{\ell=0}^{L_h-1}h[\ell]e^{-j2\pi k\ell/N}\right)
  \left(\sum_{m=0}^{N-1}x[m]e^{-j2\pi km/N}\right)+W[k]\\
&=\boxed{H[k]X[k]+W[k]}.
\end{aligned}
$$

$Y[k]$ is the received FFT-bin value; $X[k]$ is the transmitted symbol; $H[k]$ is the channel's complex gain at that bin; $W[k]$ is the noise FFT. A complex gain scales amplitude and rotates phase. A long time-domain sum has become a scalar multiplication per bin. This requires the CP/time-invariance/synchronization assumptions; otherwise off-diagonal terms link different bins.

The [Z-transform](#mf6-bilateral-z-transform-complex-z-and-the-roc) expresses the same FIR channel as $H(z)=\sum_\ell h[\ell]z^{-\ell}$. Evaluating at $z=e^{j2\pi k/N}$ gives $H[k]$. The delay operator $z^{-\ell}$ becomes a frequency-dependent phase rotation; the FFT samples the unit-circle frequency response.

For independent circular complex Gaussian noise samples with $E[w[n]]=0$, $E[|w[n]|^2]=\sigma_t^2$, the unnormalized FFT gives $E[|W[k]|^2]=N\sigma_t^2\equiv\sigma_W^2$. Real and imaginary time-noise components each have variance $\sigma_t^2/2$. Stating this factor prevents a hidden $N$-fold SNR error.

### 16.8 Zero-Forcing and MMSE Equalization

**Zero forcing:** with known nonzero $H[k]$, choose $G_{\mathrm{ZF}}[k]=1/H[k]$:

$$
\widehat X_{\mathrm{ZF}}[k]=Y[k]/H[k]=X[k]+W[k]/H[k].
$$

Writing $H=|H|e^{j\theta}$ gives $1/H=e^{-j\theta}/|H|$: undo the phase rotation and amplitude change. Noise variance becomes $\sigma_W^2/|H|^2$. A deep fade therefore amplifies noise severely; a true zero cannot be inverted. An inaccurate $\widehat H$ leaves amplitude/phase error as well.

**Numerical example:** $H=0.5e^{j\pi/3}$ and $X=1$ give noiseless $Y=0.25+j0.433013$. Division by $H$ returns one. If $\sigma_W^2=0.01$, output noise variance is $0.01/0.25=0.04$. At $|H|=0.1$ it becomes one.

**Linear MMSE:** choose complex $G$ to minimize $E[|X-GY|^2]$, assuming independent zero-mean symbols/noise, symbol energy $E_s=E[|X|^2]$, known $H$ and noise variance $\sigma_W^2$. Expand

$$
J(G)=E_s-GH E_s-G^*H^*E_s+|G|^2(|H|^2E_s+\sigma_W^2).
$$

Setting the derivative with respect to $G^*$ to zero gives

$$
-H^*E_s+G(|H|^2E_s+\sigma_W^2)=0,\qquad
\boxed{G_{\mathrm{MMSE}}=\frac{H^*}{|H|^2+\sigma_W^2/E_s}}.
$$

The added denominator term avoids extreme inversion. It trades bias for lower mean-squared error; it does not reconstruct erased information. For $H=0.1$, $E_s=1$, $\sigma_W^2=0.01$, $G_{\mathrm{ZF}}=10$, $G_{\mathrm{MMSE}}=5$. ZF MSE is one; MMSE has desired gain 0.5, bias-error power 0.25 and noise-error power 0.25, so MSE is 0.5. Soft demappers must account for effective gain and noise, rather than treating every equalized observation as equally reliable.

```mermaid
flowchart LR
    Y[FFT values Y] --> MUL[Multiply by complex equalizer G]
    H[Channel estimate Hhat] --> CO[Compute ZF or MMSE coefficient]
    V[Noise and symbol-energy estimates for MMSE] --> CO
    CO --> MUL
    MUL --> X[Compensated symbols with residual noise]
    X --> D[Reliability-aware demapper]
```

### 16.9 Pilot-Based Channel Estimation

Pilots are known transmitted symbols in selected time-frequency locations. They let the receiver distinguish channel distortion from unknown data. For a pilot bin, $Y_p[k]=H[k]X_p[k]+W_p[k]$. Minimize $|Y_p-HX_p|^2$ with respect to $H$. For $X_p\ne0$, the scalar least-squares solution is

$$
\boxed{\widehat H_{\mathrm{LS}}[k]=Y_p[k]/X_p[k]
=H[k]+W_p[k]/X_p[k]}.
$$

It measures the complex channel through a reference: known symbol phase/amplitude supplies the ruler. Its error variance is $\sigma_W^2/|X_p[k]|^2$ under the preceding noise model. Small pilot magnitude increases sensitivity; larger pilots consume power and may affect PAPR.

Pilots at a subset of bins need interpolation to data bins. For neighboring pilot indices $k_0,k_1$, a simple complex linear interpolation uses $a=(k-k_0)/(k_1-k_0)$ and $\widehat H[k]=(1-a)\widehat H[k_0]+a\widehat H[k_1]$. It approximates, rather than proves, the actual response between them. Sparse pilots can miss rapid frequency-selective variation; time-varying channels need time tracking and sufficiently frequent references. Complex interpolation avoids directly interpolating wrapped phase angles, but still has modeling error near rapid rotations/nulls.

**Example:** $X_p=1$, $H=0.8+j0.6$, and a particular noise realization $W_p=0.02-j0.01$ give $Y_p=0.82+j0.59$ and the same LS estimate. The estimate error is $0.02-j0.01$; its squared magnitude is 0.0005. That single realization is not a measured noise variance.

```mermaid
flowchart LR
    Y[Received FFT grid] --> P[Extract pilot locations]
    X[Known pilot symbols and locations] --> LS[Divide received by transmitted pilots]
    P --> LS
    LS --> I[Frequency and time interpolation or tracking]
    I --> H[Channel estimate at data bins]
    H --> E[Equalization and reliability estimates]
    Y --> E
```

Pilot contamination/interference, CFO, phase noise and CP failure violate the simplest scalar observation model. Blind and decision-directed methods are alternatives, with their own assumptions. The main link demo uses the true channel so that estimation error is not confused with equalizer/noise behavior; a separate pilot illustration is not a practical estimator validation.

### 16.10 Timing, CFO, Sampling Clock, Doppler, and ICI

Symbol acquisition identifies block boundaries; carrier acquisition estimates transmitter/receiver frequency differences. With receiver residual carrier offset $f_{\mathrm{off}}$ Hz, define

$$
\boxed{\epsilon=\frac{f_{\mathrm{off}}}{\Delta f}},\qquad
r_\epsilon[n]=r[n]e^{j2\pi\epsilon n/N}.
$$

$\epsilon$ is dimensionless: offset measured in subcarrier spacings. At $\Delta f=15$ kHz, offsets 1.5 kHz and 3 kHz give $\epsilon=0.1$ and 0.2. With $N=64$, $F_s=960$ ksample/s, a 1.5 kHz offset adds $2\pi(1500)/960000=0.00981748$ rad/sample, accumulating $0.2\pi$ radians over the useful duration.

For the noiseless flat-channel case, substitute the IFFT into the offset FFT:

$$
Y_\epsilon[\ell]=\sum_kX[k]C_N(k-\ell+\epsilon),\quad
C_N(q)=\frac1N\sum_{n=0}^{N-1}e^{j2\pi qn/N}
=e^{j\pi q(N-1)/N}\frac{\sin(\pi q)}{N\sin(\pi q/N)}.
$$

Use the finite-sum limit where numerator and denominator vanish. Fractional CFO makes off-diagonal coefficients nonzero: one symbol leaks into others as **intercarrier interference**. The desired-bin coefficient is $C_N(\epsilon)$. At integer CFO the ideal bins are shifted/permuted rather than diffusely leaked; they are still incorrectly labeled unless the receiver resolves the offset. CFO also produces symbol-to-symbol common phase rotation across a continuous stream.

```mermaid
flowchart LR
    X[Orthogonal grid symbols] --> I[IFFT]
    I --> R[Residual frequency offset or time-varying phase]
    R --> F[FFT with nominal reference]
    F --> D[Desired-bin gain and phase error]
    F --> L[Off-diagonal leakage: ICI]
    E[Frequency and phase tracking] --> R
```

**Timing:** a useful FFT window shifted by integer $\delta$ samples within a valid circular interval gives $Y[k]=H[k]X[k]e^{j2\pi k\delta/N}$ under the stated indexing. That is a phase ramp, which a consistent channel estimate can include. For a causal channel of memory $L_h-1$ and the nominal window at the useful start, a sufficient safe early-window interval is $L_h-1-N_{\mathrm{CP}}\leq\delta\leq0$. A 16-sample CP and five-sample memory allow $-11\leq\delta\leq0$ under this model. Outside valid timing margins, samples from adjacent blocks enter and produce ISI/ICI. Fractional timing needs the effective analog/discrete channel treatment.

**Sampling-clock offset** means ADC/DAC sample rates differ: the FFT grid is stretched and timing drifts across a packet, causing frequency-dependent phase drift and eventually ICI/window errors. **Doppler** shifts paths because of motion; one common shift can resemble CFO, but different path Dopplers make the channel time varying within a symbol. **Phase noise** is random oscillator phase variation, often producing common phase error plus ICI. CP handles delay memory, not these general frequency/time disturbances. Longer $T_u$ narrows spacing and can increase sensitivity to a fixed Doppler/CFO in hertz.

### 16.11 PAPR, Amplifiers, and Practical Spectra

The time waveform adds many subcarrier phasors. At some instants they align and make a large peak, even when every QPSK symbol has constant magnitude. For a useful interval,

$$
\mathrm{PAPR}=\frac{\max_t|x(t)|^2}{(1/T_u)\int_0^{T_u}|x(t)|^2dt},\qquad
\mathrm{PAPR}_{\mathrm{dB}}=10\log_{10}(\mathrm{PAPR}).
$$

A sampled estimate is $\max_n|x[n]|^2/(N^{-1}\sum_n|x[n]|^2)$. State whether the prefix is included. With all $N$ coefficients equal to one, $x[0]=1$ and all other native samples vanish; Parseval gives mean power $1/N$, hence sampled PAPR $N$. For $N=64$, this is 18.0618 dB. Random QPSK does not always attain that extreme. Native-rate samples can miss intersample peaks; oversampling and an explicit reconstruction model improve the estimate but do not prove an exact continuous-time maximum.

A power amplifier with insufficient headroom clips or compresses peaks. Nonlinearity creates in-band constellation distortion and out-of-band **spectral regrowth**. EVM measures error-vector energy relative to reference-symbol energy under a specified alignment/normalization procedure; one simple RMS definition is

$$
\mathrm{EVM}_{\mathrm{rms}}=
\sqrt{\frac{\sum_i|\widehat S_i-S_i|^2}{\sum_i|S_i|^2}}.
$$

$S_i$ is the reference symbol and $\widehat S_i$ its measured/estimated counterpart after the stated compensation. Noise, estimation errors and RF impairments also contribute; EVM is not uniquely a PAPR measure. Input backoff compares an amplifier reference/saturation power to operating average input power in decibels. More backoff often improves linearity but reduces power efficiency or output power; PAPR alone does not specify required backoff without an amplifier model and performance target.

| Method | Principle | Cost or limitation |
|---|---|---|
| Clipping and filtering | Limit peaks, reduce resulting out-of-band energy | In-band distortion and peak regrowth after filtering |
| Selected mapping / partial transmit sequences | Search equivalent phase-weighted candidates | Computation, candidate signaling or recovery constraints |
| Tone reservation / tone injection | Use extra degrees of freedom to cancel peaks | Power/resource use; receiver or constellation constraints |
| DFT spreading | Spread modulation symbols before subcarrier mapping | Different waveform/allocation properties; not a guarantee of constant envelope |
| Digital predistortion | Compensate a characterized amplifier | Calibration/model complexity; primarily linearization rather than removal of waveform peaks |

### 16.12 LTE, NR, Scheduling, and MIMO

[3GPP TS 36.300, sections 5.1–5.2, via ETSI](https://www.etsi.org/deliver/etsi_ts/136300_136399/136300/17.07.00_60/ts_136300v170700p.pdf) describes LTE downlink OFDM with multiuser frequency allocation (OFDMA), and uplink SC-FDMA implemented with DFT-spread OFDM. DFT spreading precedes subcarrier mapping and IFFT; do not label every LTE direction plain OFDMA. Frequency/time scheduling and MIMO coexist with these waveform choices.

[3GPP TS 38.300, section 5.1, via ETSI](https://www.etsi.org/deliver/etsi_ts/138300_138399/138300/17.02.00_60/ts_138300v170200p.pdf) describes NR downlink CP-OFDM and uplink OFDM with optional transform precoding/DFT spreading in the specified configurations. [TS 38.211, section 4.2 and Table 4.2-1](https://www.etsi.org/deliver/etsi_ts/138200_138299/138211/17.02.00_60/ts_138211v170200p.pdf) defines configurable numerologies, including $\Delta f=15\times2^\mu$ kHz with supported values constrained by configuration, channel and operating range. For example $\mu=0,1,2,3$ give 15, 30, 60 and 120 kHz, with useful durations 66.6667, 33.3333, 16.6667 and 8.3333 μs. Do not infer that every spacing/CP combination is valid everywhere or that actual NR prefixes all equal the demo's fixed quarter-symbol prefix.

A resource grid locates data, pilots, control and unused carriers across frequency/time and spatial layers. A scheduler allocates subsets to users; QAM and coding adapt bits per resource to estimated link quality. For $N_d$ data bins, $M$-ary modulation, FEC rate $r_c$ and scheduling fraction $d$ on one layer,

$$
R_{\mathrm{info}}\approx d\frac{N_d\log_2(M)r_c}{T_u+T_{\mathrm{CP}}}.
$$

Exclude pilot/null resources from $N_d$, and subtract other overhead before claiming payload throughput. For the demo's 64 all-data QPSK bins, $F_s=960$ ksample/s and 16-sample CP, uncoded rate is $128/(80/960000)=1.536$ Mbit/s, not $2F_s=1.92$ Mbit/s. This deliberately unrealistic all-bin allocation is not an NR frame.

On each MIMO subcarrier, the scalar model generalizes to $\mathbf Y[k]=\mathbf H[k]\mathbf X[k]+\mathbf W[k]$. Multiple antenna paths now mix spatial streams, so equalization is a matrix operation. Precoding/combining can separate sufficiently independent user channels as in [SDMA](#159-sdma-beamforming-and-multiuser-mimo). OFDM simplifies delay-domain channel handling but does not guarantee spatial rank or eliminate interuser interference.

### 16.13 OFDM Radar and ISAC: Delay, Doppler, and Resolution

A sensing receiver compares echoes with known transmitted symbols. Under a simplified narrowband-per-subcarrier model with negligible within-symbol Doppler-induced ICI, an isolated reflector contributes

$$
Y[k,m]\approx aX[k,m]e^{-j2\pi k\Delta f\tau}
 e^{j2\pi f_DmT_{\mathrm{sym}}}+W[k,m].
$$

Here $k$ indexes uniformly spaced subcarriers; $m$ indexes OFDM symbols; $a$ is a complex echo coefficient absorbing carrier-dependent constant phase; $\tau$ is propagation delay in seconds; $f_D$ is Doppler frequency in hertz; $T_{\mathrm{sym}}$ is spacing between observations; and $W$ is noise/interference. Multiple scatterers contribute a sum of such terms. Delay creates a phase slope across frequency; motion creates a phase progression across observation time. Dividing by known nonzero $X[k,m]$ gives a channel-response matrix $\widehat H[k,m]$, with amplified noise where symbol magnitude is small. Null bins cannot simply be divided; pilots/data knowledge and missing-bin handling matter.

Taking an **IFFT across frequency** coherently aligns the delay slope into a delay peak. Taking an **FFT across slow time** aligns the Doppler progression into a Doppler peak. Windowing changes sidelobes/resolution; zero padding interpolates the displayed map without creating physical resolving power. The sign convention above produces positive-delay IFFT indices and positive-Doppler FFT frequencies.

```mermaid
flowchart LR
    X[Known OFDM symbol grid] --> TX[IFFT CP and RF array]
    TX --> U[Communication receivers]
    TX --> T[Reflecting targets]
    T --> R[Echo RF receiver and ADC]
    R --> F[Timing CP handling and FFT]
    X --> D[Remove known symbols where nonzero]
    F --> D
    D --> H[Complex response matrix: subcarrier by slow time]
    H --> I[Window and IFFT over frequency]
    I --> S[FFT over slow time]
    S --> M[Range Doppler map and detection]
```

For **monostatic radar**, transmitter and receiver are colocated and delay is round trip. With propagation speed $c\approx3\times10^8$ m/s,

$$
\boxed{R=c\tau/2},\qquad
\boxed{\Delta R\approx c/(2B)},\qquad
\boxed{\Delta f_D\approx1/T_{\mathrm{obs}}}.
$$

$R$ is target range (m), $B$ is effective coherently processed signal bandwidth (Hz), and $T_{\mathrm{obs}}$ is coherent observation duration (s). A rectangular uniformly filled frequency aperture of width $B$ gives a delay response with characteristic scale $1/B$; converting round-trip delay to distance yields $c/(2B)$. A finite slow-time record of duration $T_{\mathrm{obs}}$ similarly has Fourier spacing/rectangular-window resolution scale $1/T_{\mathrm{obs}}$. Exact two-target resolution depends on window, SNR, sampling gaps and detection criterion; these are ideal resolution scales.

For carrier wavelength $\lambda=c/f_c$ and radial speed $v_r$ under the chosen Doppler sign convention, monostatic $f_D=2v_r/\lambda$, hence $\Delta v_r\approx\lambda/(2T_{\mathrm{obs}})$. A **one-way communication** path instead has distance $d=c\tau$ and a one-way radial Doppler factor, not the monostatic factor two. Bistatic radar measures a sum of paths and requires its own geometry.

**Worked example:** with $\tau=2$ μs, monostatic range is 300 m. With $B=20$ MHz, ideal range resolution scale is 7.5 m. At $f_c=24$ GHz, $\lambda=0.0125$ m; a 10 ms coherent record gives $\Delta f_D\approx100$ Hz and $\Delta v_r\approx0.625$ m/s. These are calculations, not achieved measurements.

With uniformly spaced subcarriers, delay phase repeats every $1/\Delta f$; with slow-time spacing $T_{\mathrm{sym}}$, Doppler is ambiguous modulo $1/T_{\mathrm{sym}}$. CP coverage, spectral holes, synchronization and the chosen radar model may impose tighter limits than these ideal ambiguities. In particular, communication CP processing does not automatically support arbitrarily long target delays. [Barneto et al.'s OFDM radar study](https://arxiv.org/abs/1908.03418) documents practical LTE/NR radar issues including empty subcarriers and transmitter leakage. This lesson neither reproduces its experiments nor assigns invented performance figures to the project's ISAC antennas.

### 16.14 MATLAB Transceiver, Illustrations, and Simulation Boundaries

Run [communication_examples/ofdm_transceiver_demo.m](communication_examples/ofdm_transceiver_demo.m) from the project root. Base MATLAB R2016b+ is sufficient; no Communications or Signal Processing Toolbox is required. It contains:

- deterministic random bits and unit-energy Gray QPSK, 64-point MATLAB-normalized IFFT, 16-sample CP and 4000 serialized OFDM blocks;
- a fixed six-tap-span complex channel (three nonzero paths at delays 0, 2 and 5 samples), normalized to unit tap energy, and independent complex AWGN;
- perfect block timing/known channel, CP removal, FFT, known-channel ZF, sign-based QPSK demapping, bit counts and BER over SNR values 0:3:24 dB;
- a noiseless round-trip assertion, dimension/energy/mapping checks, the exact four-point and eight-sample examples, theoretical conditional BER comparison, time waveform/channel plots, pre/post-equalization constellations and native/four-times-oversampled PAPR;
- separate analytical FDM/OFDM sinc-spectrum plots, a subcarrier inner-product matrix, pilot/LS-interpolation illustration, single-tone CFO/ICI illustration and an ideal synthetic range-Doppler map with a known grid-aligned echo.

The x-axis SNR is **ensemble expected received useful-sample signal power divided by time-noise variance**. All 64 bins carry QPSK data, with $E_s=1$ and channel tap-energy sum one, so expected useful-sample power is $1/N$. For $\gamma=10^{\mathrm{SNR}_{\mathrm{dB}}/10}$, the script sets $\sigma_t^2=1/(N\gamma)$, and FFT noise power is $\sigma_W^2=1/\gamma$. It does not measure each noisy record and rescale it to force a particular SNR.

At bin $k$, post-ZF symbol SNR is $|H[k]|^2\gamma$. Under perfect coherent Gray QPSK/AWGN, conditional bit-error probability is

$$
P_b[k]=Q\!\left(\sqrt{|H[k]|^2\gamma}\right)
=\tfrac12\operatorname{erfc}\!\left(\sqrt{|H[k]|^2\gamma/2}\right).
$$

The displayed prediction averages this expression across all bins of the fixed channel, not across a random fading ensemble. Review [QPSK and AWGN conventions](#1212-ebn0-snr-and-complex-awgn-conventions). This SNR is not directly an information-bit $E_b/N_0$ including CP, inactive bins and FEC. For the particular all-bin uncoded model, allocating total transmitted CP-inclusive energy to information bits introduces the factor $E_b/N_0=\gamma/(2\eta_{\mathrm{CP}})$ under the corresponding complex-noise convention; the decision BER instead uses useful-bin energy, so one must also account for the energy spent on the CP.

Plots distinguish theoretical curves, finite-record simulation estimates and analytical illustrations. Zero observed errors do not establish zero BER; at $N_b$ tested bits a common approximate 95% zero-error upper bound is $3/N_b$. Random seeds fix MATLAB reproducibility, not matching random records between MATLAB and Python. Execution status belongs in the update log; unexecuted source/figure commands are not simulation results.

No FEC/interleaver, practical pilots, timing/CFO estimator, ADC/DAC, RF nonlinearity, evolving fading, MIMO antenna model or physical sensing measurement is included in the main link. Pilot/CFO/radar plots are separate simplified illustrations, not impairments silently added to the BER experiment. The radar illustration uses a noiseless prescribed response matrix, rather than simulating propagation and RF echoes through the communication chain.

### 16.15 Comprehensive Formula Sheet

| Formula | Interpretation and assumptions |
|---|---|
| $\Delta f=1/T_u=F_s/N$ | Useful-window orthogonal carrier grid, Hz |
| $x[n]=N^{-1}\sum_kX[k]e^{j2\pi kn/N}$ | MATLAB inverse-DFT convention |
| $X[k]=\sum_nx[n]e^{-j2\pi kn/N}$ | Matching FFT convention |
| $\sum_n\lvert x[n]\rvert^2=N^{-1}\sum_k\lvert X[k]\rvert^2$ | Parseval for that pair |
| $N_{\mathrm{CP}}\geq L_h-1$ | Effective discrete memory fits CP, with valid timing and time-invariant channel |
| $\eta_{\mathrm{CP}}=N/(N+N_{\mathrm{CP}})$ | Useful time / transmitted block time |
| $Y[k]=H[k]X[k]+W[k]$ | Diagonal scalar model under circular-convolution conditions |
| $\sigma_W^2=N\sigma_t^2$ | Unnormalized FFT of independent time-noise samples |
| $G_{\mathrm{ZF}}=1/H$ | Channel inversion; output noise variance $\sigma_W^2/\lvert H\rvert^2$ |
| $G_{\mathrm{MMSE}}=H^*/(\lvert H\rvert^2+\sigma_W^2/E_s)$ | Scalar linear MMSE with stated symbol/noise model |
| $\widehat H_{\mathrm{LS}}=Y_p/X_p$ | Nonzero known pilot; no unmodeled bin interference |
| $\epsilon=f_{\mathrm{off}}/\Delta f$ | Dimensionless normalized CFO |
| $\mathrm{PAPR}=\max\lvert x\rvert^2/E[\lvert x\rvert^2]$ | State time/sample ensemble and observation interval |
| $R_{\mathrm{info}}\approx dN_d\log_2(M)r_c/(T_u+T_{\mathrm{CP}})$ | One-layer rate; other overhead excluded explicitly |
| $R=c\tau/2$, $\Delta R\approx c/(2B)$ | Monostatic round-trip range and ideal bandwidth resolution |
| $\Delta f_D\approx1/T_{\mathrm{obs}}$, $\Delta v_r\approx\lambda/(2T_{\mathrm{obs}})$ | Coherent rectangular-aperture scales; monostatic radial velocity |

### 16.16 Examination Questions with Worked Solutions

1. **Why does increasing single-carrier rate increase ISI sensitivity?** The same physical delay spans more symbol intervals as $T_s=1/R_s$ shrinks. Splitting data among slower streams lengthens useful symbols; CP/equalization still must address channel memory.
2. **For $T_u=50$ μs, derive minimum orthogonal spacing.** The cross-carrier integral vanishes for $\Delta f T_u=1$, so $\Delta f=1/(50\times10^{-6})=20$ kHz.
3. **Why conjugate the reference carrier?** $e^{j2\pi f_kt}e^{-j2\pi f_\ell t}=e^{j2\pi(f_k-f_\ell)t}$. The desired carrier becomes DC; other grid carriers integrate to zero over $T_u$.
4. **Compute the four-point IFFT of $[1,1,-1,-1]$.** The four sums are $0,2+2j,0,2-2j$; dividing by four gives $[0,(1+j)/2,0,(1-j)/2]$. Its FFT is the original vector by the four explicit calculations above.
5. **Append a two-sample CP to $[1,2,3,4,5,6,7,8]$.** Copy suffix `[7,8]` and prepend it. For $h=[1,0.5,0.25]$, the first useful output is $1+4+1.75=6.75$, exhibiting circular wraparound.
6. **Find CP efficiency for 64+16.** $\eta=64/80=0.8$. Prefix overhead is 20% of transmitted duration, and adding 16 samples increases duration relative to useful time by 25%.
7. **A channel has 18 taps; is CP length 16 enough?** Its worst-case discrete memory is 17 samples, so no. At least 17 prefix samples are needed for the ideal aligned FIR condition; practical timing/filter margins may require more.
8. **Derive bin noise variance from time variance 0.001 with $N=64$.** Each FFT output sums 64 independent noise samples with unit-magnitude weights, so variance is $64(0.001)=0.064$, not 0.001 under this FFT normalization.
9. **Equalize $H=0.5e^{j\pi/3}$ and noiseless $Y=0.25+j0.433013$.** $Y/H=1$ within rounding. If bin-noise variance is 0.01, ZF output noise variance is 0.04.
10. **Compare ZF and MMSE for $H=0.1$, $E_s=1$, noise 0.01.** ZF gain ten gives MSE one; MMSE gain five gives signal gain 0.5, bias-error power 0.25 and output-noise power 0.25, totaling 0.5.
11. **Estimate a channel from pilot $X_p=j$ and noiseless $Y_p=-0.6+j0.8$.** Divide by $j$: $\widehat H=0.8+j0.6$. For unit pilot magnitude, LS noise-error variance equals bin-noise variance.
12. **Normalize a 1.5 kHz CFO at 15 kHz spacing.** $\epsilon=1500/15000=0.1$. The extra phase across one useful symbol is $2\pi\epsilon=0.2\pi$ rad, breaking cross-bin cancellation.
13. **Does every timing error cause ICI?** No. An integer shift within the valid circular-convolution window produces a bin-dependent phase ramp. A shift outside the safe window introduces other-block samples and can cause ISI/ICI.
14. **Find the worst aligned-subcarrier sampled PAPR for 64 equal coefficients.** One sample has power one; useful mean power is $1/64$, so PAPR is 64, or $10\log_{10}64=18.0618$ dB. Native samples do not generally capture all continuous-time peaks for arbitrary coefficients.
15. **Calculate the demo's uncoded bit rate.** Each 80-sample transmitted block carries 64 QPSK symbols or 128 bits. At 960 ksample/s, block rate is 12000/s and bit rate is 1.536 Mbit/s before any added framing/pilots/coding.
16. **Compute monostatic range/resolution for delay 2 μs and bandwidth 20 MHz.** $R=(3\times10^8)(2\times10^{-6})/2=300$ m; $\Delta R\approx3\times10^8/(40\times10^6)=7.5$ m. A one-way path with the same delay would be 600 m.
17. **Find velocity resolution scale at 24 GHz over 10 ms.** $\lambda=0.0125$ m, $\Delta f_D\approx100$ Hz, so $\Delta v_r\approx0.0125(100)/2=0.625$ m/s. Windowing and target-detection criteria affect actual separation.
18. **Why do pilots and a known-channel demo differ?** Pilots provide noisy channel estimates that need interpolation/tracking. The demo's true channel removes that uncertainty to isolate CP/FFT/equalizer behavior; it cannot validate an estimator or a complete radio receiver.

### 16.17 Common Misconceptions and One-Page Conceptual Summary

| Misconception | Correction |
|---|---|
| OFDM eliminates multipath | It makes a sufficiently short, slowly varying multipath channel easier to equalize |
| Overlapping spectra necessarily interfere | Useful-window inner products, rather than spectral overlap alone, determine ideal separation |
| The CP contains extra information symbols | It repeats the same block's suffix and consumes time/energy |
| The CP makes any window or Doppler safe | Only specified delay/timing conditions yield the diagonal model |
| A real RF signal requires real IFFT samples | Complex baseband drives I/Q RF generation |
| FFT noise variance is always unchanged | It depends on transform normalization |
| ZF removes channel noise | It inverts the channel and can greatly enhance noise in fades |
| MMSE gives an unbiased perfect inverse | It balances bias and noise according to a statistical model |
| OFDM and OFDMA are competing modulations | OFDM builds the waveform; OFDMA assigns time/frequency resources to users |
| Native-rate PAPR is the exact RF PAPR | Reconstruction, oversampling, prefix/windowing and amplifier behavior matter |
| Zero BER in a finite record proves an error-free link | It bounds rather than proves the underlying error probability |
| Radar delay always maps to distance $c\tau$ | Monostatic round trip requires $R=c\tau/2$ |
| Zero-padding the radar FFT improves physical resolution | It interpolates the map; bandwidth/coherent aperture set resolution scales |

**Conceptual revision page:** bits become complex symbols; symbols occupy FFT bins; the IFFT sums orthogonal carriers into a complex time waveform. Orthogonality comes from conjugate correlation over $T_u$, with spacing $1/T_u$. Serialization, prefix, reconstruction and RF conversion make a physical transmission. A channel adds delayed copies; if its effective memory fits the prefix and synchronization/time variation are controlled, discarding the prefix leaves circular convolution. The FFT converts that convolution into complex per-bin gains. Pilots estimate those gains, equalizers compensate them, and demappers/decoders recover bits with noise-dependent reliability.

Every convenience has a boundary. Guards/pilots/coding reduce throughput; deep fades challenge inversion; CFO/phase noise/Doppler mix bins; large waveform peaks stress amplifiers. OFDMA schedules users on the grid and MIMO adds spatial processing. Radar reuses known symbols to estimate delay and Doppler from frequency/time phase patterns, with round-trip geometry and bandwidth/aperture resolution limits. Keep FFT normalization, noise variance, useful duration, total duration, payload rate and physical assumptions explicit before interpreting any plot or equation. Detailed synchronization, channel-estimator design, PAPR optimization and scheduling remain implementation studies beyond this educational link.

## Lesson 1.17 — Digital Telephony and Transmission Hierarchies

A transmission hierarchy is a repeatable way to aggregate lower-rate channels into larger transport signals while retaining timing, channel identity and maintenance information. This lesson extends [Chapter 6: PCM and telephony](#chapter-6--pcm-and-digital-telephony) and [Lesson 1.14: PCM-TDM](#148-pcm-tdm-telephony-ds0-t1ds1-and-e1); their existing explanations remain the shared introduction. Read [sampling](#chapter-3--sampling-theory), [companding](#chapter-7--companding-and-audio-processing-foundational-overview), [line coding](#chapter-10--line-coding-and-clock-recovery-lesson-110) and [TDM](#144-synchronous-tdm-slots-frames-and-alignment) alongside this chapter.

All rates use decimal units: 1 kbit/s = 1000 bit/s, 1 Mbit/s = $10^6$ bit/s, and 1 Gbit/s = $10^9$ bit/s. Tables describe representative standardized hierarchies and historical arrangements, not a claim about present operator deployment shares. A **line rate**, an **envelope rate**, a **tributary slot sum** and **application payload throughput** are different quantities.

### 17.1 From Exchanges and Analog Carriers to Digital Trunks

A telephone exchange connects a subscriber's local line to the intended destination. Trunks connect exchanges so many calls can share long-distance infrastructure. In an analog FDM carrier system, filtered voice channels are frequency translated into separate bands, often with SSB modulation, and grouped into higher-frequency assemblies. Filters, frequency plans and repeaters make this possible, but noise/distortion from analog amplification and successive links accumulate.

PCM replaces the continuous voice waveform with quantized sample words. Digital regeneration detects symbols and restores timing and pulse shape; when decisions are correct it avoids carrying forward the preceding span's analog waveform noise. It does not erase source quantization error or repair every wrong bit. Digital switches can route selected time slots rather than physically translating every call into a separate analog frequency band.

```mermaid
flowchart LR
    L[Subscriber voice lines] --> E[Exchange: connect and route calls]
    E --> P[PCM channel bank]
    P --> M[Primary TDM multiplex]
    M --> H[Higher-level transmission hierarchy]
    H --> R[Digital regenerator spans]
    R --> D[Destination demultiplex and exchange]
    D --> O[Called subscriber]
```

The design question becomes: how do we combine many channels without losing word boundaries, clock relationships, signaling and fault information? DS/E-carrier PDH systems and later SONET/SDH provide different answers. [The historical communication chapter](#chapter-1--evolution-of-communication-systems) and [analog FDM discussion](#143-fdm-hardware-filtering-and-historical-connections) give the earlier context.

### 17.2 DS0: Speech, Sampling, Companding, and 64 kbit/s

Traditional narrowband telephone speech is commonly described by an approximately 300–3400 Hz usable band. It is not all human hearing. An 8 ksample/s clock places Nyquist frequency at 4 kHz, leaving transition allowance above the voice band for practical filtering. The sample interval is

$$
T_s=\frac{1}{f_s}=\frac{1}{8000\ \mathrm{s}^{-1}}
=0.000125\ \mathrm{s}=125\ \mu\mathrm{s}.
$$

Here $f_s$ is samples/s and $T_s$ seconds/sample. For $q$ bits per sample, one second contains $f_s$ words, each of $q$ bits, so

$$
\boxed{R_{\mathrm{PCM}}=qf_s},\qquad
R_{\mathrm{DS0}}=8\ \mathrm{bits/sample}\times8000\ \mathrm{samples/s}
=64000\ \mathrm{bit/s}.
$$

[ITU-T G.711](https://www.itu.int/rec/T-REC-G.711/en) specifies eight-bit A-law and μ-law PCM mappings for voice. Companding gives finer amplitude resolution near small signals and coarser resolution at larger amplitudes. μ-law is associated with traditional North American/Japanese telephony; A-law with many other national systems. Exact codewords follow their specified segmented mappings and bit conventions, not merely the continuous logarithmic curve. Both yield the same nominal 64 kbit/s rate; neither is an error-correcting code.

```mermaid
flowchart LR
    V[Analog telephone speech] --> A[Anti-alias filter]
    A --> S[8000 samples per second]
    S --> C[G.711 A-law or mu-law sample encoding]
    C --> B[One 8-bit word every 125 microseconds]
    B --> D[DS0-rate channel: 64000 bit per second]
```

**DS0** means digital signal level zero: a 64 kbit/s channel unit. It can carry speech codewords, data or other suitably mapped traffic. It is not inherently one physical wire, one particular line code or a guarantee that every network path is unrestricted 64 kbit/s data. **E0** is a commonly used label for the corresponding 64 kbit/s base channel in E-carrier teaching tables. The underlying rate should be stated regardless of terminology.

### 17.3 Frame Mathematics and PCM-TDM Multiplexing

Let $N_c$ be the number of source channels, $q$ bits per source word, $F_f$ the number of aggregate frames/s and $H$ additional framing bits/frame. If every source contributes one word per frame, $F_f=f_s$, and

$$
L_f=N_cq+H\quad\mathrm{bits/frame},\qquad
T_f=1/F_f\quad\mathrm{s/frame},
$$

$$
R_{\mathrm{line}}=L_fF_f,\qquad
R_{\mathrm{slots}}=N_cqF_f,\qquad
R_{\mathrm{extra}}=HF_f.
$$

Rate is simply bits/frame times frames/second. These expressions assume no uncounted coding expansion and distinguish nominal source-word slots from additional framing bits. Signaling may also consume selected bits **inside** those slots, so $R_{\mathrm{slots}}$ need not be transparent client data. Overhead fraction of line bits is $H/L_f$; overhead relative to slot bits is $H/(N_cq)$, a different denominator.

```mermaid
flowchart LR
    A[Channel 1 sample byte] --> M[Known-order TDM frame assembly]
    B[Channel 2 sample byte] --> M
    C[Other channel sample bytes] --> M
    F[Framing and signaling allocations] --> M
    M --> S[Serial line bits]
    S --> R[Clock recovery then frame alignment]
    R --> D[Extract scheduled channel slots]
    D --> O[Per-channel sample-byte sequences]
```

Clock recovery determines bit timing; frame alignment determines which bit/byte belongs to which channel. Having the right average bit rate alone does not identify frame boundaries.

### 17.4 T1 and DS1: 24 Channels and a Framing Position

The conventional North American primary signal combines 24 DS0-rate slots. Each 125 μs frame contains one eight-bit word per channel plus one extra framing position:

$$
L_{\mathrm{DS1}}=24(8)+1=193\ \mathrm{bits/frame},\qquad F_f=8000\ \mathrm{frames/s},
$$

$$
\boxed{R_{\mathrm{DS1}}=193(8000)=1544000\ \mathrm{bit/s}=1.544\ \mathrm{Mbit/s}}.
$$

The nominal channel-slot sum is $24(64000)=1536000$ bit/s; framing positions contribute 8000 bit/s. Thus $1.536+0.008=1.544$ Mbit/s. The framing-position fraction is $1/193=0.518135\%$ of line bits. A line bit lasts $1/1544000\approx0.647668$ μs. The channel words and extra bit fill the same 125 μs as one source sample interval.

```text
One basic DS1 frame, bits numbered 1 through 193:
[F: 1 bit][CH1: 8 bits][CH2: 8 bits] ... [CH24: 8 bits]
 bit 1     bits 2-9     bits 10-17          bits 186-193
Total = 1 + 24*8 = 193 bits; next frame begins after 125 us.
```

The extra position is not an arbitrary constant synchronization marker in a compliant link. Recognizable sequences across frames support alignment and overhead. Traditional SF/D4 groups 12 frames; ESF groups 24 and uses the framing-bit positions for framing-pattern, CRC and data-link functions. Where robbed-bit channel-associated signaling is used, selected channel least-significant bit positions carry signaling. Those positions remain within the 192 nominal slot bits but are no longer all unmodified sample/data bits. Clear-channel configurations and suitable line coding avoid interpreting every DS1 as a robbed-bit data path.

**DS1** names the signal level; **T1** traditionally names the carrier system transporting it. Everyday usage often conflates them, but framing, signal rate and electrical carrier implementation are distinct. [ITU-T G.704](https://www.itu.int/rec/T-REC-G.704/en) specifies relevant frame structures; [G.703](https://www.itu.int/rec/T-REC-G.703/en) addresses physical/electrical interfaces. Neither the Python byte exercise nor this field sketch implements the full multiframe or line waveform.

### 17.5 E1: 32 Time Slots and Configuration-Dependent Payload

An E1 frame contains 32 eight-bit slots, numbered TS0 through TS31:

$$
L_{\mathrm{E1}}=32(8)=256\ \mathrm{bits/frame},\qquad T_f=125\ \mu\mathrm{s},
$$

$$
\boxed{R_{\mathrm{E1}}=256(8000)=2048000\ \mathrm{bit/s}=2.048\ \mathrm{Mbit/s}}.
$$

Slot duration is $125/32=3.90625$ μs and bit duration is $1/(2.048\times10^6)=0.48828125$ μs. Every recurring slot has a nominal eight-bit-per-frame rate of 64 kbit/s.

| Slots in one frame | Byte count | Role in a traditional 30-voice CAS arrangement |
|---|---|---|
| TS0 | 1 | Frame alignment and associated service/alarm/CRC functions as configured |
| TS1–TS15 | 15 | Voice sample words for 15 channels |
| TS16 | 1 | Channel-associated signaling allocation across a signaling multiframe |
| TS17–TS31 | 15 | Voice sample words for another 15 channels |
| **Total** | **32** | **256 bits every 125 μs** |

This table gives exact slot positions, not a claim that every TS0 byte or TS16 byte has the same contents. [G.704](https://www.itu.int/rec/T-REC-G.704/en) specifies frame alignment/nonalignment and optional CRC-related structures. In traditional CAS, TS16 information is organized across a 16-frame signaling multiframe; it is not simply eight dedicated signaling bits for each voice channel in every frame.

For the conventional 30-voice arrangement,

$$
R_{\mathrm{voice}}=30(8)(8000)=1.920\ \mathrm{Mbit/s},\qquad
R_{\mathrm{TS0+TS16}}=2(8)(8000)=0.128\ \mathrm{Mbit/s}.
$$

The reserved fraction is $2/32=6.25\%$. If the framed service does not require TS16 for CAS or another reserved signaling use, TS16 can carry bearer/data like the other non-TS0 slots: 31 slots total $31(64)=1.984$ Mbit/s. Common-channel signaling may instead use TS16 for a signaling link, so “not CAS” does not automatically mean TS16 is free bearer capacity. An unframed 2.048 Mbit/s service uses different accounting and does not retain these G.704 slot-role guarantees.

| Feature | DS1/T1 basic structure | E1 basic structure |
|---|---|---|
| Frame interval / frame rate | 125 μs / 8000 frames/s | 125 μs / 8000 frames/s |
| Bits per frame | 193 | 256 |
| Slot organization | 24 octets plus one framing position | 32 octets, including TS0 |
| Nominal line rate | 1.544 Mbit/s | 2.048 Mbit/s |
| Nominal channel-slot / voice arrangement | 24 DS0 slots, 1.536 Mbit/s before in-slot signaling | Often 30 voice slots, 1.920 Mbit/s, plus TS0 and TS16 roles |
| Traditional signaling | Robbed-bit signaling in applicable formats; alternatives exist | TS16 CAS or other configured signaling/data use |
| Example line coding | AMI/B8ZS depending on interface/service | Commonly HDB3 on applicable electrical interfaces |
| Essential qualification | Not every slot bit is transparent with robbed-bit signaling | Not every framed E1 has exactly 30 bearer channels |

Line coding controls pulses/transitions and clock recovery; it does not replace PCM, channel mapping or frame alignment. See [Lesson 1.10](#chapter-10--line-coding-and-clock-recovery-lesson-110). Interface details depend on the selected standard/profile, rather than being inferred solely from nominal rate.

### 17.6 North American Hierarchy: DS0 Through DS3

The following is the conventional DS1-based tributary aggregation, not every alternative mapping possible at a given interface. [ITU-T G.702](https://www.itu.int/rec/T-REC-G.702/en) lists hierarchical rates; its service-capacity discussion also distinguishes nominal hierarchy rate from usable service bits.

| Level | Nominal rate | Conventional tributaries | Nominal DS0-equivalent slots | DS0-slot rate sum |
|---|---|---|---|---|
| DS0 | 0.064 Mbit/s | Base channel | 1 | 0.064 Mbit/s |
| DS1 | 1.544 Mbit/s | 24 DS0 slots + frame overhead | 24 | 1.536 Mbit/s |
| DS2 | 6.312 Mbit/s | 4 DS1 | 96 | 6.144 Mbit/s |
| DS3 | 44.736 Mbit/s | 7 DS2 = 28 DS1 | 672 | 43.008 Mbit/s |

```mermaid
flowchart LR
    A[DS0: 64 kbit per second] -->|24 nominal channel slots| B[DS1: 1.544 Mbit per second]
    B -->|4 tributaries plus multiplex overhead| C[DS2: 6.312 Mbit per second]
    C -->|7 tributaries plus multiplex overhead| D[DS3: 44.736 Mbit per second]
```

**DS2 derivation by accounting:** four nominal DS1 tributaries sum to $4(1.544)=6.176$ Mbit/s. The specified DS2 rate is 6.312 Mbit/s, so the new-level nominal difference is

$$
\Delta R_{\mathrm{DS2}}=6.312-4(1.544)=0.136\ \mathrm{Mbit/s}=136\ \mathrm{kbit/s}.
$$

Relative to DS0 slots, $96(0.064)=6.144$ Mbit/s, so the total difference is $6.312-6.144=0.168$ Mbit/s: 136 kbit/s at the new level plus $4(8)=32$ kbit/s of inherited DS1 framing positions. New-level difference as a fraction of DS2 line rate is $136/6312\approx2.15463\%$.

For DS3,

$$
7(6.312)=44.184\ \mathrm{Mbit/s},\qquad
\Delta R_{\mathrm{DS3}}=44.736-44.184=0.552\ \mathrm{Mbit/s}.
$$

Its 672 DS0-equivalent slots sum to 43.008 Mbit/s, leaving a total hierarchy difference of 1.728 Mbit/s. These differences include framing, control and rate accommodation/justification opportunities in the selected multiplex structures; they are **nominal accounting differences**, not a proof that every such bit is permanently idle. Actual stuffing occupancy depends on tributary clock rates. DS3 is not $44.736/0.064=699$ independently available voice slots: the conventional multiplex tree provides 672, and inherited/new overhead explains the mismatch.

### 17.7 E-Carrier Hierarchy: E0 Through E4

| Level | Nominal rate | Conventional tributaries | E1 groups | Conventional voice channels with 30 per E1 |
|---|---|---|---|---|
| E0 | 0.064 Mbit/s | Base 64 kbit/s channel label | — | 1 if used as voice |
| E1 | 2.048 Mbit/s | 32 octets/frame | 1 | 30 |
| E2 | 8.448 Mbit/s | 4 E1 | 4 | 120 |
| E3 | 34.368 Mbit/s | 4 E2 = 16 E1 | 16 | 480 |
| E4 | 139.264 Mbit/s | 4 E3 = 64 E1 | 64 | 1920 |

These are conventional **voice** capacities with TS0/TS16 reservations at each E1, not line-rate divided by 64 kbit/s. If the E1 clients use different slot/signaling arrangements, their bearer counts differ. PDH rate relationships are standardized rates, not numbers obtained by rounding powers of four; [G.702](https://www.itu.int/rec/T-REC-G.702/en) provides the hierarchy reference.

```mermaid
flowchart LR
    A[E0: 64 kbit per second] --> B[E1: 2.048 Mbit per second, commonly 30 voice channels]
    B -->|4 E1| C[E2: 8.448 Mbit per second, 120 voice channels]
    C -->|4 E2| D[E3: 34.368 Mbit per second, 480 voice channels]
    D -->|4 E3| E[E4: 139.264 Mbit per second, 1920 voice channels]
```

The nominal new-level rate differences follow directly:

$$
\begin{aligned}
\Delta R_{\mathrm{E2}}&=8.448-4(2.048)=0.256\ \mathrm{Mbit/s},\\
\Delta R_{\mathrm{E3}}&=34.368-4(8.448)=0.576\ \mathrm{Mbit/s},\\
\Delta R_{\mathrm{E4}}&=139.264-4(34.368)=1.792\ \mathrm{Mbit/s}.
\end{aligned}
$$

Thus DS2 has a 136 kbit/s new-level difference above four DS1s, while E2 has 256 kbit/s above four E1s. Their corresponding line-rate fractions are approximately 2.15463% and 3.03030%; the interfaces and frames are different, so neither percentage can be copied to another level. [G.742](https://www.itu.int/rec/T-REC-G.742/en) specifically describes positive-justification multiplex equipment at 8.448 Mbit/s.

Inherited overhead matters. Four conventional E1 voice payloads sum to $4(1.920)=7.680$ Mbit/s; E2's difference relative to them is $8.448-7.680=0.768$ Mbit/s. Of that, 0.512 Mbit/s is four E1s' reserved slots and 0.256 Mbit/s is the new-level nominal difference. The E4 conventional voice-slot sum is $1920(64000)=122.880$ Mbit/s; it is not 139.264 Mbit/s of voice samples.

### 17.8 PDH: Nearly Synchronous Clocks and Justification

**Plesiochronous** means nearly synchronous: tributaries have the same nominal rate but their actual clocks can differ slightly. Let nominal rate be $R_0$ bit/s and fractional clock error $\epsilon$ (dimensionless); then $R_{\mathrm{in}}=R_0(1+\epsilon)$. Parts per million are $10^6\epsilon$. An elastic buffer decouples incoming and multiplex clocks. Without rate adjustment,

$$
\frac{dQ}{dt}=R_{\mathrm{in}}-R_{\mathrm{read}},
$$

where $Q$ is buffered bits and $R_{\mathrm{read}}$ is actual data-bit read rate. Faster input fills the buffer; faster readout empties it. A finite FIFO cannot absorb a permanent frequency error forever.

**Example:** an illustrative +20 ppm offset at 2.048 Mbit/s gives $\Delta R=2048000(20\times10^{-6})=40.96$ bit/s. With eight bits of remaining buffer headroom and no rate adjustment, overflow occurs after $8/40.96=0.1953125$ s. A negative mismatch can cause underflow. This is a clock-error illustration, not a specified tolerance for every interface.

With **positive justification**, the aggregate provides enough opportunities to serve tributaries near their highest allowed rates. When a tributary is slower, a designated opportunity can carry a dummy/stuff bit instead of consuming a data bit; justification-control information tells the receiver whether to discard it. More actual data is read when the buffer is fuller, and more stuffing when it is emptier. Stuffing does not mean inserting arbitrary unmarked bits into a client stream. Designs also exist with negative or combined justification, where defined opportunities carry additional client data or padding as indicated.

```mermaid
flowchart LR
    A[Tributary bits at its own recovered clock] --> B[Elastic buffer]
    B --> M[Data or marked justification opportunity]
    Q[Buffer occupancy and multiplex timing] --> J[Justification controller]
    J --> M
    J --> C[Transmit justification-control information]
    M --> S[Aggregate frame]
    C --> S
    S --> D[Receiver: recover control and remove marked stuff]
    D --> T[Tributary bits in original order]
```

```text
Conceptual positive stuffing, not a standards bit pattern:
Client bits:           a  b     c  d
Transport opportunity: a  b  S  c  d
Control marks S as nondata; receiver removes S -> a b c d.
A data-bearing justification opportunity must instead be retained.
```

Multiplexer framing identifies tributaries; their payload and justification controls determine which bits belong to each recovered stream. Timing recovery must smooth resulting jitter rather than assume that irregular transport opportunities are a uniform client clock. Bad clock handling or buffer slips can lose/repeat data; correctly marked justification is intended to preserve it.

Traditional bit-interleaved PDH often requires reversing several levels to reach a low-rate tributary. An E1 embedded inside E4 must first be located through E4→E3→E2→E1 framing and destuffing. The receiver need not decode every voice sample into analog audio, but the hierarchy processing is still required unless equipment provides an integrated equivalent.

```mermaid
flowchart LR
    A[E4 aggregate] --> D4[Demux and destuff E4]
    D4 --> B[Selected E3 tributary]
    B --> D3[Demux and destuff E3]
    D3 --> C[Selected E2 tributary]
    C --> D2[Demux and destuff E2]
    D2 --> E[Selected E1]
    E --> D1[Frame align and select time slot]
    D1 --> O[Desired 64 kbit per second channel]
```

Multiple national rates/structures, limited standardized end-to-end overhead, clock adaptation and cumbersome access motivated more uniform synchronous transport. PDH is not devoid of alarms or management; its capabilities and layering differ from the more integrated SONET/SDH framework.

### 17.9 SONET: STS, OC, Frame Structure, and Pointers

**SONET** is Synchronous Optical Network. **STS-N** denotes the synchronous transport signal/framing level, while **OC-N** denotes the corresponding optical carrier level. OC is not a voice codec, and N is a rate multiplier relative to the base 51.84 Mbit/s signal. The frame is an accounting rectangle serialized row by row, not a two-dimensional optical waveform.

For STS-1, there are nine rows and 90 byte-columns:

$$
L_{\mathrm{STS1}}=9(90)=810\ \mathrm{bytes/frame},\qquad
T_f=125\ \mu\mathrm{s},\quad F_f=8000\ \mathrm{frames/s},
$$

$$
\boxed{R_{\mathrm{STS1}}=810(8)(8000)=51840000\ \mathrm{bit/s}=51.84\ \mathrm{Mbit/s}}.
$$

| STS-1 frame rows | Columns 1–3 | Columns 4–90 | Row width |
|---|---|---|---|
| Rows 1–3 | Section-overhead region | 87 envelope transport positions | 90 bytes |
| Rows 4–9 | Line-overhead region, including pointer-related bytes | 87 envelope transport positions | 90 bytes |
| Total | 27 transport-overhead bytes | 783 positions per frame | 810 bytes |

Within the logical 9×87 **Synchronous Payload Envelope (SPE)**, a nine-byte path-overhead column accompanies the path payload. Pointer information locates the SPE start relative to the transport frame; the SPE can float and straddle consecutive frames. Therefore the table is a transport-position budget, not a claim that its first path-overhead byte always occupies physical column 4 of every frame. [Cisco's SONET framing explanation](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-optical-network-sonet/13567-sonet-tech-tips.html) describes this floating envelope and transport/path overhead distinction.

```text
STS-1 transport frame: 9 rows x 90 columns, one byte per cell
              3 columns                87 columns
Rows 1-3:  [section overhead] [positions transporting the floating SPE]
Rows 4-9:  [line overhead   ] [positions transporting the floating SPE]

Logical SPE (tracked by pointer): 9 rows x 87 columns
           [1 column path overhead][86 columns path-payload capacity]
```

Payload pointers indicate phase/location, rather than requiring every path payload boundary to coincide with every outer frame boundary. Controlled pointer adjustments accommodate small frequency/phase differences between payload and transport timing, with associated justification opportunities. A synchronous network is engineered around timing references, not a world in which every oscillator is numerically identical forever. Excessive adjustments, jitter/wander and timing loops still need management.

Transport overhead supports functions such as framing, performance/error monitoring, maintenance communication and protection coordination. Path overhead follows the end-to-end payload path. A pointer is neither an application packet address nor an FEC decoder.

### 17.10 SONET Capacity Accounting and Optical Rates

Use one byte = eight bits and 8000 frames/s to compute each budget explicitly:

$$
\begin{aligned}
B_{\mathrm{TOH}}&=9(3)=27\ \mathrm{bytes/frame},\\
R_{\mathrm{TOH}}&=27(8)(8000)=1.728\ \mathrm{Mbit/s},\\
B_{\mathrm{SPE}}&=9(87)=783\ \mathrm{bytes/frame},\\
R_{\mathrm{SPE}}&=783(8)(8000)=50.112\ \mathrm{Mbit/s},\\
B_{\mathrm{POH}}&=9(1)=9\ \mathrm{bytes/frame},\\
R_{\mathrm{POH}}&=9(8)(8000)=0.576\ \mathrm{Mbit/s},\\
B_{\mathrm{path}}&=9(86)=774\ \mathrm{bytes/frame},\\
R_{\mathrm{path}}&=774(8)(8000)=49.536\ \mathrm{Mbit/s}.
\end{aligned}
$$

TOH is transport overhead and POH is path overhead. Check both conservation equations: $51.840=1.728+50.112$ and $50.112=0.576+49.536$, all in Mbit/s. The SPE occupies $87/90=96.6667\%$ of line positions, while the nominal post-POH path capacity occupies $86/90=95.5556\%$. **49.536 Mbit/s is still a mapping capacity**, not guaranteed Ethernet/IP/application payload; tributary mapping, fixed stuff, encapsulation and client overhead can consume it. [RFC 4842, Appendix A, Tables 4–5](https://www.rfc-editor.org/rfc/rfc4842.html#appendix-A) distinguishes line, SPE and payload rates.

STS-N keeps the 125 μs frame period and scales to nine rows by $90N$ columns. Consequently $R_N=N(51.84)$ Mbit/s:

| Optical level | Corresponding STS level | Calculation | Nominal line rate |
|---|---|---|---|
| OC-1 | STS-1 | $1(51.84)$ | 51.84 Mbit/s |
| OC-3 | STS-3 | $3(51.84)$ | 155.52 Mbit/s |
| OC-12 | STS-12 | $12(51.84)$ | 622.08 Mbit/s |
| OC-48 | STS-48 | $48(51.84)$ | 2.48832 Gbit/s |
| OC-192 | STS-192 | $192(51.84)$ | 9.95328 Gbit/s |

Channelized STS-3 containing three separate STS-1 SPEs is not identical to a concatenated STS-3c path. The former has three independent POH columns; the latter has one larger concatenated envelope and one POH column. Do not multiply every STS-1 post-POH payload by N and assume all concatenated mappings have that same capacity. [Cisco's channelized/concatenated interface documentation](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-optical-network-sonet/16147-concat-16147.html) explains the structural distinction.

**Worked mapping comparison:** three separate STS-1 paths provide $3(774)=2322$ post-POH bytes/frame, or 148.608 Mbit/s. One STS-3c path provides $2349-9=2340$ bytes/frame, or 149.760 Mbit/s. Both use a 155.52 Mbit/s line. For larger concatenated STS-Nc paths, fixed stuff also matters: at $N=12$, the 1044-column envelope contains one POH column and three fixed-stuff columns, leaving $1040(9)=9360$ payload bytes/frame. Thus the nominal client-mapping capacity is $9360(8)(8000)=599.040$ Mbit/s. These are the budgets in [RFC 4842 Appendix A](https://www.rfc-editor.org/rfc/rfc4842.html#appendix-A), before client encapsulation.

A tributary-mapped STS-1 can reserve further positions inside its 774-byte post-POH region. For example, two fixed-stuff columns in a VT-structured arrangement leave $84(9)=756$ bytes/frame before lower-order overhead. The [Tektronix SONET primer](https://www.tek.com/fr/documents/primer/sonet-telecommunications-standard-primer) illustrates this arrangement. Its 756-byte mapped region and the RFC's 774-byte general post-POH budget use different accounting boundaries; neither is a universal application throughput.

### 17.11 SDH: STM-1, Virtual Containers, and SONET Relationship

**SDH** is Synchronous Digital Hierarchy. Its basic **Synchronous Transport Module level 1 (STM-1)** has nine rows and 270 byte-columns. Keeping the 125 μs period,

$$
L_{\mathrm{STM1}}=9(270)=2430\ \mathrm{bytes/frame},
$$

$$
\boxed{R_{\mathrm{STM1}}=2430(8)(8000)=155520000\ \mathrm{bit/s}=155.52\ \mathrm{Mbit/s}}.
$$

[ITU-T G.707/Y.1322](https://www.itu.int/rec/T-REC-G.707/en) defines SDH network-node structures, containers, multiplexing and pointers. In a common single AU-4/VC-4 arrangement, the layout budget is:

| STM-1 rows | Columns 1–9 | Columns 10–270 | Width |
|---|---|---|---|
| Rows 1–3 | Regenerator-section overhead (RSOH) region | 261 payload transport positions | 270 bytes |
| Row 4 | Administrative-unit pointer region | 261 payload transport positions | 270 bytes |
| Rows 5–9 | Multiplex-section overhead (MSOH) region | 261 payload transport positions | 270 bytes |
| Total | 81 overhead/pointer positions | 2349 payload-region positions | 2430 bytes |

As with SONET, the logical VC can float relative to the outer frame; this is not a fixed physical placement of its path overhead. A VC-4 has 9×261 bytes including its nine-byte path-overhead column. Its rate is $2349(8)(8000)=150.336$ Mbit/s. Removing that POH gives $2340(8)(8000)=149.760$ Mbit/s of C-4 container capacity, before the chosen client mapping. The outer overhead/pointer budget is $81(8)(8000)=5.184$ Mbit/s; $5.184+150.336=155.520$ Mbit/s. Not all overhead-region positions necessarily carry active management information in every configuration.

| SDH level | Frame dimensions | Line-rate multiplication | Nominal line rate | SONET line-rate correspondence |
|---|---|---|---|---|
| STM-1 | 9×270 bytes | $1(155.52)$ Mbit/s | 155.52 Mbit/s | OC-3 / STS-3 |
| STM-4 | 9×1080 bytes | $4(155.52)$ Mbit/s | 622.08 Mbit/s | OC-12 / STS-12 |
| STM-16 | 9×4320 bytes | $16(155.52)$ Mbit/s | 2.48832 Gbit/s | OC-48 / STS-48 |
| STM-64 | 9×17280 bytes | $64(155.52)$ Mbit/s | 9.95328 Gbit/s | OC-192 / STS-192 |

SONET and SDH are closely related transport families with aligned rates at these levels, but naming, lower-order tributary containers and some overhead/mapping conventions differ. An STM-1 is not a 51.84 Mbit/s STS-1, and an equal line rate does not alone establish identical client mapping. Synchronous multiplexing combines aligned structures; AU/TU pointers allow contained payload structures to maintain their phase and accommodate timing differences. Pointer adjustment is structured timing adaptation, not permission to discard arbitrary client bytes.

### 17.12 Add/Drop, Synchronization, Monitoring, and Protection

An **Add-Drop Multiplexer (ADM)** terminates the needed transport layers, locates containers/tributaries and extracts selected paths while passing other traffic onward; local tributaries can be added into assigned capacity. The node need not repeatedly expose every lower hierarchy level just to access one provisioned synchronous tributary as in a traditional PDH multiplex chain. Actual access granularity depends on the ADM and configured mapping; “direct access” does not mean zero processing or no demultiplexing internally.

```mermaid
flowchart LR
    W[Incoming SONET or SDH line] --> A[ADM: frame and pointer processing]
    A --> E[Outgoing line: through traffic plus added paths]
    A --> D[Drop selected provisioned tributary]
    L[Local tributary] --> A
    T[Network timing reference and recovered clocks] --> A
    A --> M[Performance monitoring and protection control]
```

Network synchronization distributes timing from suitable references, with holdover and clock-selection arrangements when references fail. Receivers still recover line timing; elastic stores, payload mappings and pointer processes handle permitted differences. Frequency synchronization is not the same as delivering absolute time-of-day to an application.

| Concern | Traditional PDH | SONET/SDH |
|---|---|---|
| Tributary clocks | Nearly synchronous; justification accommodates differences | Synchronous transport timing plus mapped tributaries and pointers |
| Higher-rate organization | National/branch-specific rates and bit-multiplex structures | Regular 125 μs frames and standardized overhead/container hierarchies |
| Low-rate extraction | Often several framing/destuffing stages | Provisioned container/tributary access via ADMs/cross-connects |
| Maintenance | Available alarms/control depend on each structure | Layered transport/path monitoring and communication overhead |
| Protection | Depends on line/network arrangements | Standardized overhead supports configured protection schemes |
| Payload | Voice/data tributaries under chosen mapping | Mapped circuit/data clients; envelope is not synonymous with application payload |
| Implementation reality | Clock recovery, buffering and fault handling still required | Timing, pointers, mapping and equipment provisioning still required |

Section/line/path (SONET) and regenerator-section/multiplex-section/path (SDH) layers support error monitoring, alarms and fault localization at different scopes. Protection may use spare capacity or alternate paths/rings under specified schemes; do not infer that every optical link is a protected ring or promises a particular restoration time. Fiber is a transmission medium, whereas SONET/SDH define transport structures; [WDM](#147-wdm-optical-wavelengths-frequency-grids-and-capacity) can carry multiple wavelength channels whose clients are themselves transport signals.

### 17.13 Ethernet, IP, OTN, and Historical Versus Current Use

The historical sequence is analog carrier aggregation → PCM/PDH trunks → synchronous SONET/SDH transport, with packet-based and optical transport systems also carrying and interworking with these services. This is an architectural learning sequence, not a universal replacement date or adoption census. Installed legacy circuits, Ethernet services, IP routing and optical transport can coexist; determining current deployment requires operator- and equipment-specific evidence.

Ethernet/IP handle packet/frame delivery and statistical multiplexing rather than reserving every 125 μs voice slot in the same way. SONET/SDH can transport packet clients: [RFC 2615](https://www.rfc-editor.org/rfc/rfc2615.html) specifies PPP over SONET/SDH. Circuit-emulation specifications such as [RFC 4842](https://www.rfc-editor.org/rfc/rfc4842.html) also illustrate carrying synchronous circuit structures across packet networks. Their existence does not imply all networks use those mappings.

**OTN**, the Optical Transport Network, has its own framing, digital wrappers, client mappings, monitoring and FEC structures; [ITU-T G.709](https://www.itu.int/rec/T-REC-G.709/en) defines relevant interfaces. OTN is not simply another name for SONET or WDM. WDM separates optical wavelengths, OTN provides digital transport containers, and Ethernet/IP describe other client/network layers. Packet switching, VoIP/RTP and jitter/latency are developed in [Lesson 1.18](#lesson-118--packet-switching-voip-and-modern-telecommunication-networks); detailed modern optical transport remains pending; no unsupported modern market-share or universal retirement claim is made here.

### 17.14 Executable Python PCM-TDM Demonstration

Run [communication_examples/digital_telephony_tdm_demo.py](communication_examples/digital_telephony_tdm_demo.py) with Python 3.9+:

```bash
python3 communication_examples/digital_telephony_tdm_demo.py
```

The standard-library-only program creates 32 frames of deterministic eight-bit sample **values**, one per channel/slot per 125 μs. They are synthetic PCM-sized bytes, not an implemented G.711 speech encoder. It serializes each 24-byte T1 channel group MSB-first and prefixes one explicit educational framing bit, producing 193 bits/frame. E1 is represented by 32 slots of eight bits, producing 256 bits/frame. TS0 and TS16 receive visibly separate test bytes in the conventional CAS allocation; the other 30 bytes are sample values. The program extracts the original channel/slot bytes and verifies exact equality across serialized frames with a supplied frame boundary.

T1's illustrative alternating framing bits are **not** a valid SF/ESF pattern. E1's test TS0/TS16 bytes are **not** G.704 frame alignment, CRC-4 or CAS sequences. No robbed-bit signaling, frame search, G.711 conversion, AMI/B8ZS/HDB3, physical interface, noisy channel or clock recovery is implemented. Extracting TS16's test byte proves slot indexing; it does not imply that a real CAS TS16 is voice payload. Standards compliance requires all those omitted functions and their specified rules.

Assertions cover byte ranges, exact frame lengths, fixed bit order, supplied-boundary parsing, independent slot extraction and calculated rates/capacities. A negative alignment example shows that a rotated frame boundary can still have a valid bit count while producing wrong channels. No assertion claims that the toy framer detects errors or discovers timing by itself.

### 17.15 Important Formulas and Capacity Checklist

| Formula | Definition / unit |
|---|---|
| $T_s=1/f_s$ | Source sample period in s; $f_s$ samples/s |
| $R_{\mathrm{PCM}}=qf_s$ | Source representation bit/s for $q$ bits/sample |
| $T_f=1/F_f$ | Frame duration in s; $F_f$ frames/s |
| $L_f=N_cq+H$ | Bits/frame for source-word channels plus extra framing positions |
| $R_{\mathrm{line}}=L_fF_f$ | Line bit/s before any separately specified expansion |
| $R_{\mathrm{slots}}=N_cqF_f$ | Nominal slot-bit sum, not always all client bits |
| $\Delta R=R_{\mathrm{higher}}-mR_{\mathrm{tributary}}$ | New-level nominal difference for $m$ equal-rate tributaries |
| $R_{\mathrm{in}}=R_0(1+\epsilon)$ | Clock offset model; ppm = $10^6\epsilon$ |
| $dQ/dt=R_{\mathrm{in}}-R_{\mathrm{read}}$ | Buffer fill-rate difference, bits/s |
| $t_{\mathrm{margin}}=B_{\mathrm{margin}}/\lvert\Delta R\rvert$ | Time to use a specified buffer margin without adjustment |
| $R=\text{rows}\times\text{byte columns}\times8\times F_f$ | Frame-region rate in bit/s |
| $R_{\mathrm{STS-N}}=N(51.84)$ Mbit/s | SONET line rate for multiplier N |
| $R_{\mathrm{STM-N}}=N(155.52)$ Mbit/s | SDH line rate at the listed STM multipliers |

Capacity checklist: identify the frame and period; count line positions; remove the correct transport/path overhead; include inherited hierarchy overhead and justification; identify the actual client mapping and signaling reservation; only then state useful throughput. A scalar nominal rate is insufficient to identify all channel functions.

### 17.16 Examination Questions with Worked Answers

1. **Why replace analog amplifier chains with digital regeneration?** Correct symbol decisions permit restoring pulses/timing instead of repeatedly amplifying waveform noise. Source quantization and incorrectly decided bits remain; regeneration is not perfect error correction.
2. **Derive a DS0-rate stream.** $f_s=8000$ samples/s gives $T_s=125$ μs; eight bits/sample gives $R=8(8000)=64000$ bit/s. G.711 mapping and line coding are separate specifications.
3. **Why is 8 kHz compatible with a 3.4 kHz voice band?** Nyquist frequency is 4 kHz, above 3.4 kHz, leaving a 600 Hz transition interval in the simple low-pass picture. This does not eliminate the need for anti-alias filtering.
4. **Find T1 frame size, rate and nominal slot sum.** $24(8)+1=193$ bits; $193(8000)=1.544$ Mbit/s. Slots sum to 1.536 Mbit/s; framing positions total 8 kbit/s. Robbed-bit signaling can reduce transparent data inside the slots.
5. **Find E1 slot duration and line rate.** $125/32=3.90625$ μs per slot; $32(8)(8000)=2.048$ Mbit/s. A bit lasts 0.48828125 μs.
6. **How much conventional CAS E1 voice capacity remains?** TS0 and TS16 leave 30 slots; $30(64000)=1.920$ Mbit/s. Reserved-position rate is 128 kbit/s, or 6.25% of line bits.
7. **Can a framed E1 carry 31 data slots?** Yes under a configuration reserving only TS0 among these slots and not using TS16 for CAS/another signaling role: $31(64)=1984$ kbit/s. It is not automatic for every non-CAS circuit.
8. **Derive DS2's two different overhead comparisons.** Four DS1s sum to $4(1544)=6176$ kbit/s, leaving $6312-6176=136$ kbit/s new-level difference. Its 96 nominal DS0 slots sum to 6144 kbit/s, leaving 168 kbit/s including inherited DS1 framing.
9. **Compare E2 to DS2.** E2 uses four 2048 kbit/s tributaries: $8448-8192=256$ kbit/s. DS2 uses four 1544 kbit/s tributaries and a 136 kbit/s difference. Different structures mean different overhead budgets.
10. **Find DS3 channel count and new-level difference.** $7(4)(24)=672$ DS0-equivalent slots; $44736-7(6312)=552$ kbit/s. Dividing line rate by 64 gives 699, which incorrectly treats overhead as channels.
11. **Find conventional E4 voice capacity.** $4^3=64$ E1 groups, each with 30 voice slots, give 1920 channels and $1920(64)=122880$ kbit/s voice-slot sum. E4 line rate remains 139264 kbit/s.
12. **Calculate a PDH buffer problem.** +20 ppm at 2.048 Mbit/s is +40.96 bit/s. Without adjustment, eight bits of free headroom last $8/40.96=0.1953125$ s. Positive stuffing should decrease as the source needs more real data opportunities, not increase unmarked junk in the client stream.
13. **Why might E4 extraction need several stages?** Locate and destuff the chosen E3, then E2, then E1, then its slot. Higher-rate PDH framing does not generally make all base channels directly byte-addressable.
14. **Derive STS-1 line rate.** $9(90)=810$ bytes/frame; at 8000 frames/s and eight bits/byte, $810(8)(8000)=51.84$ Mbit/s.
15. **Distinguish STS-1 line, SPE and post-POH capacities.** Line: 810 bytes/frame = 51.840 Mbit/s. SPE: 783 bytes/frame = 50.112 Mbit/s. Subtract nine POH bytes: 774 bytes/frame = 49.536 Mbit/s before client-mapping overhead.
16. **Find OC-48 and STM-16 rates.** $48(51.84)=2488.32$ Mbit/s; $16(155.52)=2488.32$ Mbit/s. Both are 2.48832 Gbit/s line rates, not equal guarantees of client payload.
17. **Derive STM-1 and its VC-4 budget.** $9(270)(8)(8000)=155.520$ Mbit/s. A 9×261 VC-4 region gives 150.336 Mbit/s; its nine-byte POH leaves 149.760 Mbit/s C-4 capacity before mapping.
18. **Do pointers make SONET/SDH plesiochronous PDH again?** No. The outer network uses synchronous transport structures/timing; pointers handle payload phase and permitted timing differences within that framework. Synchronous does not mean all independent clocks have exactly zero offset.
19. **Why is an ADM useful?** It can identify and add/drop provisioned synchronous containers while passing through other paths, avoiding the operational need for a traditional multistage PDH demultiplex chain just to reach one tributary. Equipment granularity and configuration still constrain access.
20. **Does the Python round trip demonstrate a standards-compliant link?** No. It verifies byte/bit ordering, frame lengths, known-boundary extraction and rate calculations. It omits real framing patterns, signaling, companding and physical timing/line coding.

### 17.17 Misconceptions and Concise Revision

| Misconception | Correction |
|---|---|
| Eight arbitrary bits per sample imply G.711 compliance | Exact A-law/μ-law mapping and code conventions are required |
| A framing bit can be fixed forever | Frame/multiframe sequences provide alignment and other overhead functions |
| Every T1 slot bit is unrestricted user data | Robbed-bit signaling uses selected in-slot positions in applicable formats |
| E1 always means 32 voice channels or always exactly 30 | Slot roles depend on framing/signaling configuration |
| Every higher-level rate equals a pure tributary-rate sum | Framing, control and justification add rate and inherited overhead remains |
| DS3 contains 699 voice slots because of a rate division | The conventional hierarchy contains 672 DS0-equivalent slots |
| Stuff bits are arbitrary undetectable errors | Specified control identifies designated justification opportunities |
| Synchronous networks never need timing adjustment | Pointers, elastic stores and timing discipline handle permitted differences |
| The SPE is identical to application payload | SPE includes POH; mapping/client overhead can further reduce usable throughput |
| OC-3 is an STS-1 optical signal | OC-3 corresponds to the STS-3 line rate, three times STS-1 |
| SONET, SDH, WDM, Ethernet and OTN are synonyms | They describe related but distinct transport, wavelength and client/network functions |
| These historical hierarchies prove today's deployment mix | Current deployments require current operator/equipment evidence |

**Revision:** start at one voice sample every 125 μs. Eight-bit G.711 gives a DS0-rate 64 kbit/s stream. TDM combines 24 slots plus a framing position into DS1/T1, or 32 octets into E1 with configuration-dependent slot reservations. PDH builds higher aggregates while accommodating nearly equal clocks through buffering and marked justification; nominal line-rate differences must be separated from transparent payload. SONET/SDH introduce regular 125 μs byte-framed transport, layered overhead, pointers and practical add/drop structures. STS-1 is 51.84 Mbit/s with a 50.112 Mbit/s SPE and 49.536 Mbit/s post-POH capacity; STM-1 is 155.52 Mbit/s with a common VC-4 mapping budget that still includes path overhead. Transport rate and client throughput must be stated at their actual layers. Ethernet/IP and OTN extend the broader network picture without erasing the need to understand timing, mapping and overhead.

### 17.18 Standards Verification Guide

Use the reference that governs the layer being checked. A nominal rate calculation verifies arithmetic; it does not establish protocol or physical-interface conformance.

| Reference | Details checked and scope |
|---|---|
| [ITU-T G.704 (10/1998), full text](https://www.itu.int/rec/dologin_pub.asp?id=T-REC-G.704-199810-I!!PDF-E&lang=e&type=items) | Sections 2.1.1 and 2.3.1: 193-bit and 256-bit frames, both at 8000 frames/s. Section 5.1.2: conditional TS16 bearer use; section 5.1.3.2: 16-frame CAS multiframe. These clause identifiers refer specifically to this edition. |
| [ITU-T G.703](https://www.itu.int/rec/T-REC-G.703/en) | Physical/electrical hierarchical interfaces; distinct from G.704 frame allocation. No waveform mask or electrical tolerance is tested by this lesson. |
| [ITU-T G.702](https://www.itu.int/rec/T-REC-G.702/en) and [G.742](https://www.itu.int/rec/T-REC-G.742/en) | Hierarchy-rate reference and the specific 8.448 Mbit/s positive-justification equipment context. Rate differences here are nominal accounting, not a complete multiplex specification. |
| [Tektronix SONET Telecommunications Standard Primer](https://www.tek.com/fr/documents/primer/sonet-telecommunications-standard-primer) | STS-1 dimensions, transport/path overhead, floating SPE and pointers; mapped payload regions must retain their stated assumptions. |
| [RFC 4842 Appendix A](https://www.rfc-editor.org/rfc/rfc4842.html#appendix-A) | Tables 4–5 distinguish line, envelope and payload rates; accompanying text accounts for concatenated-path fixed stuff. |
| [ITU-T G.707/Y.1322](https://www.itu.int/rec/T-REC-G.707/en) | SDH network-node interface reference for containers, multiplex structures and pointers; equal SONET/SDH line rates alone do not specify a mapping. |

## Lesson 1.18 — Packet Switching, VoIP and Modern Telecommunication Networks

[Lesson 1.17](#lesson-117--digital-telephony-and-transmission-hierarchies) carried sample streams through periodic transport slots. This lesson follows the same voice samples through packets, shared links and playback deadlines. Read [PCM](#chapter-6--pcm-and-digital-telephony), [DS0](#172-ds0-speech-sampling-companding-and-64-kbits), [TDM](#144-synchronous-tdm-slots-frames-and-alignment), [channel coding](#lesson-113--error-detection-and-error-correction) and [digital modulation](#lesson-112--digital-modulation) for the corresponding source, sharing, error-control and physical-signal foundations.

Rates use decimal bit/s; one byte is eight bits. Numerical examples assume continuous one-way mono audio unless stated otherwise. Packet budgets are ideal calculations; the Python arrivals are synthetic, not measured network performance. A media codec, a transport protocol and an RF modulation are separate design choices.

### 18.1 Circuit Switching: Reserving a Conversation's Resources

A circuit-switched network establishes an allocation through switches before conversation and releases it afterward. Early exchanges switched analog paths. A digital exchange can instead connect one recurring DS0-rate time slot to another. A circuit is therefore a reserved logical service, not necessarily a private physical wire. In a conventional PCM/TDM trunk, the assigned slot recurs even during silence.

```mermaid
flowchart LR
    A[Caller PCM samples] --> X[Exchange A: reserved time slot]
    X --> T[TDM trunk: allocation repeats each frame]
    T --> Y[Exchange B: reserved time slot]
    Y --> B[Called party]
    C[Call control: establish and release circuit] -.-> X
    C -.-> Y
```

One 64 kbit/s allocation supplies $64000(0.020)=1280$ bits during 20 ms, whether those bits represent speech or silence. Reserved service simplifies capacity planning, timing and admission decisions; after admission it avoids per-packet competition at that circuit layer. It still has propagation, switching and processing delay, failures and finite call capacity. If all suitable circuits are busy, a new call may be blocked. Predictable allocation is not infinite capacity or perfect reliability.

Advantages include regular service, simple steady-stream delivery and controlled resource use. Disadvantages include idle reservations, setup work, coarse allocation granularity and inefficient sharing of bursty computer data. Silence suppression can save capacity in a packet design only if the associated service and network actually release or reuse those transmission opportunities.

### 18.2 Packet Switching, Routers, Queues and Congestion

A packet combines a bounded data portion (**payload**) with control information (**headers**, and sometimes trailers). Addresses and protocol identifiers let shared equipment distinguish destinations and services. A link can send Alice's voice packet, then a sensor report, then a web-data packet. This statistical sharing uses capacity when traffic exists; packets from different flows can contend at the same output.

```mermaid
flowchart LR
    V[Voice packets] --> R1[Router A]
    I[IoT packets] --> R1
    W[Web packets] --> R1
    R1 --> Q[Shared output queue and serial link]
    Q --> R2[Router B]
    R2 --> D[Destination networks]
```

Routing protocols and configuration populate forwarding information; forwarding applies that information to each received packet. An ordinary IP lookup uses the destination prefix, commonly longest-prefix matching, to select a next hop and egress interface. It need not determine an entire new end-to-end route for each packet. Policies and implementations can add other processing.

```mermaid
flowchart LR
    A[Receive link frame] --> B[Validate and remove link encapsulation]
    B --> C[Inspect IP header and destination]
    C --> D[Forwarding-table lookup and next-hop selection]
    D --> E[TTL or hop-limit handling and egress policy]
    E --> F[Output queue]
    F --> G[New link encapsulation and transmission]
    D --> H[No usable route: discard or applicable error handling]
```

In **store-and-forward**, a node receives the complete relevant forwarding unit before transmitting it onward. Some switches use cut-through instead; the delay examples below explicitly assume store-and-forward. At an output, a packet waits if the serializer is busy. A queue absorbs bursts, but finite buffers eventually drop packets if arrivals exceed available service. Congestion is resource overload, not synonymous with a damaged cable. Link errors, policy drops and expired hop counts can also cause loss.

```mermaid
flowchart LR
    A[Burst of arriving packets] --> Q[Finite output queue]
    Q --> S[Serializer: one packet at a time]
    S --> L[Link of rate R]
    Q --> D[Drop when admission or buffer policy rejects packet]
```

Let $\lambda$ be mean packets/s, $E[L]$ mean packet length in bits at the counted layer and $R$ link bit/s. The mean offered load ratio is $\rho=\lambda E[L]/R$. With suitable stationary assumptions, $\rho<1$ is necessary for a stable ordinary single-server queue, but gives no guarantee about a particular burst's delay or loss. At 50 packets/s and 1600 bits/packet, offered load is 80000 bit/s; on a 1 Mbit/s ideal server, $\rho=0.08$. Cross traffic and lower-layer overhead must be included for actual utilization. See [statistical multiplexing](#146-statistical-multiplexing-traffic-buffers-and-congestion) for a separate burst/backlog example.

| Property | Circuit switching | Packet switching |
|---|---|---|
| Resource allocation | Reserved path/channel allocation after setup | Capacity shared by transmitted packets; reservations can be added |
| Silence/bursts | Fixed allocation may remain idle | Other traffic can use unused transmission opportunities |
| Identification | Established circuit or recurring slot | Headers identify destinations and protocol context |
| Overload behavior | Often call blocking at admission | Queues, marking, drops and rate adaptation |
| Timing | Predictable allocated service; delays still exist | Variable queueing and possible reordering |
| Typical engineering task | Circuit admission and trunk sizing | Congestion control, queue management and deadline handling |

### 18.3 Internet Layers and Encapsulation

This is a five-layer teaching model; the Internet application layer includes functions that some other models separate into presentation/session layers. RTP normally sits above UDP even though its name includes “Transport Protocol.” SIP and RTP provide different application-level functions.

| Layer | Responsibility | Examples / transmitted unit |
|---|---|---|
| Application | Meaning, representation, session/media behavior | SIP signaling; RTP media; RTCP reports; encoded speech |
| Transport | Endpoint process communication and protocol-specific delivery behavior | UDP datagrams; TCP byte streams carried in segments |
| Network | Addressing and forwarding across networks | IPv4 or IPv6 packets |
| Data link | Delivery over a link and link-local framing/error detection | Ethernet frames, radio link protocols |
| Physical | Send and detect symbols through the medium | Electrical/optical/radio signals, modulation and coding |

```mermaid
flowchart TB
    A[Application: SIP or RTP and RTCP] --> T[Transport: UDP or TCP as selected]
    T --> N[Network: IP addressing and forwarding]
    N --> L[Data link: Ethernet or radio framing]
    L --> P[Physical: symbols over copper fiber or radio]
```

```mermaid
flowchart LR
    A[Encoded audio bytes] --> B[RTP header plus media]
    B --> C[UDP header plus RTP packet]
    C --> D[IP header plus UDP datagram]
    D --> E[Ethernet header plus IP packet plus FCS]
    E --> F[Physical transmission]
    F --> G[Receiver: validate link and remove framing]
    G --> H[IP then UDP delivery]
    H --> I[RTP parsing and media decoding]
```

For the untagged Ethernet II example, 14 header bytes comprise destination MAC (6), source MAC (6) and EtherType (2); FCS adds four bytes. An IPv4 header has a 20-byte minimum before options ([RFC 791](https://www.rfc-editor.org/rfc/rfc791.html)). The IP destination refers to the network endpoint; a UDP port identifies a transport endpoint; a link MAC address normally identifies the next link destination. At a router the Ethernet encapsulation changes; IP hop fields also change. Do not assume an end-to-end packet retains its original Ethernet frame. IPv6, tunnels and security alter the byte budget.

### 18.4 TCP: Reliable Ordered Bytes and Their Timing Cost

TCP presents a connection-oriented, reliable, ordered **byte stream**, not preserved application message boundaries. Sequence numbers identify positions in that stream; acknowledgments report received progress. Loss recovery uses retransmission. Checksums detect corruption. Reliability is subject to connection failure and finite timeout: TCP cannot guarantee eventual delivery through a permanently failed network. [RFC 9293](https://www.rfc-editor.org/rfc/rfc9293.html) is the base TCP specification.

For a simplified stream with first byte numbered 1000, a 100-byte segment covers 1000–1099 and the next expected byte is 1100. If bytes 1100–1199 are missing while 1200–1299 arrive, a receiver may retain the later data, but cannot deliver it past the gap as part of the ordered stream. This waiting is **head-of-line blocking**. ACK loss and retransmission do not mean the application should receive duplicate bytes.

**Flow control** uses receiver-advertised capacity to avoid overwhelming the receiving endpoint. **Congestion control** regulates traffic in response to network conditions; it protects shared paths, not just one receiver. A conceptual flight-size limit is $W_{\mathrm{flight}}\leq\min(W_{\mathrm{receiver}},W_{\mathrm{congestion}})$, all quantities in bytes. A rough window-limited throughput scale is $W/\mathrm{RTT}$ bytes/s, where RTT is round-trip time in seconds; it is not a universal congestion-control formula.

TCP is useful for documents, configuration and application data that must arrive intact and in order. Retransmission and ordered delivery can add variable latency beyond an interactive media deadline. TCP can carry real-time application traffic, but the application must understand that tradeoff; “TCP cannot carry voice” is false.

### 18.5 UDP and Reliable Protocols Built Above It

UDP preserves datagram boundaries and provides source/destination port fields, a length and a checksum. Each field occupies 16 bits, giving an eight-byte header. The length covers header plus data. UDP itself supplies no acknowledgment, retransmission or ordered-delivery mechanism; a sent datagram may be lost, duplicated or reordered. The checksum detects errors rather than correcting them; its requirements differ between IP versions. See [RFC 768](https://www.rfc-editor.org/rfc/rfc768.html).

| UDP field | Bytes | Purpose |
|---|---|---|
| Source port | 2 | Sending transport endpoint; usage depends on application |
| Destination port | 2 | Receiving transport endpoint |
| Length | 2 | UDP header plus UDP data length in bytes |
| Checksum | 2 | Integrity check including an IP pseudo-header |

Avoiding built-in ordered retransmission lets a real-time receiver act on available media without waiting for an obsolete packet. The application still needs pacing, congestion response and whatever recovery its requirements demand. UDP is not inherently fast, congestion-proof or a guaranteed low-delay service. [QUIC, RFC 9000](https://www.rfc-editor.org/rfc/rfc9000.html), uses UDP to provide a secure transport with reliable streams, flow control and loss recovery: choosing UDP underneath does not prevent reliability above it.

| Feature | TCP | UDP |
|---|---|---|
| Service abstraction | Ordered byte stream | Individual datagrams |
| Loss/order recovery | Built into TCP | Added by application/protocol if required |
| Addressing | Ports and connection context | Ports and IP endpoint context |
| Message boundaries | Application must provide framing | Datagram boundaries retained |
| Flow/congestion handling | Transport mechanisms | No inherent UDP mechanisms; higher protocol must provide suitable behavior |
| Common use | Reliable transfer and control streams | Media, queries, telemetry and transports such as QUIC |
| Deadline tradeoff | Ordered recovery may delay newer bytes | Receiver can discard stale data; delivery is not assured |

### 18.6 VoIP: From Microphone to Loudspeaker

**Voice over Internet Protocol** represents voice as encoded media carried through IP networks. An ADC captures filtered voice into samples; a codec maps those samples into speech data. G.711 uses A-law/μ-law PCM codewords, while predictive/perceptual codecs use other representations. A packetizer accumulates a selected interval of encoded speech before sending it. Sample rate, codec rate and packet rate are three different quantities.

```mermaid
flowchart LR
    M[Microphone and analog conditioning] --> A[Anti-alias filter and ADC]
    A --> C[Speech codec: PCM or compressed representation]
    C --> P[Accumulate packetization interval]
    P --> R[RTP and UDP/IP encapsulation]
    R --> N[Link framing and network transmission]
```

```mermaid
flowchart LR
    N[Received IP and UDP data] --> R[RTP validation and stream identification]
    R --> J[Reorder and jitter buffer]
    J --> C[Decode available speech or conceal missing interval]
    C --> S[Sample-rate and playout-clock handling]
    S --> D[DAC and reconstruction filter]
    D --> L[Loudspeaker]
```

Unlike the [DS0/TDM arrangement](#173-frame-mathematics-and-pcm-tdm-multiplexing), the network does not automatically deliver one voice byte at a regular 125 μs endpoint cadence. The receiver reconstructs that sample timeline from timing information and buffered media. Real implementations also manage echo, acoustic noise, gain, clock mismatch and security; those functions are distinct from IP forwarding.

### 18.7 G.711 Packetization and Layer-by-Layer Rate Accounting

Let $f_s$ be samples/s, $q$ bits/sample, $T_p$ packetization interval in seconds, $N_s$ samples/packet, $P$ payload bytes/packet and $\lambda_p$ packets/s. For continuous mono G.711 with one eight-bit codeword per sample,

$$
R_c=qf_s=8(8000)=64000\ \mathrm{bit/s},\qquad
N_s=f_sT_p,\qquad P=\frac{qf_sT_p}{8},\qquad \lambda_p=\frac1{T_p}.
$$

Thus at $T_p=0.020$ s, $N_s=8000(0.020)=160$ samples and $P=160$ bytes. There are $1/0.020=50$ packets/s; $160(8)(50)=64000$ payload bit/s. The payload represents 20 ms of speech, not 20 ms of link serialization time. [RFC 3551](https://www.rfc-editor.org/rfc/rfc3551.html) specifies the PCMA/PCMU RTP representations and their 8 kHz mono static-profile mappings; μ-law/A-law changes codewords, not this rate arithmetic.

Use a minimum 12-byte RTP header, eight-byte UDP header and 20-byte IPv4 header: $H=40$ bytes/packet. No RTP extensions, CSRC list, padding, IP options, fragmentation or header compression are assumed. These base headers are specified by [RFC 3550](https://www.rfc-editor.org/rfc/rfc3550.html), [RFC 768](https://www.rfc-editor.org/rfc/rfc768.html) and [RFC 791](https://www.rfc-editor.org/rfc/rfc791.html). Then

$$
R_{\mathrm{IP}}=8(P+H)\lambda_p
=8(160+40)(50)=80000\ \mathrm{bit/s}.
$$

This is 80 kbit/s counting complete IPv4 packet bytes; RTP/UDP/IPv4 headers contribute $40(8)(50)=16000$ bit/s. Payload efficiency at this boundary is $160/200=80\%$.

For untagged Ethernet II, these 200-byte IP packets exceed the minimum data field, so no Ethernet padding is needed. Counting the 14-byte MAC header and four-byte FCS gives

$$
L_{\mathrm{frame}}=14+200+4=218\ \mathrm{bytes},\qquad
R_{\mathrm{frame}}=218(8)(50)=87200\ \mathrm{bit/s}.
$$

**87.2 kbit/s is an Ethernet frame-byte rate**, excluding the eight-byte preamble/SFD and 12-byte-time inter-frame gap (IFG). The corresponding isolated-stream occupancy accounting is

$$
R_{\mathrm{occupancy}}=(218+8+12)(8)(50)=95200\ \mathrm{bit/s}.
$$

The gap is idle time, not 12 extra data bytes inside the frame. These conventions agree with the frame-byte example in [Cisco's voice bandwidth calculations](https://www.cisco.com/c/en/us/support/docs/voice/voice-quality/7934-bwidth-consume.html). PHY-specific encoding/FEC, VLAN tags, security, tunnels, RTCP, call signaling, retransmission and other traffic are excluded. A VLAN tag adds four frame bytes; at 50 packets/s that is 1.6 kbit/s more. These are not generic Wi-Fi or cellular airtime rates. A symmetric bidirectional call has two streams; add their loads where they share capacity, while sizing separate full-duplex directions separately.

| Packetization interval | Payload bytes | Packets/s | Codec payload kbit/s | IPv4 packet kbit/s | Ethernet frame kbit/s | With preamble/IFG kbit/s |
|---|---|---|---|---|---|---|
| 10 ms | 80 | 100 | 64 | 96 | 110.4 | 126.4 |
| 20 ms | 160 | 50 | 64 | 80 | 87.2 | 95.2 |
| 40 ms | 320 | 25 | 64 | 72 | 75.6 | 79.6 |

Each row follows $R=8(P+\text{counted overhead})/T_p$. Longer intervals amortize headers but delay the earliest samples longer and expose more speech to each packet loss. Shorter intervals need more packets, headers and processing. At 40 ms, a single lost packet erases twice the media duration of a 20 ms packet, even though the loss count is one in both cases. Actual codec frame-size and packetization constraints must be respected.

### 18.8 Latency: Serialization, Distance and End-to-End Budgets

Serialization sends $R$ bits each second. Sending $L$ bits therefore takes a duration $D_{\mathrm{tx}}$ satisfying $RD_{\mathrm{tx}}=L$, hence

$$
\boxed{D_{\mathrm{tx}}=L/R}.
$$

Here $L$ is the counted unit length in bits, $R$ the corresponding bit/s service rate and $D_{\mathrm{tx}}$ seconds. For a 200-byte packet on an ideal 1 Mbit/s link,

$$
L=200(8)=1600\ \mathrm{bits},\qquad D_{\mathrm{tx}}=1600/10^6=0.0016\ \mathrm{s}=1.6\ \mathrm{ms}.
$$

This example omits lower-layer overhead deliberately. Serializing its 218-byte Ethernet frame at that nominal bit rate would take 1.744 ms instead. Do not silently mix packet length at one layer with a service rate defined at another.

A signal travels distance $d$ meters at propagation speed $v$ meters/s. Since $vD_{\mathrm{prop}}=d$,

$$
\boxed{D_{\mathrm{prop}}=d/v}.
$$

For 100 km of cable and an **assumed** $v=2\times10^8$ m/s, $D_{\mathrm{prop}}=100000/(2\times10^8)=0.0005$ s = 0.5 ms one way. Actual cable route and velocity depend on medium. Increasing link bit rate reduces serialization, not distance-dependent propagation.

| Component | Physical meaning | Budget convention |
|---|---|---|
| Packetization | Wait to collect encoded media | Earliest sample waits about $T_p$; uniform sample average about $T_p/2$ |
| Processing | Encode, inspect, forward, decode | Include codec lookahead and relevant endpoint/router work |
| Queueing | Wait for competing service | Traffic- and scheduler-dependent, often variable |
| Transmission | Put the counted bits on each link | $L_h/R_h$ on hop $h$ |
| Propagation | Travel between nodes | $d_h/v_h$ on hop $h$ |
| Playout buffering | Hold media for regular playback | Deadline policy; actual packet residence varies |

For a simplified store-and-forward path with $K$ links,

$$
D_{\mathrm{oneway}}\approx D_{\mathrm{packetize}}+D_{\mathrm{process}}
+\sum_{h=1}^{K}\left(D_{q,h}+\frac{L_h}{R_h}+\frac{d_h}{v_h}\right)
+D_{\mathrm{playout}}.
$$

$D_{q,h}$ is queue wait in seconds; $L_h,R_h,d_h,v_h$ refer to that hop. Additional codec algorithmic delays must be included in processing or separately, once. **Complete budget example:** earliest-sample packetization 20 ms, total processing 3 ms, two 200-byte serializations at 1 Mbit/s (3.2 ms total), total queueing 4 ms, total 100 km propagation (0.5 ms), and fixed post-network waiting 60 ms give $20+3+3.2+4+0.5+60=90.7$ ms. Average packetization under the stated uniform-sample model gives 80.7 ms. These are illustrative one-way calculations, not measured or guaranteed call latency. Three store-and-forward links at the same rate would require three serializations for one packet; steady-state pipelining of many packets does not remove a given packet's hop delays.

### 18.9 RTP, RTCP and Media Timing

The basic RTP header has a 16-bit sequence number, 32-bit timestamp, seven-bit payload type and 32-bit SSRC within its minimum 12 bytes. Sequence numbers advance per packet; timestamps identify media sampling instants in the selected payload's clock units. SSRC distinguishes synchronization sources; payload type selects a negotiated/profile-defined format. RTP alone guarantees neither delivery nor timely playback. RTCP reports reception statistics, including loss and an interarrival-jitter estimate, and supports timing/quality monitoring. These mechanisms are specified in [RFC 3550](https://www.rfc-editor.org/rfc/rfc3550.html).

```mermaid
flowchart LR
    A[Incoming RTP media] --> V[Validate header and identify SSRC and payload type]
    V --> S[Track sequence: duplicates gaps and reordering]
    S --> T[Map media timestamps to playout timeline]
    T --> B[Buffer until deadline]
    B --> P[Decode or conceal missing media]
    S --> R[RTCP reception statistics]
```

For the mono G.711 example, 20 ms spans $8000(0.020)=160$ timestamp ticks. If packet sequence values are 100, 101, 102, readable illustrative timestamps could be 10000, 10160, 10320. Real initial values need not be zero and counters wrap. A sequence gap suggests missing or reordered packets; only a deadline or a suitable waiting policy distinguishes currently absent from unusably late media. A timestamp is not generally an absolute wall-clock time; RTCP sender reports can relate media time to a reference clock. PCMU and PCMA use an 8 kHz clock under the [RFC 3551 audio/video profile](https://www.rfc-editor.org/rfc/rfc3551.html). Do not infer every codec's RTP clock rate directly from its ADC sample rate.

Let $A_i$ be local arrival time converted to RTP clock ticks and $S_i$ the packet's RTP timestamp. The arrival-order transit difference is $\delta_i=(A_i-A_{i-1})-(S_i-S_{i-1})$. The reported estimator updates as

$$
J_i=J_{i-1}+\frac{|\delta_i|-J_{i-1}}{16}.
$$

$J_i$ and $\delta_i$ are in timestamp ticks, not automatically milliseconds. Divide by the media clock ticks/s to get seconds. This smoothing rule is from [RFC 3550 section 6.4.1](https://www.rfc-editor.org/rfc/rfc3550.html#section-6.4.1). It is neither maximum delay nor a jitter-buffer sizing guarantee. For 20 ms timestamp spacing, arrival spacing 25 ms at an 8 kHz clock gives $\delta=200-160=40$ ticks; starting at zero gives $J=40/16=2.5$ ticks = 0.3125 ms. Loss reports do not directly measure perceived speech quality, and RTCP does not reserve bandwidth or recover every missing packet.

### 18.10 SIP: Setting Up a Session, Not Carrying Its Speech

SIP is a session-signaling protocol. In a basic successful call, INVITE proposes a session, 180 Ringing indicates alerting, 200 OK accepts the INVITE and ACK completes that exchange. BYE terminates an established dialog and receives a 200 OK. SDP bodies commonly describe media parameters. Proxies and other intermediaries can participate; media may take a different path. This simplified sequence follows [RFC 3261](https://www.rfc-editor.org/rfc/rfc3261.html); it omits authentication, provisional variants, retransmissions and failures.

```mermaid
sequenceDiagram
    participant A as Caller
    participant S as SIP service or proxies
    participant B as Callee
    A->>S: INVITE with session description
    S->>B: INVITE
    B-->>S: 180 Ringing
    S-->>A: 180 Ringing
    B-->>S: 200 OK for INVITE
    S-->>A: 200 OK for INVITE
    A->>S: ACK
    S->>B: ACK
    A->>B: RTP media on negotiated path
    B->>A: RTP media on negotiated path
    A->>S: BYE
    S->>B: BYE
    B-->>S: 200 OK for BYE
    S-->>A: 200 OK for BYE
```

The diagram's media arrows are logical; relays or gateways may carry them. SIP does not transport the ordinary voice samples in this example. There is no ACK transaction for the successful BYE response. SIP is used in many telephony systems, but internet calling applications may use other signaling protocols; VoIP does not imply universal SIP adoption.

| Protocol | Main task | Example information | Does not itself provide |
|---|---|---|---|
| SIP | Session establishment/change/termination | INVITE, responses, ACK, BYE; media description context | Continuous voice sample transport |
| RTP | Media identification and timeline | Sequence, timestamp, payload type, SSRC, encoded media | Guaranteed loss-free or deadline delivery |
| RTCP | Reception/timing feedback and monitoring | Loss, jitter, sender/receiver reports | QoS reservation or speech decoding |

### 18.11 Jitter Buffers: Trading Waiting Time for Continuity

**Packet delay variation** means successive packets experience different network delays. Constant long propagation delay has high latency but can have zero delay variation. Different arrival intervals do not necessarily imply different source sampling intervals: RTP timestamps preserve the media timeline. A jitter buffer reorders available packets and releases their media at scheduled times.

```mermaid
flowchart LR
    I[Irregular and reordered arrivals] --> B[Timestamp-indexed jitter buffer]
    B --> D[Scheduled playout deadline]
    D --> A[Available packet: decode]
    D --> M[Absent packet: conceal interval]
    L[Late packet after deadline] --> X[Discard stale media]
```

A **fixed** buffer uses a chosen target wait; an **adaptive** buffer changes its target based on observed arrivals and implementation policy. Increasing the target reduces some late discards but raises latency. Changing the target smoothly may require time scaling or sample adjustments; it is not enough simply to change a number without affecting audio. Neither design fixes permanent loss. Long-running audio also needs clock-drift handling.

**Conceptual 60 ms buffer:** emit a 20 ms packet at $t_i=20i$ ms, with RTP timestamp $S_i=160i$. Prescribe the following arrivals after emission; packet 4 is deliberately lost. Let the first arrival be $a_0=30$ ms and choose target $B=60$ ms. Define playout deadlines by

$$
p_i=a_0+B+1000\frac{S_i-S_0}{8000}=90+20i\quad\mathrm{ms}.
$$

This model assumes a known initial media index, correct clock-rate relation and no drift. It accepts arrival exactly at deadline. The 60 ms is an **initial target wait relative to the first arrival**, not a promise that every packet spends exactly 60 ms in the buffer.

| Packet index | Emission ms | Arrival ms | Playout ms | Result |
|---|---|---|---|---|
| 0 | 0 | 30 | 90 | Play; 60 ms residence |
| 1 | 20 | 55 | 110 | Play; 55 ms residence |
| 2 | 40 | 65 | 130 | Play; 65 ms residence |
| 3 | 60 | 140 | 150 | Play; 10 ms residence |
| 4 | 80 | Lost | 170 | Missing at deadline; conceal |
| 5 | 100 | 140 | 190 | Play |
| 6 | 120 | 230 | 210 | Too late; conceal then discard arrival |
| 7 | 140 | 160 | 230 | Play; arrives before packet 6 |
| 8 | 160 | 190 | 250 | Play |
| 9 | 180 | 205 | 270 | Play |

Result: eight packets played, one prescribed network loss, one late discard. A 20 ms target moves the deadlines 40 ms earlier: packet 3 also misses, so seven play, one is lost and two are late. The code's occupancy reaches three queued packets with the 60 ms target under its arrival-before-playout tie convention. $60/20=3$ is a useful nominal packet-duration comparison, not a universal queue-size guarantee: bursts, timing and packet sizes matter. The model schedules packet media immediately at deadlines; capture-to-playback additionally includes packetization and other endpoint delays. The receiver cannot know at a missing deadline whether a packet will arrive later; the table's final loss/late classification uses offline knowledge.

### 18.12 Packet Loss and Deadline-Aware Recovery

Packet loss may arise from congestion, errors, handover interruptions or policy. Sequence tracking detects gaps and duplicates, but a reordered packet is not necessarily lost. A receiver combines sequence history with timing/deadline policy before deciding whether media is unusable. A packet received intact after playout is effectively lost for that interval.

| Technique | How it helps | Cost or boundary |
|---|---|---|
| Packet Loss Concealment (PLC) | Synthesizes plausible missing audio from available state | Does not recover the original waveform; bursts may sound worse |
| FEC/redundancy | Sends repair information enabling selected missing-media recovery | Extra rate, coding delay and finite recovery capability |
| Retransmission | Requests another copy | Useful only if recovery finishes before the media deadline |
| Interleaving | Spreads a burst over separated codec/coding units | Added buffering and delay; cannot create missing information |
| Congestion adaptation | Reduces offered traffic or changes codec/packetization | May reduce quality; must consider total wire load |

For a retransmission decision at time $t$, a rough necessary condition is $\mathrm{RTT}+D_{\mathrm{repair}}<p_i-t$, where $p_i$ is the deadline and $D_{\mathrm{repair}}$ includes additional processing/recovery time, all in seconds. With 15 ms remaining and an estimated 40 ms RTT, the retransmission cannot help that playout interval in this simplified model. With 100 ms remaining and 30 ms RTT, it may help, but variation still matters. FEC is related to [channel coding](#lesson-113--error-detection-and-error-correction), but packet-erasure repair operates on missing units rather than assuming all damaged channel bits are available to the decoder. Link FEC/ARQ can reduce network-visible loss while adding overhead and sometimes delay.

Audio quality depends on codec behavior, loss duration and clustering, late losses, concealment and latency together. A 1% loss statistic alone does not determine a unique perceived quality or MOS. Two adjacent lost 40 ms packets create an 80 ms gap; two separated 10 ms losses present a different concealment problem.

### 18.13 QoS: Managing Scarce Capacity

QoS engineering considers available bandwidth, latency, delay variation and loss together. Capacity planning must include packet and link overhead; a codec's nominal bit rate alone is insufficient. Admission control can limit the number of calls, while classification assigns traffic to appropriate treatment.

```mermaid
flowchart LR
    A[Incoming packets] --> C[Classify and mark]
    C --> V[Voice queue]
    C --> W[Other weighted queues]
    V --> S[Configured priority or weighted scheduler]
    W --> S
    S --> T[Shaping and egress service]
    T --> L[Finite-capacity link]
    M[Admission and queue management] -.-> V
    M -.-> W
```

**Priority queueing** serves a preferred class first. Unbounded strict-priority traffic can starve other classes, so systems commonly bound/admit it. A voice packet arriving behind an already transmitting frame may still wait for that frame in a nonpreemptive link. **Weighted fair queueing** approximates weighted sharing among active flows/classes; it does not assign the same rate regardless of weights or activity. **Shaping** buffers/paces bursts to a profile; policing can mark/drop excess instead. Queue management controls congestion through marking/dropping policies rather than treating enormous buffers as a complete solution.

As an idealized nonpreemptive example, a counted 1500-byte unit already in transmission at 1 Mbit/s blocks the next packet for up to $1500(8)/10^6=12$ ms, even with voice priority afterward. At 100 Mbit/s the same counted unit takes 0.12 ms. These omit other framing; priority does not interrupt serialization automatically. If a simple ideal weighted server splits 10 Mbit/s with weights 3:1 among two continuously backlogged classes, their target shares are 7.5 and 2.5 Mbit/s before packetization and other constraints.

Differentiated Services applies traffic classification/conditioning and per-hop behaviors within configured domains ([RFC 2475](https://www.rfc-editor.org/rfc/rfc2475.html)). A DSCP marking alone is not an end-to-end service guarantee: every relevant network, wireless scheduler, endpoint and bottleneck must support appropriate capacity, policy and agreements. QoS cannot eliminate propagation, create unlimited bandwidth or guarantee behavior across arbitrary unmanaged Internet paths.

### 18.14 Cellular Voice, WebRTC and Packet IoT

Historical circuit-switched telephony, deployed packet-voice profiles and future research are different categories. LTE uses packet connectivity; **VoLTE** delivers IMS-based IP voice over LTE access, as described by the [GSMA VoLTE overview](https://www.gsma.com/solutions-and-impact/technologies/networks/ip_services/volte/). **VoNR** carries voice over NR and the 5G core. 5G service arrangements can also involve fallback to LTE/EPS for voice, depending on device and network capabilities. The [GSMA NG.114 IMS profile](https://www.gsma.com/newsroom/wp-content/uploads/NG.114-v10.0-2.pdf) documents 5GS voice and fallback requirements; this is not a claim about deployment proportions or the meaning of a particular handset icon.

```mermaid
flowchart LR
    U[Handset: codec and RTP media] --> R[LTE or NR packet radio access]
    R --> P[Packet core: user-plane forwarding and QoS]
    P --> D[Remote endpoint or media gateway]
    U -.-> I[IMS session signaling functions]
    I -.-> D
```

The diagram separates logical IMS call control from user-plane media forwarding; an IMS control server is not necessarily traversed by every media packet. A gateway can interwork packet voice with circuit/TDM services. AMR-WB and EVS are standardized speech codecs used in cellular voice profiles, subject to negotiation and device/network support; see [3GPP TS 26.171 via ETSI](https://www.etsi.org/deliver/etsi_ts/126100_126199/126171/17.00.00_60/ts_126171v170000p.pdf) and [TS 26.441 via ETSI](https://www.etsi.org/deliver/etsi_ts/126400_126499/126441/15.00.00_60/ts_126441v150000p.pdf). They do not all produce G.711's 64 kbit/s rate or use its packet budgets. [Opus, RFC 6716](https://www.rfc-editor.org/rfc/rfc6716.html), supports interactive speech/audio with configurable operation; codec rate, media bandwidth and algorithmic delay depend on the selected mode.

**WebRTC** supports interactive media in browser/native applications. Its media transport framework uses RTP/RTCP with secure media transport and congestion handling ([RFC 8834](https://www.rfc-editor.org/rfc/rfc8834.html)). [ICE with STUN/TURN](https://www.rfc-editor.org/rfc/rfc8445.html) helps establish connectivity through common NAT/firewall situations. Application signaling is supplied separately; WebRTC does not mandate SIP for all applications. Security/relay overhead means its wire rate is not the bare IPv4/G.711 example.

A packet IoT device might send a small telemetry record using an application protocol over UDP/IP or TCP/IP through Ethernet, Wi-Fi or cellular access. For a conceptual 20-byte application message with only eight-byte UDP and 20-byte IPv4 headers, payload efficiency is $20/(20+28)=41.6667\%$ before the link. That is a chosen accounting example, not a universal IoT packet size. Sleep cycles, congestion, reliability and latency requirements determine whether batching or shorter messages help. Physical modulation and FEC, including [OFDM](#lesson-116--orthogonal-frequency-division-multiplexing), carry the packets on suitable access links; they do not replace IP addressing or media timing. Detailed mobility, handover, massive MIMO and 6G/ISAC are upcoming studies, not validated capabilities of this example.

### 18.15 Python Demonstration and Validation Boundaries

Run [communication_examples/packet_switching_voip_demo.py](communication_examples/packet_switching_voip_demo.py):

```bash
python3 communication_examples/packet_switching_voip_demo.py
```

Python 3.9+ and the standard library suffice. Exact rational calculations verify the 10/20/40 ms budgets, codec rate, Ethernet padding rule, occupancy convention, 1.6 ms transmission and 0.5 ms propagation examples. A deterministic discrete-event model prints the arrival/deadline table and a **separate buffer-occupancy event table**; there are no plotting dependencies or generated figures. It uses known media timestamps, sorts arrivals (including reordering), rejects late packets and inserts labeled PLC placeholders for empty playout slots. Constant-delay and equal-deadline tests anchor timing conventions. It also computes an RFC-style jitter estimator in arrival order.

The trace is prescribed synthetic data, not a probabilistic network model or measurement. There are no sockets, actual G.711 encoding, complete RTP/RTCP/SIP wire packets, real PLC audio, adaptive buffer, oscillator drift, NAT traversal, encryption, congestion-control implementation or cellular/RF simulation. Distinguish its offline lost/late counters from what a live receiver knows at a deadline. Demonstration execution and actual check results are recorded in the update log.

### 18.16 Formula Sheet and Worked Examination Questions

| Formula | Variables, units and assumptions |
|---|---|
| $R_c=qf_s$ | Codec PCM rate bit/s; $q$ bits/sample, $f_s$ samples/s |
| $N_s=f_sT_p$, $P=R_cT_p/8$ | Samples and payload bytes per continuous PCM packet; $T_p$ s |
| $\lambda_p=1/T_p$ | Packets/s without silence suppression |
| $R_b=8(P+H_b)/T_p$ | Rate bit/s at boundary $b$; $H_b$ counted overhead bytes/packet, with padding handled if needed |
| $D_{\mathrm{tx}}=L/R$ | Serialization s, length $L$ bits and matching service $R$ bit/s |
| $D_{\mathrm{prop}}=d/v$ | Propagation s, distance $d$ m and speed $v$ m/s |
| $\rho=\lambda E[L]/R$ | Mean offered-load ratio at a specified layer |
| $\Delta S=f_{\mathrm{RTP}}T_p$ | Timestamp increment in ticks; media clock $f_{\mathrm{RTP}}$ ticks/s |
| $p_i=a_0+B+(S_i-S_0)/f_{\mathrm{RTP}}$ | Simple fixed-buffer deadline s; arrival anchor $a_0$, target $B$ s |
| $a_i\le p_i$ | Arrival usable under the demo's inclusive deadline convention |
| $J_i=J_{i-1}+(\lvert\delta_i\rvert-J_{i-1})/16$ | Smoothed interarrival jitter in timestamp units |
| $\mathrm{RTT}+D_{\mathrm{repair}}<p_i-t$ | Simplified remaining-time test for repair; all times in s |

1. **Derive the G.711 source rate.** At 8000 samples/s and eight bits/sample, $R_c=64000$ bit/s. A 125 μs sample period remains unchanged by later packetization.
2. **How much G.711 media is in 20 ms?** $8000(0.020)=160$ samples; eight bits each gives 160 bytes. Emission rate is 50 packets/s.
3. **Derive the 80 kbit/s result.** Add 12+8+20=40 header bytes to 160 payload bytes. $200(8)(50)=80000$ bit/s at the IPv4 boundary, of which 16000 bit/s is headers.
4. **Why is Ethernet 87.2 rather than 80 kbit/s?** Its header/FCS add 18 bytes: $218(8)(50)=87200$ bit/s. With preamble/SFD and IFG occupancy, $238(8)(50)=95200$ bit/s; PHY coding is still excluded.
5. **Compare 10 ms and 40 ms packetization.** Payloads are 80/320 bytes, packet rates 100/25 per second. IPv4 rates are 96/72 kbit/s; Ethernet frame rates 110.4/75.6 kbit/s. Longer batching saves headers while increasing collection delay and media lost per missing packet.
6. **Calculate serialization of 200 bytes at 1 Mbit/s.** $L=1600$ bits; $L/R=0.0016$ s = 1.6 ms. At 10 Mbit/s this becomes 0.16 ms; propagation is unaffected.
7. **Calculate propagation over 100 km.** With assumed speed $2\times10^8$ m/s, $100000/(2\times10^8)=0.5$ ms one way. This is not RTT or complete network latency.
8. **Find the complete illustrative one-way budget.** $20+3+2(1.6)+4+0.5+60=90.7$ ms for the stated earliest-sample model. Replacing the packetization term by its 10 ms average yields 80.7 ms; do not count that same waiting twice.
9. **A sequence gap appears: must the packet be permanently lost?** No. Reordering or delay may explain it. Check stream/counter context and decide usability against the playout deadline.
10. **What RTP timestamp step represents 20 ms G.711?** At an 8 kHz clock, 160 ticks. Sequence increments by one packet, a distinct counter. Other payloads may use different clock conventions.
11. **Use the 60 ms buffer example for packet 6.** Its deadline is $30+60+6(20)=210$ ms. Arrival at 230 ms misses by 20 ms, so its interval is concealed. Packet 7 can still play at 230 ms because it arrived at 160 ms.
12. **Does a 60 ms target mean exactly three stored packets?** No. Three is the target duration divided by packet duration. Actual occupancy changes at arrivals and playout; missing and reordered packets change the count. Capacity also depends on bursts and implementation.
13. **Can 40 ms RTT recovery meet a deadline 15 ms away?** Not under the simple RTT-plus-processing test. PLC or timely FEC may be more suitable for that interval; retransmission might still help some other state or later deadline.
14. **Explain flow control versus congestion control.** Receiver capacity controls the former; shared network conditions control the latter. A fast receiver does not prevent an intermediate bottleneck from congesting.
15. **Can reliable transport run over UDP?** Yes: QUIC adds reliable streams and other transport functions above UDP. UDP itself does not supply them.
16. **Which call protocol sends the samples?** In the described stack, RTP carries encoded voice, RTCP supplies reports and SIP sets up/ends the session. The successful INVITE's 200 OK gets ACK; BYE's 200 OK does not.
17. **Compute one jitter update.** Arrival spacing 25 ms minus media spacing 20 ms gives 5 ms = 40 ticks at 8 kHz. From $J_0=0$, $J_1=2.5$ ticks = 0.3125 ms. This is not the maximum 5 ms deviation or an automatic buffer recommendation.
18. **Size 100 continuous one-way streams under the 20 ms Ethernet assumptions.** Frame-byte load is $100(87.2)=8720$ kbit/s = 8.72 Mbit/s; occupancy load is 9.52 Mbit/s before excluded overhead and cross traffic. A 10 Mbit/s budget leaves little margin; this arithmetic alone is not an admission or QoS guarantee.
19. **Can strict priority eliminate all voice queue wait?** No. A previously started nonpreemptive 1500-byte unit occupies 12 ms at 1 Mbit/s. Higher-priority competing traffic and other bottlenecks also matter.
20. **Does a 5G data indication prove a VoNR call?** No. Voice service depends on access/core/IMS capabilities and may use fallback. Identify the actual negotiated network/service rather than inferring architecture from a display icon.

### 18.17 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| Circuit switching reserves a separate cable per call | A logical TDM slot allocation can implement a circuit |
| Packet switching guarantees loss | Loss depends on offered traffic, resources and mechanisms; service is not guaranteed by basic IP |
| UDP supplies congestion control or delivery guarantees | Higher protocols/applications must add appropriate behavior |
| TCP preserves application packets | It delivers an ordered byte stream |
| SIP, RTP and RTCP are interchangeable | Session signaling, media and reception feedback have different roles |
| RTP timestamps are arrival times or always wall-clock values | They represent a payload-defined media sampling timeline |
| 64 kbit/s G.711 means 64 kbit/s on every link | Headers and link/physical overhead increase the load |
| 87.2 kbit/s includes all Ethernet/PHY consumption | It counts the specified frame bytes; occupancy and PHY coding differ |
| A jitter buffer repairs lost bytes | It schedules available media; PLC/FEC address selected missing-media effects |
| More buffering always improves a call | It trades late-loss tolerance against conversational latency |
| FEC, retransmission and PLC do the same thing | They repair selected losses, resend data, or synthesize missing audio respectively |
| Priority markings guarantee end-to-end QoS | Treatment depends on every relevant domain and bottleneck |
| VoIP requires SIP or G.711 everywhere | Signaling and codec choices vary by system |
| Radio modulation determines packet routing | Physical symbols and network forwarding occupy different layers |

**Revision:** a circuit reserves recurring service; packets identify data explicitly and share capacity through queues. Encapsulation adds layer-specific overhead; compare rates only at the same accounting boundary. TCP delivers ordered bytes through recovery and control; UDP provides datagrams on which richer protocols can be built. VoIP packetizes encoded speech, RTP identifies its media timeline, RTCP monitors reception and SIP can establish the session. Serialization depends on bits and rate; propagation depends on distance and medium. Jitter buffering restores playback regularity at a latency cost, while loss recovery must meet deadlines. QoS manages scarce resources within configured capabilities. Cellular packet voice, WebRTC and IoT reuse these principles with additional access, security, codec and service constraints; detailed architecture and mobility remain further study.

## Lesson 1.21 — DACs, Reconstruction Filters and ADC Performance

This lesson connects digital sample words to real analog waveforms and explains what an ADC's bit count does—and does not—tell us. It builds on [sampling and hold response](#36-natural-sampling-flat-top-sampling-and-hold-response), [anti-alias/reconstruction filters](#38-anti-aliasing-and-reconstruction-filters), [converter architectures](#chapter-4--analog-to-digital-conversion), [quantization](#chapter-5--quantization) and [PCM](#61-pcm-transmitter-and-receiver). Earlier definitions remain authoritative; the complete derivations below apply them to DAC/ADC performance budgets.

Use volts (V), seconds (s), hertz (Hz), samples/s and dimensionless binary codes. All numerical results here are ideal calculations or explicitly identified synthetic examples, not measured hardware specifications. Positive SNR/SINAD ratios use signal divided by error power; THD below is distortion divided by signal power and normally negative in dB.

### 21.1 DAC Operation, Code Mapping and Resolution

A **digital-to-analog converter (DAC)** maps a numerical code to a voltage or current relative to a reference. A register updates the switch network; a reference and resistor/current/capacitor network establish analog weights; an output stage drives the load. A real output needs finite settling time and can contain switching glitches. A digital word does not directly create an exact analog sine wave.

```mermaid
flowchart LR
    D[Digital code and update clock] --> R[Input register and switches]
    V[Reference voltage or current] --> W[Weighted analog elements]
    R --> W
    W --> B[Output buffer or current-to-voltage stage]
    B --> F[Analog reconstruction filter]
    F --> L[Analog load]
```

For an ideal straight-binary unipolar voltage DAC, define $N$ bits, $M=2^N$ codes, integer code $k\in\{0,\ldots,M-1\}$ and reference/span $V_{\mathrm{ref}}>0$ V. Under the **lower-edge mapping** used by the earlier SAR trial DAC,

$$
\Delta=\frac{V_{\mathrm{ref}}}{2^N}\quad\mathrm{V/LSB},\qquad
V_{\mathrm{DAC}}(k)=k\Delta,\qquad
V_{\mathrm{DAC,max}}=V_{\mathrm{ref}}-\Delta.
$$

LSB means least significant bit; a one-code increment ideally changes output by $\Delta$ V. Zero code maps to 0 V; all ones maps one LSB below the reference. An endpoint-mapped formula $kV_{\mathrm{ref}}/(2^N-1)$ describes a different transfer convention. Do not mix it into this DAC's step or ADC bin equations.

**Example:** for $N=8$, $V_{\mathrm{ref}}=3.3$ V, $\Delta=3.3/256=12.890625$ mV. Code 128 produces 1.65 V; code 255 produces 3.287109375 V. Doubling resolution to nine bits halves the nominal step, not necessarily the physical error. Offset-binary bipolar mapping can be written $V(k)=V_{\min}+k(V_{\max}-V_{\min})/2^N$. Two's-complement codes need signed interpretation rather than treating the MSB as an ordinary positive weight.

A reconstruction decoder may instead map an ADC bin to its center, $V_{\min}+(k+1/2)\Delta$, as in [Chapter 5](#chapter-5--quantization). That adds a half-LSB offset relative to the lower-edge DAC; the MATLAB quantizer explicitly uses midpoint values. It does not silently change the physical DAC example above.

### 21.2 Binary-Weighted and R–2R Resistor DACs

**Binary-weighted summing DAC:** let $b_i\in\{0,1\}$ be bit $i$, with $b_{N-1}$ the MSB and $k=\sum_{i=0}^{N-1}b_i2^i$. Connect each switched reference $b_iV_{\mathrm{ref}}$ through resistor $R_i=2^{N-i}R$ to an ideal op-amp's virtual-ground summing node; use feedback resistance $R_f=R$. Then each branch current is $I_i=b_iV_{\mathrm{ref}}/R_i$ A. Kirchhoff's current law and the ideal inverting amplifier give

$$
V_o=-R_f\sum_i I_i
=-V_{\mathrm{ref}}\sum_{i=0}^{N-1}\frac{b_i}{2^{N-i}}
=-V_{\mathrm{ref}}\frac{k}{2^N}.
$$

$R$, $R_i$ and $R_f$ are in ohms; $V_o$ is volts. The minus sign belongs to this topology: another inversion or a suitable reference polarity gives positive output. For four bits, MSB through LSB use $2R,4R,8R,16R$. Code `1010` gives $-V_{\mathrm{ref}}(1/2+1/8)=-0.625V_{\mathrm{ref}}$.

```mermaid
flowchart LR
    A[MSB switched reference through 2R] --> S[Virtual-ground current summing node]
    B[Next bit through 4R] --> S
    C[Other bits through binary-weighted resistors] --> S
    D[LSB through 2 to the N times R] --> S
    S --> O[Ideal inverting amplifier: feedback R]
    O --> V[Output proportional to negative code fraction]
```

The large resistor ratio and precision matching become difficult as $N$ grows. Switch resistance, temperature tracking, amplifier offset/settling and reference loading perturb weights. A major carry such as `0111`→`1000` changes many switches; mismatched weights can break monotonicity, and unequal switching times can produce a transient glitch even when settled values are correct.

**R–2R ladder:** a terminated network uses only nominal values $R$ and $2R$. Here is an exact four-bit unloaded voltage-mode topology; each vertical bit branch is switched to either reference or ground:

```text
High-impedance buffer senses v3 (leftmost output).

v3 o----R----o v2----R----o v1----R----o v0
   |         |          |          |   |
  2R        2R         2R         2R  2R  <- termination
   |         |          |          |   |
 b3*Vref   b2*Vref    b1*Vref    b0*Vref GND
```

At the rightmost node, two equal $2R$ branches give Thevenin voltage $b_0V_{\mathrm{ref}}/2$ and resistance $R$. Moving left, that resistance plus the series $R$ is $2R$ and meets the local $2R$ branch. Thus if $u_i$ is the equivalent voltage of the subladder through bit $i$, $u_0=b_0V_{\mathrm{ref}}/2$ and

$$
u_i=\frac{b_iV_{\mathrm{ref}}+u_{i-1}}2,
\qquad
V_o=u_{N-1}=V_{\mathrm{ref}}\left(\frac{b_{N-1}}2+\frac{b_{N-2}}4+\cdots+\frac{b_0}{2^N}\right).
$$

Each recursively reduced subladder has Thevenin resistance $R$ when independent voltage sources are set to zero. This proves binary weighting for the stated termination and an unloaded output. The buffer isolates the ladder from load attenuation. With $V_{\mathrm{ref}}=3.2$ V and `1010`, output is 2.0 V; with all ones it is 3.0 V. Only two resistor values are needed, but accurate ratios, low switch errors and correct termination remain essential. Voltage-mode and current-steering ladder implementations have different loading/switch details; see [Analog Devices MT-015](https://www.analog.com/media/en/training-seminars/tutorials/MT-015.pdf) for practical binary DAC architectures.

### 21.3 Zero-Order Hold: Time-Domain Operation

Let $F_s$ be DAC updates/s, $T_s=1/F_s$ seconds/update, $x[n]$ the desired sample voltage and $n$ an integer index. An ideal **zero-order hold (ZOH)** maintains each value until the next update:

$$
x_{\mathrm{ZOH}}(t)=x[n],\quad nT_s\le t<(n+1)T_s.
$$

It produces a staircase, not straight-line interpolation. This is a model of an ideal non-return-to-zero output; real DAC pulse shapes can differ. Define the dimensionless unit-height pulse $p(t)=1$ on $[0,T_s)$ and zero elsewhere. With impulse samples $x_s(t)=\sum_nx[n]\delta(t-nT_s)$,

$$
x_{\mathrm{ZOH}}(t)=x_s(t)*p(t)=\sum_nx[n]p(t-nT_s).
$$

The Dirac delta $\delta(t)$ has units $1/\mathrm{s}$; $x_s$ therefore has V/s, and convolution with the hold pulse yields V. This convention makes the hold transform carry seconds. Normalizing it later removes a frequent factor-of-$T_s$ confusion.

```mermaid
flowchart LR
    X[Sample sequence x n] --> I[Impulse-train mathematical representation]
    I --> H[Convolve with a one-sample rectangular hold pulse]
    H --> S[Piecewise-constant voltage]
    S --> A[Analog low-pass filter]
    A --> O[Smoothed output with residual droop and delay]
```

### 21.4 Full Derivation of the ZOH Sinc Response

Use Fourier frequency $f$ in Hz and $j^2=-1$. The Fourier transform of the causal pulse is

$$
P(f)=\int_{-\infty}^{\infty}p(t)e^{-j2\pi ft}\,dt
=\int_0^{T_s}e^{-j2\pi ft}\,dt
=\frac{1-e^{-j2\pi fT_s}}{j2\pi f}.
$$

Factor the numerator around the pulse midpoint:

$$
1-e^{-j2\pi fT_s}
=e^{-j\pi fT_s}\left(e^{j\pi fT_s}-e^{-j\pi fT_s}\right)
=2j e^{-j\pi fT_s}\sin(\pi fT_s).
$$

Therefore

$$
\boxed{P(f)=T_s e^{-j\pi fT_s}\operatorname{sinc}(fT_s)},\qquad
\operatorname{sinc}(u)=\frac{\sin(\pi u)}{\pi u},\quad\operatorname{sinc}(0)=1.
$$

At $f=0$, the integral is $T_s$, agreeing with the limit. $P$ has units seconds; the **normalized hold response** is dimensionless:

$$
H_{\mathrm{hold}}(f)=\frac{P(f)}{T_s}
=e^{-j2\pi f(T_s/2)}\operatorname{sinc}(f/F_s).
$$

Within the first lobe, magnitude is $\operatorname{sinc}(f/F_s)$ and phase is a delay of $T_s/2$. The zeros are at nonzero integer multiples of $F_s$; the magnitude at Nyquist $F_s/2$ is $2/\pi=0.63662$, or −3.9224 dB. At $F_s/4$, magnitude is 0.900316, or −0.9121 dB. For a 1 kHz tone at 8 ksample/s, magnitude is 0.974495 (−0.2244 dB) and hold delay is 62.5 μs. The sinc droop is deterministic pulse-shape distortion, not random sampling jitter.

### 21.5 Spectral Images and Analog Reconstruction Filters

For samples of a bandlimited continuous signal with spectrum $X(f)$ in V·s, impulse sampling gives

$$
X_s(f)=F_s\sum_{m=-\infty}^{\infty}X(f-mF_s),\qquad
X_{\mathrm{ZOH}}(f)=P(f)X_s(f).
$$

The integer $m$ indexes replicas. Multiplying by $P$ cancels the sampling factor $F_s=1/T_s$ for the baseband normalization. Images of a baseband tone $f_0$ appear near $mF_s\pm f_0$. A 1 kHz signal at 8 ksample/s has first positive images at 7 and 9 kHz, then 15 and 17 kHz. ZOH zeros at exactly 8 kHz do **not** eliminate the neighboring images. Aliasing is overlap during sampling; imaging is the generation of replicas during reconstruction. Both involve spectra, but an output filter cannot undo aliases already mixed into a sample sequence.

For useful baseband $|f|\le B<F_s/2$, the first image band starts at $F_s-B$. An analog low-pass anti-imaging filter must pass $0$ to $B$ with acceptable ripple and attenuate the images, with transition width up to $F_s-2B$. A plain flat-passband low-pass leaves ZOH droop; compensating it requires suitable digital/analog equalization within the desired band. Exact brick-wall filtering and unlimited inverse-sinc equalization are unrealizable; inverse gain near hold zeros would be unbounded.

```mermaid
flowchart LR
    S[Digital samples] --> D[DAC: held output plus spectral images]
    D --> F[Analog anti-imaging filter]
    F --> L[Load: useful band with specified ripple and attenuation]
    A[Passband B and image/error budget] --> F
```

**Filter budget example:** a desired 1 kHz tone and its 7 kHz image have ZOH magnitude ratio

$$
\frac{|\operatorname{sinc}(7/8)|}{|\operatorname{sinc}(1/8)|}=\frac17,
$$

or −16.902 dBc before additional filtering. Here dBc is dB relative to the desired carrier/tone amplitude. To put that image below −60 dBc, the analog filter needs at least $60-16.902=43.098$ dB **more attenuation at 7 kHz than at 1 kHz**, ignoring other errors. Filter order and topology must then meet ripple, phase, noise and component constraints. This is an image budget, not a claim that the demo's two RC stages meet it.

For the demonstration, two identical RC low-pass stages have

$$
H_{\mathrm{RC2}}(f)=\left(1+jf/f_c\right)^{-2},\qquad
|H_{\mathrm{RC2}}(f)|=\frac1{1+(f/f_c)^2},
$$

where $f_c=1/(2\pi RC)$ Hz is **each stage's** cutoff, resistance $R$ is Ω and capacitance $C$ is F. At $f_c=2$ kHz, gain is 0.8 at 1 kHz but only $1/13.25=0.075472$ at 7 kHz. This suppresses the image relative to the tone by about another 20.51 dB, while attenuating and delaying the wanted signal. It illustrates a tradeoff rather than an optimized reconstruction filter. The [Analog Devices ADC/DAC reconstruction discussion](https://www.analog.com/media/en/technical-documentation/dsp-book/dsp_book_Ch3.pdf) explains why both image rejection and hold droop matter.

### 21.6 Digital Interpolation and Oversampling

For interpolation factor $L$ (a positive integer), insert $L-1$ zeros between existing samples to create sequence $u[r]$ at $F'_s=LF_s$ samples/s. Integer $r$ indexes the higher-rate sequence. Zero insertion creates digital spectral images; it does not estimate the missing waveform values by itself. Apply a digital low-pass interpolation filter with passband gain $L$ to compensate the inserted zeros' DC dilution, then run the DAC at $F'_s$.

$$
u[r]=\begin{cases}x[r/L],&r\text{ divisible by }L,\\0,&\text{otherwise},\end{cases}
\qquad
z[r]=\sum_\ell h[\ell]u[r-\ell].
$$

$h[\ell]$ are dimensionless FIR coefficients; $u$ and $z$ are V; $\ell$ is an integer tap index. Ideal interpolation uses $h[r]=\operatorname{sinc}(r/L)$ with infinite support and gain $L$. A finite windowed-sinc filter approximates that response with ripple, transition width and delay. Polyphase implementation avoids unnecessary zero multiplications without changing the mathematical result.

```mermaid
flowchart LR
    X[Original samples at Fs] --> Z[Insert L minus one zeros]
    Z --> F[Digital interpolation low-pass: passband gain L]
    F --> D[DAC at L times Fs]
    D --> A[Analog reconstruction filter]
    A --> O[Analog waveform]
```

At $L=4$, 8 ksample/s becomes 32 ksample/s. A 1 kHz tone's normalized hold magnitude improves from $\operatorname{sinc}(1/8)=0.974495$ to $\operatorname{sinc}(1/32)=0.998394$ (−0.0140 dB); new DAC images are centered around 32 kHz. The digital filter must first suppress the images introduced by zero insertion near the original 8 kHz multiples. Simply repeating each sample four times produces the original staircase again and does not achieve this improvement.

Interpolation creates additional time samples from the same information; it does not restore lost source resolution or remove in-band quantization error. An actual interpolation/DAC chain must budget coefficient precision, internal word length, saturation and analog settling. Conversely, **ADC oversampling** collects new measurements: with white error over Nyquist, digital low-pass filtering to bandwidth $B$ retains fraction $2B/F_s$ of the total quantization variance. For $\mathrm{OSR}=F_s/(2B)$,

$$
P_{q,\mathrm{inband}}\approx\frac{\Delta^2}{12\,\mathrm{OSR}},\qquad
\Delta\mathrm{SQNR}\approx10\log_{10}(\mathrm{OSR})\ \mathrm{dB}.
$$

$P_q$ is mean-square V; this gives about 3.01 dB per doubling **under the white-noise and ideal band-selection assumptions**. Correlated quantization patterns, DC bias, reference error and distortion are not automatically averaged away. Sigma-delta noise shaping changes the spectrum and rate of improvement; see [Section 4.7](#47-sigma-delta-adc).

### 21.7 ADC Resolution, Accuracy, Offset and Gain

An ADC partitions an input span $V_{\mathrm{FS}}=V_{\max}-V_{\min}$ V into nominal bins. Resolution is $N$ bits or $\Delta=V_{\mathrm{FS}}/2^N$ V/LSB. Accuracy is closeness to the true input after considering reference, offset, gain, nonlinearity, noise, acquisition and temperature errors. A fine ruler can still have the wrong zero or scale.

For an input-referred reconstructed-voltage model,

$$
y\approx (1+g)x+V_{\mathrm{off}}+e_{\mathrm{nl}}(x)+e_{\mathrm{noise}},
$$

$x$ and $y$ are V, $g$ is dimensionless fractional gain error, $V_{\mathrm{off}}$ offset V, $e_{\mathrm{nl}}$ nonlinear residual V and $e_{\mathrm{noise}}$ noise V. This model describes errors at a chosen reference plane; actual datasheet offset may instead be specified as transition displacement. Always state the convention before assigning signs.

Offset correction shifts the transfer curve. Gain calibration adjusts its slope after offset removal. Two-point calibration cannot generally remove nonlinear curvature or random noise. A 12-bit, 0–3.3 V converter has $\Delta=805.6640625$ μV. An input-referred +2 mV offset is +2.4824 LSB; gain error +0.1% contributes +3 mV at 3 V, about +3.7236 LSB. Under the displayed model their combined contribution at 3 V is +5 mV, before quantization and nonlinearity. Sixteen output bits would not remove either systematic error.

### 21.8 DNL, INL, Missing Codes and Monotonicity

Let $T_k$ and $T_{k+1}$ be adjacent measured ADC transition levels in V. Their code width is $w_k=T_{k+1}-T_k$ V. For non-endpoint bins under a stated ideal step $\Delta$,

$$
\mathrm{DNL}_k=\frac{w_k}{\Delta}-1\quad\mathrm{LSB}.
$$

DNL is differential nonlinearity: +0.25 LSB means a bin is 1.25 ideal steps wide; −0.5 LSB means half-width. At −1 LSB, width is zero: a missing code in the ordered-transition model. Values below −1 cannot represent an ordinary positive-width bin. For DACs the corresponding DNL uses adjacent settled output steps rather than ADC input-bin widths; a negative DAC output step means nonmonotonicity in an increasing-code mapping.

**Integral nonlinearity (INL)** is departure from a specified ideal/reference straight line after the selected offset/gain removal. With reference transition $T_k^{\mathrm{line}}$,

$$
\mathrm{INL}_k=\frac{T_k-T_k^{\mathrm{line}}}{\Delta}\quad\mathrm{LSB}.
$$

Endpoint fitting uses selected endpoints; best-fit methods use a fitted line and can yield different numerical limits. State which was used, with the reference span/LSB. For $\Delta=1$ mV, widths $[0.9,1.2,0.9]$ mV give DNL $[-0.1,+0.2,-0.1]$ LSB; their errors sum to zero over those three bins. A transition 0.3 mV above its chosen line gives INL +0.3 LSB. Summing local width deviations accumulates transition errors relative to a fixed reference, but changing fitted endpoints/gain changes the displayed INL baseline. DNL/INL characterize settled static transfer behavior, not all dynamic distortion, settling or reference noise.

### 21.9 Full Quantization-Noise Variance Derivation

Use the same error sign as [Section 5.5](#55-quantization-error-and-mean-square-error-derivation): $e_q=x-Q(x)$ V. For a centered reconstruction value $r_k$ within a uniform bin, write $x=r_k+u$, $-\Delta/2\le u<\Delta/2$, and $Q(x)=r_k$. Then $e_q=u$, bounded by half an LSB without overload.

For a rich sufficiently fine-quantized input, approximate the error probability density by $p_e(u)=1/\Delta$ on this interval and zero elsewhere. Density has units $1/\mathrm{V}$, and $\int p_e(u)\,du=1$. Its mean is

$$
\mu_q=E[e_q]=\frac1\Delta\int_{-\Delta/2}^{\Delta/2}u\,du
=\frac1\Delta\left[\frac{u^2}{2}\right]_{-\Delta/2}^{\Delta/2}=0.
$$

The variance is the expectation of squared deviation from that mean:

$$
\begin{aligned}
\sigma_q^2
&=E[(e_q-\mu_q)^2]=E[e_q^2]\\
&=\frac1\Delta\int_{-\Delta/2}^{\Delta/2}u^2\,du
=\frac1\Delta\left[\frac{u^3}{3}\right]_{-\Delta/2}^{\Delta/2}\\
&=\frac{1}{3\Delta}\left[\left(\frac\Delta2\right)^3-\left(-\frac\Delta2\right)^3\right]
=\frac{2\Delta^3}{24\Delta}
=\boxed{\frac{\Delta^2}{12}}.
\end{aligned}
$$

Thus $\sigma_q=\Delta/\sqrt{12}$ V rms and variance has units V². Across a load $R_L$ Ω, noise power is $\sigma_q^2/R_L$ W. A common load cancels in signal-to-noise ratios.

For a 1 mV step, rms error is 0.288675 mV and mean-square error is $8.33333\times10^{-8}$ V². For lower-edge truncation rather than midpoint reconstruction, $e_q\in[0,\Delta)$, mean is $\Delta/2$, total MSE is $\Delta^2/3$, and variance after subtracting that mean remains $\Delta^2/12$. Calling biased truncation's total MSE “$\Delta^2/12$” would be wrong.

Uniform error amplitude is an approximation, not proof of a white spectrum or independence. Constant/periodic inputs can give DC error or tones; overload breaks the half-LSB bound. See [noise-model limits](#57-when-the-noise-model-fails) and [dither](#58-dither-and-noise-shaping). [Analog Devices MT-001](https://www.analog.com/media/en/training-seminars/tutorials/MT-001.pdf) provides the converter-noise benchmark and its interpretation.

### 21.10 Full Sine SQNR Derivation and Its Limits

Let the bipolar input span be $[-A,A)$ V so $V_{\mathrm{FS}}=2A$, and let $x(t)=a\sin(2\pi f_0t)$ with peak $a\le A$ V. Here $f_0$ is tone frequency in Hz. Over complete cycles,

$$
P_s=\frac1{T_0}\int_0^{T_0}a^2\sin^2(2\pi f_0t)\,dt=\frac{a^2}{2},\qquad T_0=1/f_0.
$$

$P_s$ is mean-square voltage in V²; use the same units for error $P_q=\Delta^2/12$. With $\Delta=2A/2^N$,

$$
\mathrm{SQNR}=\frac{P_s}{P_q}=\frac{a^2/2}{\Delta^2/12}
=\frac{6a^2}{\Delta^2}
=\frac32\,2^{2N}\left(\frac aA\right)^2.
$$

Taking $10\log_{10}$ of this dimensionless power ratio gives

$$
\begin{aligned}
\mathrm{SQNR}_{\mathrm{dB}}
&=10\log_{10}(3/2)+20N\log_{10}2+20\log_{10}(a/A)\\
&=6.0205999N+1.7609126+20\log_{10}(a/A).
\end{aligned}
$$

For an ideal full-scale sine benchmark ($a=A$, endpoint effects neglected),

$$
\boxed{\mathrm{SQNR}_{\mathrm{dB}}\approx6.02N+1.76}.
$$

This assumes centered uniform error, no clipping, an adequately exercised quantizer and total error over the counted band; a flat-noise interpretation also needs decorrelation. A practical test uses a little headroom. Eight bits predict 49.9257 dB; 12 bits predict 74.0081 dB; 16 bits predict 98.0905 dB. At half peak amplitude, the ratio loses $20\log_{10}(1/2)=-6.0206$ dB. DC bias used to fit a sine into a unipolar input is not useful AC signal power. This is SQNR, not a promise of measured SNR, SINAD or noise floor per FFT bin.

### 21.11 SNR, SINAD, THD, SFDR and ENOB

Define $P_1$ as fundamental signal mean-square V², $P_n$ integrated noise V² excluding DC, the fundamental and designated distortion bins, $P_h=\sum_{m=2}^{H}P_m$ summed selected harmonic powers V², $P_d$ other nonharmonic distortion power V², and $P_{\mathrm{spur,max}}$ the largest unwanted discrete spur power V². Index $m$ is harmonic order and $H$ the highest included order. Use the same stated analysis band and avoid double-counting harmonic energy as noise.

| Metric | Definition | Interpretation |
|---|---|---|
| SNR | $10\log_{10}(P_1/P_n)$ dB | Integrated noise ratio, with stated exclusions |
| SINAD / SNDR | $10\log_{10}[P_1/(P_n+P_h+P_d)]$ dB | All included residual noise/distortion |
| THD | $10\log_{10}(P_h/P_1)$ dB | Sum of included harmonics relative to fundamental; negative under this convention |
| SFDR | $10\log_{10}(P_1/P_{\mathrm{spur,max}})$ dBc | Fundamental to largest spur, harmonic or otherwise |
| ENOB | $(\mathrm{SINAD}_{\mathrm{dB}}-1.76)/6.02$ | Full-scale-sine-equivalent bits under conventional normalization |

When nonharmonic distortion spurs exist, include them in $P_d$: SINAD uses all noise plus distortion, not merely a conveniently selected harmonic subset. THD+N uses $(P_h+P_d+P_n)/P_1$ when all distortion is included under matching exclusions/bandwidth, so its dB value is minus SINAD in that matching case. Datasheets can quote positive distortion rejection or different bands; verify conventions rather than reversing signs silently. These measurement distinctions are discussed in [Analog Devices MT-003](https://www.analog.com/media/en/training-seminars/tutorials/MT-003.pdf).

**Power-budget example:** normalize $P_1=1$ V², choose noise $P_n=10^{-7}$ V² and total harmonic power $P_h=10^{-6}$ V² with no other residual. SNR is 70 dB, THD is −60 dB and SINAD is $-10\log_{10}(1.1\times10^{-6})=59.5861$ dB. If all harmonic power is in one spur, SFDR is 60 dBc; distributing it among several spurs changes SFDR without changing THD. Conventional ENOB is $(59.5861-1.76)/6.02=9.6057$ bits. Improved thermal noise alone would barely help while distortion dominates.

**ENOB example:** a nominal 16-bit ADC with 74 dB SINAD gives $(74-1.76)/6.02=12.0000$ effective bits under the rounded constants. ENOB is not an integer code width, static INL limit or DC accuracy. At a below-full-scale test amplitude, state whether ENOB is uncorrected or normalized: if $\alpha=a/A$, the ideal relationship is $\mathrm{SINAD}\approx6.02N+1.76+20\log_{10}\alpha$, giving amplitude-normalized equivalent bit count $N_{\mathrm{eq}}=(\mathrm{SINAD}-1.76-20\log_{10}\alpha)/6.02$. For SINAD 68 dB at −6 dBFS, uncorrected ENOB is 11.0033; amplitude-normalized ENOB is 12.0000. This algebra is a normalization, not proof that physical noise or distortion stays constant with amplitude.

A spectral test must specify input tone/amplitude, sample rate, analog bandwidth, analysis band, window, harmonic treatment and DC exclusion. Coherent sampling places an integer number of cycles in the record; noncoherent tests need leakage control and window-gain/noise-bandwidth corrections. A plotted FFT floor per bin is not integrated SNR. Aliased harmonics must be located in the sampled band, and overlapping bins cannot be assigned twice. The demo calculates time-domain quantization-only SQNR and jitter SNR; it does not claim a complete ADC spectral conformance measurement.

### 21.12 Sampling Jitter and Its SNR Limit

Let nominal sample times be $t_n=nT_s$ s, actual times $t_n+\epsilon_n$, and timing error $\epsilon_n$ zero mean with rms $\sigma_t$ s. For a differentiable waveform, first-order Taylor expansion gives sampled deviation

$$
\eta_j[n]=x(t_n+\epsilon_n)-x(t_n)\approx x'(t_n)\epsilon_n.
$$

This deviation sign is output minus ideal; only its square enters the jitter ratio, whereas the chapter's quantization error was input minus reconstructed output. For $x(t)=a\sin(2\pi f_{\mathrm{in}}t)$, $x'(t)=2\pi f_{\mathrm{in}}a\cos(2\pi f_{\mathrm{in}}t)$ V/s. Assume timing errors independent of signal phase, many appropriately sampled cycles and $2\pi f_{\mathrm{in}}\sigma_t\ll1$. Then

$$
P_j=E[\eta_j^2]\approx(2\pi f_{\mathrm{in}}a)^2 E[\cos^2(2\pi f_{\mathrm{in}}t_n)]E[\epsilon_n^2]
=\frac{(2\pi f_{\mathrm{in}}a\sigma_t)^2}{2}.
$$

Divide signal mean-square $a^2/2$ by $P_j$:

$$
\boxed{\mathrm{SNR}_j\approx-20\log_{10}(2\pi f_{\mathrm{in}}\sigma_t)}.
$$

Frequency in Hz times jitter in s is dimensionless; amplitude cancels. At 1 ps rms, 10 MHz input gives 84.0364 dB and 100 MHz gives 64.0364 dB. For 74 dB jitter-limited SNR at 100 MHz,

$$
\sigma_t\le\frac{10^{-74/20}}{2\pi(100\times10^6)}\approx0.3176\ \mathrm{ps}.
$$

This allocates the entire noise budget to jitter; other noise sources require a stricter allocation. For independent timing contributions, $\sigma_t^2=\sigma_{\mathrm{clock}}^2+\sigma_{\mathrm{aperture}}^2$; two independent 1 ps sources give 1.4142 ps total, reducing the jitter-only SNR by 3.0103 dB. Correlation invalidates simple root-sum-square. Constant aperture delay mainly shifts phase; periodic timing error creates spurs; neither is interchangeable with independent random jitter. [Analog Devices MT-007](https://www.analog.com/media/en/training-seminars/tutorials/MT-007.pdf) separates aperture delay, aperture time and random timing uncertainty.

For mutually uncorrelated additive errors referred to the same signal/band,

$$
10^{-\mathrm{SNR}_{\mathrm{total}}/10}=\sum_i10^{-\mathrm{SNR}_i/10}.
$$

Thus independent 74 dB quantization and 74 dB jitter limits combine to 70.9897 dB, not 74 dB. This does not permit adding arbitrary correlated distortion as noise. For bandpass/IF sampling, use the **analog input frequency**, not the low aliased FFT frequency, in the slope-based jitter expression. A wideband radar waveform requires a corresponding derivative-power/phase-noise analysis rather than blindly substituting its baseband range-bin frequency.

### 21.13 ADC Architecture Comparison and Engineering Applications

| Architecture | How it converts | Main strengths | Main limitations / selection questions |
|---|---|---|---|
| Flash | Approximately $2^N-1$ parallel thresholds plus encoder | Very short decisions, high throughput | Comparator count/loading/power and matching grow rapidly; 8 bits needs 255 ideal thresholds |
| SAR | Hold input; DAC trials and comparator perform binary search | Efficient conversion, low latency, precision/control suitability | Acquisition time, reference drive, DAC matching and settling; N decisions alone do not include acquisition |
| Pipeline | Stages quantize, subtract DAC estimates and amplify residue | High sustained throughput | Multi-stage latency, residue accuracy, calibration and clocking |
| Sigma-delta | Oversample, feed back and shape quantization error; digitally filter/decimate | High useful-band precision, integrated filtering | Bandwidth, filter/group delay, overload/stability and reference/noise limits |
| Dual-slope | Integrate unknown for fixed interval, then reference until return to zero | Precision ratios, rejection of periodic interference | Slow conversions, integrator/reference/zero-detection errors |

These are architectural tendencies, not permanent speed/resolution boundaries. Hybrid converters and digital calibration blur categories. Detailed circuit introductions remain in [Chapter 4](#chapter-4--analog-to-digital-conversion).

For a dual-slope converter, integrating $V_{\mathrm{in}}$ for $T_{\mathrm{int}}$ through resistance $R$ and capacitance $C$ changes output by $-V_{\mathrm{in}}T_{\mathrm{int}}/(RC)$. Opposite reference $V_{\mathrm{ref}}$ de-integrates for $T_{\mathrm{deint}}$ until return to zero, giving $|V_{\mathrm{in}}|T_{\mathrm{int}}=V_{\mathrm{ref}}T_{\mathrm{deint}}$. All voltages are V and times s; $R,C$ cancel ideally. With 20 ms integration, 1 V reference and 7.5 ms de-integration, magnitude is 0.375 V and total integration time is at least 27.5 ms before overhead. This cannot deliver one new independent result every 20 ms in this sequential model.

```mermaid
flowchart LR
    A[Application bandwidth range and latency] --> B[Choose architecture and sample rate]
    B --> C[Budget reference driver noise linearity and clock]
    C --> D[ADC and digital filtering]
    D --> E[Signal processing with stated error budget]
    E --> F[Interpolation DAC and analog filtering if output is needed]
```

**Audio:** a digital player interpolates PCM, drives a DAC and filters images before amplification. Assess audible-band noise/distortion and filter delay, not word length alone. Sigma-delta audio converters use oversampling/shaping but still need analog filtering. A 16-bit ideal full-scale sine's 98.09 dB SQNR is not a claim about an actual codec board's dynamic range or THD+N.

**Sensors:** a slow bridge or temperature measurement may favor SAR or sigma-delta, while dual-slope fits precision integrating instruments. Offset, reference drift, source impedance, mains pickup and acquisition can dominate. A 16-bit 3.3 V span has a 50.354 μV step, but a 1 mV reference-referred systematic error is about 19.86 steps. Averaging can lower independent noise at a bandwidth cost; it does not automatically remove offset or nonlinearity.

**Radar and SDR:** pipeline, SAR and interleaved architectures can serve different IF/baseband bandwidths; architecture choice depends on the actual performance envelope. SFDR matters when a large leakage/blocker masks weak echoes; jitter matters at high analog input frequency; anti-aliasing and reconstruction must account for images and blockers. In an [FMCW receiver](#85-radar-receivers), ADC inputs may be dechirped beat signals rather than the RF carrier itself. In [OFDM/ISAC](#1613-ofdm-radar-and-isac-delay-doppler-and-resolution), DAC images, clipping, clock phase noise and ADC dynamic range affect both communication and sensing. These are engineering connections, not simulated antenna or radar performance results.

### 21.14 MATLAB Demonstrations, Figures and Model Boundaries

Run [communication_examples/dac_adc_performance_demo.m](communication_examples/dac_adc_performance_demo.m) from the project root:

```matlab
run('communication_examples/dac_adc_performance_demo.m')
```

The requested file is in `communication_examples/`; existing MATLAB experiments in `experiments/` remain intact. It uses base MATLAB R2016b+ with local functions and a fixed `rng(121,'twister')` seed. Six figure windows show:

1. Eight-bit midpoint-valued samples and DAC staircase for a 1 kHz, 0.8 V-peak sine sampled at 8 ksample/s; lower-edge unipolar mapping is checked separately.
2. Held output and two-stage RC reconstruction approximation, in time and coherent one-sided amplitude spectra.
3. Four-times zero insertion/windowed-sinc interpolation and high-update-rate DAC image spacing, without re-quantizing interpolated values.
4. Centered error versus input and a histogram for a stratified uniform ramp; this establishes error amplitude statistics, not temporal whiteness.
5. Time-domain total-error SQNR versus 6–16 bits for a coherent sine at 0.999 of full-scale peak, compared with the amplitude-corrected benchmark.
6. Jitter-only synthetic sine SNR versus 1, 10 and 100 ps rms for 0.1, 1 and 5 MHz analog inputs at 20 Msample/s, with no quantization/noise added to that isolated experiment.

**Analog approximation:** staircase points are represented on a grid $F_g=64F_s=512$ ksample/s. For grid interval $T_g=1/F_g$ s, each RC stage uses $a_c=e^{-2\pi f_cT_g}$ and recursion $y[r]=(1-a_c)x[r]+a_cy[r-1]$. This is an exact first-order state update for an input held over a grid interval under the chosen output indexing, used as a fine-grid approximation to the continuous cascade. Cascading sampled stages does not exactly solve the interacting continuous-time stage evolution. Its frequency response $(1-a_c)/(1-a_ce^{-j2\pi f/F_g})$ approaches the analog RC response as the grid becomes finer. The code checks the discrete response against measured synthetic tone ratios and confirms baseband magnitude convergence when grid rate doubles. It does not use `filtfilt`, which would hide causal phase/delay.

**Finite FIR:** the four-times interpolator has 129 Hamming-windowed sinc coefficients, DC gain four and delay 64 high-rate samples = 2 ms. Offline trimming compensates that delay for plots/comparison; a real causal implementation incurs it. Central regions exclude convolution edges and analog startup when computing selected amplitudes. The low-pass model intentionally has passband attenuation and is not a specification-compliant audio filter. Spectra are coherent finite-record peak-amplitude dBV, not measured noise PSD or full spectral ADC metrics. No output files are automatically saved and existing figures/artifacts are not overwritten.

No resistor mismatch, op-amp limits, DAC glitches, thermal/reference noise, actual clock spectrum, ADC calibration or physical converter measurements are implemented. The full-scale error model is illustrative and does not validate device ENOB. Execution/figure status is reported in the update log; source code and independent Python calculations do not by themselves establish successful MATLAB rendering.

### 21.15 Concise Formula Sheet and Worked Examination Questions

| Formula | Meaning, units and conditions |
|---|---|
| $M=2^N$, $\Delta=V_{\mathrm{FS}}/2^N$ | Codes and nominal step V/LSB; $N$ bits |
| $V(k)=V_{\min}+k\Delta$ | Lower-edge mapping; maximum is $V_{\max}-\Delta$ |
| $P(f)=T_se^{-j\pi fT_s}\operatorname{sinc}(fT_s)$ | Unit-height causal hold transform, s |
| $H_{\mathrm{hold}}=P/T_s$ | Dimensionless normalized hold gain |
| Images at $mF_s\pm f_0$ | Tone-image frequencies Hz; integer $m$ |
| $F'_s=LF_s$, $\sum h[r]\approx L$ | Interpolation rate and DC gain; finite filter approximation |
| $\sigma_q^2=\Delta^2/12$ | Centered uniform nonoverloaded error variance, V² |
| $\mathrm{SQNR}\approx6.0206N+1.7609+20\log_{10}(a/A)$ | dB; sine peak $a$, full-scale peak $A$, uniform-error benchmark |
| $\mathrm{OSR}=F_s/(2B)$ | Dimensionless oversampling ratio for useful band B Hz |
| $\mathrm{DNL}_k=(T_{k+1}-T_k)/\Delta-1$ | Code-width error, LSB |
| $\mathrm{INL}_k=(T_k-T_k^{\mathrm{line}})/\Delta$ | Transition deviation, LSB, stated line fit |
| $\mathrm{ENOB}=(\mathrm{SINAD}-1.76)/6.02$ | Conventional full-scale-sine equivalent bits |
| $\mathrm{SNR}_j=-20\log_{10}(2\pi f_{\mathrm{in}}\sigma_t)$ | dB; independent small timing error, Hz and s |
| $\sigma_{t,\mathrm{total}}=\sqrt{\sum_i\sigma_{t,i}^2}$ | Independent jitter contributions, s rms |
| $\lvert V_{\mathrm{in}}\rvert=V_{\mathrm{ref}}T_{\mathrm{deint}}/T_{\mathrm{int}}$ | Ideal dual-slope conversion, V |

1. **Find the step and highest output of an eight-bit, 3.3 V lower-edge DAC.** $\Delta=3.3/256=12.890625$ mV and $V(255)=3.287109375$ V. A separate 3.3 V code does not exist in this convention.
2. **Evaluate code `1010` in the stated four-bit DACs with a 3.2 V reference.** Binary-weighted inverting output is $-3.2(1/2+1/8)=-2$ V. The buffered voltage-mode R–2R ladder gives +2 V. Polarity follows topology, not binary value alone.
3. **Why are R and 2R sufficient?** The terminated right subladder reduces to R, then a series R gives 2R. Equal 2R branches split the Thevenin contribution in half at every stage, yielding binary weights; termination and loading assumptions are essential.
4. **Derive the hold magnitude at Nyquist.** Put $fT_s=1/2$ in $\sin(\pi fT_s)/(\pi fT_s)$: magnitude $2/\pi=0.63662$, attenuation −3.9224 dB. A flat analog low-pass does not invert that droop.
5. **Locate images of a 1 kHz tone sampled at 8 ksample/s.** The first positive pair is $8-1=7$ and $8+1=9$ kHz. The hold zero at exactly 8 kHz leaves both images nonzero.
6. **Budget filtering for a −60 dBc first image.** The raw 7 kHz image relative to 1 kHz is $1/7$, or −16.902 dBc. Require at least 43.098 dB additional relative attenuation, plus implementation margin for other errors.
7. **What does four-times interpolation change?** Update rate becomes 32 ksample/s; 1 kHz hold gain becomes 0.998394 instead of 0.974495. Proper digital filtering suppresses zero-insertion images; original source quantization information is not recovered.
8. **Derive quantization variance for a 1 mV step.** Integrate $u^2/\Delta$ from $-\Delta/2$ to $+\Delta/2$ to get $\Delta^2/12=8.33333\times10^{-8}$ V²; rms is 0.288675 mV. Lower-edge truncation has the same centered variance but four times the total MSE.
9. **Predict 12-bit sine SQNR and the half-amplitude result.** Full-scale benchmark is $6.0206(12)+1.7609=74.0081$ dB. Half peak reduces it by 6.0206 dB, yielding 67.9875 dB, assuming uniform centered error and no overload.
10. **Calculate ENOB for 74 dB SINAD.** $(74-1.76)/6.02=12$ bits using rounded constants. This does not imply a 16-bit ADC has 12-bit static accuracy under all conditions.
11. **Compare SNR and SINAD in the given distortion budget.** Noise $10^{-7}$ relative to unit signal gives 70 dB SNR; adding harmonic power $10^{-6}$ gives 59.5861 dB SINAD and about 9.6057 ENOB. THD is −60 dB; SFDR needs the largest individual spur, not just total harmonic power.
12. **Find DNL and INL for the stated transition data.** With a 1 mV ideal step and actual width 1.2 mV, DNL is +0.2 LSB. A transition 0.3 mV above its chosen reference line has INL +0.3 LSB. Neither is a noise ratio.
13. **Find jitter-only SNR at 100 MHz with 1 ps rms.** $-20\log_{10}(2\pi10^8\times10^{-12})=64.0364$ dB. At 10 MHz it improves by 20 dB; at the same analog frequency merely changing FFT alias placement does not help.
14. **Combine equal 74 dB quantization and jitter limits.** Their equal uncorrelated powers double the total error, lowering SNR to $74-10\log_{10}2=70.9897$ dB. Each individual budget must exceed the desired total.
15. **Calculate dual-slope conversion.** With 1 V reference, 20 ms integration and 7.5 ms return, input magnitude is 0.375 V. Total integration/de-integration is 27.5 ms before reset and other overhead.
16. **Choose an architecture for audio, slow DC and wideband radar.** Audio may favor sigma-delta with suitable filtering/latency; slow DC may favor precision SAR, sigma-delta or dual-slope depending on speed/interference; wideband radar often requires a high-throughput architecture and strong SFDR/jitter budgets. The answer needs actual bandwidth, range, latency and power requirements rather than a universal winner.

### 21.16 Common Misconceptions and Revision

| Misconception | Correction |
|---|---|
| The all-ones DAC code equals its reference | Under lower-edge mapping it is one LSB below the upper boundary |
| Two resistor values make an R–2R ladder automatically accurate | Matching, switches, termination, reference and buffering still matter |
| A DAC inherently produces smooth sample-to-sample lines | The ideal ZOH gives constant intervals; other pulse shapes need explicit models |
| A ZOH removes all images because its zeros occur at update multiples | Neighboring image bands remain and require filtering |
| More interpolated samples create new ADC resolution | They refine waveform generation, not original measurement information |
| Every N-bit ADC has 6.02N + 1.76 dB measured SNR | That is a restricted full-scale-sine quantization benchmark |
| A uniform error histogram proves white noise | Temporal correlation and spectral lines can remain |
| Resolution, accuracy and ENOB are synonyms | They describe code granularity, physical correctness and dynamic sine-equivalent performance |
| Lower THD guarantees better SFDR | THD sums selected harmonics; SFDR uses one largest spur |
| Offset/gain calibration removes all error | Nonlinearity, random noise, drift and dynamic effects remain |
| Jitter depends only on sample rate | The signal's analog slope/input frequency sets its sensitivity |
| A fine discrete grid is a verified analog circuit | It is a numerical approximation with model and discretization limits |

**Revision:** map codes using an explicit span and endpoint convention. Resistor weights establish settled DAC levels; hold pulse shape sets sinc droop and images; digital interpolation and analog filtering manage different image sources. ADC granularity does not establish accuracy. Static errors concern zero, slope and transition linearity; dynamic metrics concern noise, distortion and spurs under specified conditions. Centered uniform quantization yields $\Delta^2/12$ and the full-scale-sine benchmark $6.02N+1.76$ dB; ENOB interprets SINAD against that benchmark. Sampling jitter couples time error to input slope. Choose converters, clocks, references and filters from a complete bandwidth/latency/error budget, then verify hardware separately from educational simulations.


## Lesson 1.23 — Audio DSP: Filtering, Noise Reduction and Compression

Audio DSP processes a sampled waveform to change its spectrum, estimate desired sound or reduce its stored/transmitted representation. These tasks share mathematical tools but have different objectives: a filter modifies components, an enhancer estimates a source from a mixture, and a codec represents a source with fewer bits. Here **compression** means data/source compression, distinct from the [dynamic-range compressor](#73-companding-versus-agc-and-dynamic-range-compression) that adjusts loudness.

Read [sampling](#chapter-3--sampling-theory), [quantization](#chapter-5--quantization), [PCM](#chapter-6--pcm-and-digital-telephony), [Fourier analysis](#mf4-dtft-dft-fft-bins-and-leakage), [Z-domain filters](#mf8-lti-filters-convolution-poles-zeros-and-stability), [predictive speech coding](#74-pcm-dpcm-and-predictive-coding), [channel coding](#lesson-113--error-detection-and-error-correction) and [VoIP](#lesson-118--packet-switching-voip-and-modern-telecommunication-networks) alongside this chapter. [Lesson 1.21](#lesson-121--dacs-reconstruction-filters-and-adc-performance) develops converter/reconstruction limits; this lesson focuses on processing the digital samples.

Unless labeled otherwise, samples are dimensionless normalized amplitudes, $F_s$ is samples/s, time is seconds and frequencies are Hz. A sample sequence can instead represent volts with consistent scaling. Numerical examples are calculations; the laboratory constructs a synthetic harmonic/chirp source, not recorded speech or a measured enhancement benchmark.

### 23.1 Audio Representation, Channels and Raw Bit Rates

A PCM recording consists of regularly spaced sample values for each channel. Bit depth controls representable amplitude values, while sample rate controls the time grid; neither alone specifies perceived quality. Integer PCM needs a signed-code convention and full-scale definition. Floating-point processing provides headroom but does not undo clipping in the ADC or guarantee that a later fixed-range audio file can store every value.

Let $q$ be stored bits/sample/channel and $C$ the number of channels. Each second contains $F_sC$ samples, so the raw payload bit rate and storage for duration $T$ are

$$
R_{\mathrm{PCM}}=F_sqC\quad\mathrm{bit/s},\qquad
S_{\mathrm{bytes}}=\frac{F_sqCT}{8}\quad\mathrm{bytes}.
$$

At 48 ksample/s, 16 bits and stereo ($C=2$), $R=1{,}536{,}000$ bit/s = 1.536 Mbit/s. One minute takes $1536000(60)/8=11{,}520{,}000$ bytes = 11.52 decimal MB. At 16 ksample/s, 16-bit mono the rate is 256 kbit/s; at 48 ksample/s, 24-bit stereo it is 2.304 Mbit/s. File headers, metadata, packet overhead, error correction and padded interface slots are excluded. A 24-bit value sent in a 32-bit interface slot consumes 32 bus bits even though its nominal source precision is 24 bits.

```mermaid
flowchart LR
    A[Microphone and ADC] --> P[PCM samples: rate channels and code convention]
    P --> F[Digital filtering or enhancement]
    F --> C[Source encoder if compression is wanted]
    C --> T[Storage or packet transport]
    T --> D[Source decoder]
    D --> O[Interpolation DAC and analog output]
```

### 23.2 Impulse Response and Convolution from First Principles

For a linear time-invariant (LTI) system, an input impulse $\delta[n]$ produces impulse response $h[n]$. The discrete impulse is one at $n=0$ and zero elsewhere. Any sequence is a weighted sum of shifted impulses, $x[n]=\sum_kx[k]\delta[n-k]$. Linearity scales and sums their responses; time invariance shifts them. Therefore

$$
\boxed{y[n]=(x*h)[n]=\sum_{k=-\infty}^{\infty}x[k]h[n-k]
=\sum_\ell h[\ell]x[n-\ell]}.
$$

$n,k,\ell$ are integer sample indices, $x$ input, $y$ output, $*$ convolution and $h$ dimensionless when input/output share units. This is a weighted sum of delayed samples, not elementwise multiplication of two arrays. Initial stored state is assumed zero; a nonzero initial state contributes its own response.

**Worked example:** $x=[1,2,0]$, $h=[1/2,1/2]$, both starting at index zero. Then $y[0]=0.5$, $y[1]=1+0.5=1.5$, $y[2]=0+1=1$ and $y[3]=0$, giving $[0.5,1.5,1,0]$. A finite record of lengths $N_x,N_h$ has full linear-convolution length $N_x+N_h-1$; cropping it changes what boundary samples are retained. FFT multiplication implements circular convolution unless zero-padding is sufficient for the desired linear result.

### 23.3 FIR Filters and Their Z-Domain Meaning

A causal $M$-tap finite impulse response (FIR) filter computes

$$
y[n]=\sum_{k=0}^{M-1}b_kx[n-k],\qquad
H(z)=\sum_{k=0}^{M-1}b_kz^{-k}.
$$

$b_k=h[k]$ are finite coefficients, $M$ tap count, and complex $z$ is the Z-transform variable; $z^{-1}$ represents one sample delay. With zero initial conditions, transforming each delayed term gives $Y(z)=H(z)X(z)$. Evaluating on the unit circle $z=e^{j\Omega}$ gives frequency response; $j^2=-1$, $\Omega=2\pi f/F_s$ rad/sample.

```mermaid
flowchart LR
    X[Current and delayed input samples] --> D[Tapped delay line]
    D --> M[Multiply each tap by its coefficient]
    M --> S[Sum tap products]
    S --> Y[Output sample]
```

Finite coefficients imply $\sum_k|h[k]|<\infty$, hence bounded-input bounded-output (BIBO) stability in ideal arithmetic. Symmetric taps $b_k=b_{M-1-k}$ produce generalized linear phase, with delay $(M-1)/2$ samples away from response zeros and phase jumps. Not every FIR is linear phase. A 101-tap symmetric filter at 16 ksample/s has delay $50/16000=3.125$ ms. That is waveform delay; block input/output buffering can add more.

For an ideal low-pass cutoff $f_c<F_s/2$, inverse-transforming a rectangular passband yields

$$
h_d[k]=\frac{2f_c}{F_s}\operatorname{sinc}\left(\frac{2f_c}{F_s}(k-D)\right),\qquad D=(M-1)/2,
$$

where $\operatorname{sinc}(u)=\sin(\pi u)/(\pi u)$ and its value at zero is one. The ideal response is infinite; a finite design uses $h[k]=h_d[k]w[k]$ over $0\le k<M$, with a window $w$ and optional normalization to $\sum h[k]=1$. Truncation/windowing creates a transition band and ripple: $f_c$ is a design parameter, not a guarantee of an abrupt pass/stop boundary. The demo uses 101 Hamming-windowed taps and $f_c=3$ kHz at 16 ksample/s.

### 23.4 IIR Feedback, Poles and Stability

An infinite impulse response (IIR) filter commonly uses feedback:

$$
y[n]+\sum_{i=1}^{P}a_i y[n-i]=\sum_{k=0}^{Q}b_kx[n-k],\qquad
H(z)=\frac{\sum_{k=0}^{Q}b_kz^{-k}}{1+\sum_{i=1}^{P}a_iz^{-i}}.
$$

$a_i$ are denominator coefficients with leading coefficient normalized to one, $b_k$ feedforward coefficients, and $P,Q$ denominator/numerator orders. Roots of the reduced denominator are poles; roots of the numerator are zeros. For a **causal rational** transfer, BIBO stability requires every pole strictly inside $|z|=1$, with the causal region of convergence. Exact algebraic cancellations do not guarantee safe internal states in finite precision.

**Example:** $y[n]=0.9y[n-1]+0.1x[n]$ gives $H(z)=0.1/(1-0.9z^{-1})$. Its impulse response is $0.1(0.9)^nu[n]$, with $u[n]$ the unit step. Absolute sum is $0.1/(1-0.9)=1$, so it is stable and unity gain at DC. A unit step from rest approaches $1-0.9^{n+1}$. Replacing 0.9 by 1.01 creates an exponentially growing impulse response and instability. The pole radius sets decay, not the number of decimal places printed in a coefficient.

```mermaid
flowchart LR
    X[Input] --> B[Feedforward products]
    B --> S[Adder]
    S --> Y[Output]
    Y --> D[Stored past outputs]
    D --> A[Feedback products with specified signs]
    A --> S
```

| Property | FIR | IIR |
|---|---|---|
| Impulse response | Finite in its reduced ideal form | Infinite, typically from feedback |
| Stability | Finite taps are BIBO stable | Must check pole locations and implementation |
| Phase | Exact generalized linear phase possible with suitable symmetry | Generally nonlinear phase for causal selective designs |
| Cost for a sharp response | Can require many taps | Often fewer coefficients/states |
| Numerical concerns | Accumulator growth, coefficient rounding, overflow | Those plus pole movement, internal state growth and limit cycles |
| Audio tradeoff | Predictable delay, potentially longer latency | Compact response, phase/ringing and state sensitivity |

Use second-order sections for many higher-order IIR implementations, with scaling and quantized-pole checks. The [MathWorks FIR design guide](https://www.mathworks.com/help/signal/ug/fir-filter-design.html) discusses FIR design tradeoffs; [ST's IIR audio-filter note](https://www.st.com/resource/en/application_note/dm00038862-iir-filter-design-equations-for-sound-terminal-devices-stmicroelectronics.pdf) provides practical difference-equation context.

### 23.5 Low-Pass, High-Pass, Band-Pass and Notch Filters

A low-pass retains low frequencies, a high-pass retains high frequencies, a band-pass retains a specified intermediate band, and a notch rejects a narrow region. Passband ripple, transition width, stopband attenuation and phase/delay are independent design constraints. “Remove frequencies above 3 kHz” is incomplete without the allowed transition and attenuation.

For odd-length symmetric FIR designs with common delay $D$, spectral inversion gives $h_{\mathrm{HP}}[k]=\delta[k-D]-h_{\mathrm{LP}}[k]$. Subtracting two suitable same-delay low-pass designs gives a band-pass, $h_{\mathrm{BP}}=h_{\mathrm{LP},f_2}-h_{\mathrm{LP},f_1}$ for $f_2>f_1$. The subtraction relies on matching phase/delay; arbitrary unrelated filter outputs do not automatically produce the intended band.

Applications include suppressing out-of-band hiss with a low-pass, reducing DC/rumble with a high-pass, isolating a voice measurement band, and rejecting mains hum with a notch. A filter cannot decide that a particular overlapping component is “noise” merely from its frequency. A low-pass also removes wanted high-frequency consonant/music information; a notch removes wanted content near its center.

### 23.6 Deriving and Interpreting a 50 Hz Digital Notch

Set notch frequency $f_0=50$ Hz and $\Omega_0=2\pi f_0/F_s$. Put zeros on the unit circle at $e^{\pm j\Omega_0}$:

$$
B(z)=(1-e^{j\Omega_0}z^{-1})(1-e^{-j\Omega_0}z^{-1})
=1-2\cos\Omega_0\,z^{-1}+z^{-2}.
$$

Place poles at radius $0<r<1$ and the same angles to recover gain away from the notch:

$$
\boxed{H(z)=K\frac{1-2\cos\Omega_0z^{-1}+z^{-2}}
{1-2r\cos\Omega_0z^{-1}+r^2z^{-2}}}.
$$

$K$ is dimensionless. For unity DC gain choose

$$
K=\frac{1-2r\cos\Omega_0+r^2}{2-2\cos\Omega_0}.
$$

At the notch, a numerator factor vanishes; at DC ($z=1$), numerator/denominator with this $K$ give one. The implementation is

$$
y[n]=Kx[n]-2K\cos\Omega_0x[n-1]+Kx[n-2]
+2r\cos\Omega_0y[n-1]-r^2y[n-2].
$$

At $F_s=16000$ samples/s, $\Omega_0=0.0196349541$ rad/sample and $\cos\Omega_0\approx0.99980724$. The demo uses $r=0.999$, so denominator is approximately $1-1.99761487z^{-1}+0.998001z^{-2}$. The exact trigonometric calculation, rather than rounded printed coefficients, defines its center.

For a narrow notch sufficiently separated from DC/Nyquist, the approximate full −3 dB bandwidth is $\mathrm{BW}\approx(1-r)F_s/\pi$. Here it is about 5.093 Hz. Pole-envelope time constant is $\tau=-1/(F_s\ln r)\approx62.469$ ms. Larger $r$ narrows rejection but lengthens ringing/settling and increases sensitivity to coefficient precision and frequency drift. These approximations do not replace measuring the actual normalized frequency response, especially near DC. Startup transients mean a finite filtered sine does not disappear instantly; exact mathematical steady-state rejection does not promise infinite hardware attenuation.

```mermaid
flowchart LR
    A[Noisy audio plus nominal 50 Hz hum] --> N[Stable biquad: zeros at hum angle]
    N --> Y[Hum attenuated with finite settling]
    C[Actual hum drift and coefficient precision] -.-> N
    W[Wanted audio near 50 Hz is also affected] -.-> Y
```

### 23.7 Desired Signal, Noise and What Filtering Cannot Infer

Write $y[n]=s[n]+v[n]$, with desired source $s$, unwanted additive component $v$ and observation $y$. “Noise” is defined by the application: a fan, a second speaker or a musical note may be unwanted in one task and desired in another. Clipping, reverberation and echo are not all adequately modeled as independent white additive noise.

A Gaussian amplitude distribution does not itself imply temporal whiteness; white noise has uncorrelated samples/flat power spectrum under the stated model. Stationary noise has time-invariant statistics over the analysis assumption, whereas real noise often changes. A fixed linear frequency-selective filter works best when desired/noise spectra separate. If both occupy the same time-frequency region, attenuating that region changes both; an estimator needs additional assumptions or information.

A reference-error ratio can be defined when a clean reference is available:

$$
\mathrm{SNR}_{\mathrm{ref}}=10\log_{10}\frac{\sum_{n\in\mathcal I}s[n]^2}
{\sum_{n\in\mathcal I}(\widehat s[n]-s[n])^2}.
$$

$\widehat s$ is the processed estimate, $\mathcal I$ the chosen aligned evaluation interval and sums are squared normalized amplitude. This counts residual noise **and** processing distortion. Report alignment, transients, scaling and intervals; a delay error alone can worsen it. A higher ratio does not establish better intelligibility or perceived sound, and a lower output noise level can conceal loss of the desired signal. The demo prints calculated values only when executed and performs no listening assessment.

### 23.8 From the FFT to the Short-Time Fourier Transform

An FFT of a whole recording loses explicit event timing. For a local description, take overlapping windowed frames and Fourier transform each. For frame index $m$, hop $R$ samples, window length $M$ samples and FFT length $N_F\ge M$,

$$
X[m,k]=\sum_{n=0}^{M-1}y[n+mR]w[n]e^{-j2\pi kn/N_F},\qquad 0\le k<N_F.
$$

$w[n]$ is a dimensionless analysis window, $k$ a frequency-bin index, and $X$ has sample-amplitude units under this unnormalized transform. Bin frequency is $f_k=kF_s/N_F$ Hz before negative-frequency interpretation. Frame-center time is approximately $(mR+(M-1)/2)/F_s$ s under this indexing; other padding/centering conventions must be stated.

```mermaid
flowchart LR
    X[Audio samples] --> F[Overlapping frames]
    F --> W[Multiply by analysis window]
    W --> D[FFT of each frame]
    D --> S[Complex time-frequency coefficients]
    S --> V[Magnitude or power display: spectrogram]
    S --> P[Time-varying spectral processing]
```

A **spectrogram** conventionally displays magnitude squared versus time and frequency, often as $10\log_{10}$ of normalized power. A magnitude display $20\log_{10}|X|$ is equivalent after consistent normalization; state the reference. It is not automatically a calibrated power spectral density (PSD). The demo displays log magnitudes normalized by window sum with a fixed color range; it does not label them physical dB SPL or calibrated PSD.

### 23.9 Windows, Leakage and Time-Frequency Resolution

Observing a finite record multiplies the ideal sequence by a window. Multiplication in time convolves spectra, spreading energy into a main lobe and sidelobes. A sinusoid off the FFT grid leaks even when its physical frequency is perfectly constant. FFT zero-padding samples that same windowed spectrum more densely; it does not lengthen the observation or resolve arbitrarily close tones.

| Window | Useful property | Tradeoff |
|---|---|---|
| Rectangular | Narrow central lobe for a given record | Strong sidelobes for off-grid/discontinuous boundaries |
| Periodic Hann, $0.5-0.5\cos(2\pi n/M)$ | Smooth edge behavior and lower sidelobes | Wider main lobe; amplitude/noise normalization needed |
| Hamming, e.g. $0.54-0.46\cos[2\pi n/(M-1)]$ | Different sidelobe/main-lobe compromise | Not interchangeable with Hann in reconstruction assumptions |
| Square-root periodic Hann | Analysis/synthesis pair whose product is Hann | Needs appropriate overlap and boundary coverage |

Periodic and symmetric endpoint conventions differ; state the actual array formula. A tone amplitude estimate uses coherent window gain $\sum_nw[n]$ under appropriate conditions; PSD estimation also needs $\sum_nw[n]^2$ and sample rate. Peak FFT-bin amplitude is not integrated SNR.

A window duration $T_w=M/F_s$ s sets an actual observation scale; FFT-bin spacing is $\Delta f=F_s/N_F$. At 16 ksample/s, $M=N_F=512$ gives $T_w=32$ ms and $\Delta f=31.25$ Hz. Hop 128 gives an 8 ms frame step, **not** 8 ms independent time resolution. A 128-sample window lasts 8 ms with 125 Hz spacing; 1024 samples last 64 ms with 15.625 Hz spacing. Longer windows resolve sustained close frequencies better but smear onsets; shorter windows localize transients but broaden spectral structure. Two-tone resolvability also depends on the window lobe, amplitudes and noise, not bin spacing alone.

### 23.10 Inverse STFT and Overlap-Add Reconstruction

For $N_F=M$, inverse FFT of an unchanged frame gives $u_m[n]=y[n+mR]w[n]$. Apply synthesis window $g[n]$, add the shifted frames and divide by their accumulated overlap weight:

$$
\widehat y[q]=\frac{\sum_m g[q-mR]u_m[q-mR]}
{\sum_m w[q-mR]g[q-mR]}.
$$

$q$ is the absolute output sample index; windows/frames are zero outside their support. Substitution cancels the common factor $y[q]$, proving exact unchanged-spectrum reconstruction wherever the denominator is nonzero, within floating-point roundoff. If the overlap product sum is constant, one constant normalization suffices (COLA); samplewise normalization allows more general nonzero-overlap cases. Padding and tail coverage matter as much as the interior identity. See [AudioLabs' inverse-STFT derivation](https://www.audiolabs-erlangen.de/resources/MIR/FMP/C2/C2_STFT-Inverse.html) and [MathWorks `istft` reconstruction conventions](https://www.mathworks.com/help/signal/ref/istft.html).

The lab implements this directly with $w=g=\sqrt{\text{periodic Hann}}$, $M=512$, $R=128$, leading/trailing padding and division by the actual sum of $w^2$. It therefore works without toolbox `stft`/`istft`. Modifying frame spectra generally changes the signal and may make the spectra mutually inconsistent; perfect inversion of unchanged coefficients does not prove artifact-free enhancement. Keep conjugate symmetry for real audio; arbitrary asymmetric edits can produce complex inverse-FFT samples.

### 23.11 Spectral Subtraction and Noise Estimation

Within a frame/bin, $Y=S+V$. Expanding magnitude squared gives

$$
|Y|^2=|S|^2+|V|^2+2\Re\{SV^*\}.
$$

$*$ denotes complex conjugation here, $\Re$ real part. If desired/noise coefficients are uncorrelated and zero-mean under the model, the cross term vanishes **in expectation**, not for every realized frame. This motivates estimating desired power by subtracting a noise-power estimate from observed power.

If $\mathcal N$ is a known noise-only frame set of size $J$, estimate

$$
\widehat P_v[k]=\frac1J\sum_{m\in\mathcal N}|Y[m,k]|^2.
$$

These are frame-coefficient power estimates, not necessarily normalized PSD. With over-subtraction factor $\alpha\ge0$ and floor factor $\beta\ge0$, define

$$
\widetilde P_s[m,k]=\max\left(|Y[m,k]|^2-\alpha\widehat P_v[k],\ \beta\widehat P_v[k]\right),
$$

$$
G[m,k]=\min\left(1,\sqrt{\frac{\widetilde P_s[m,k]}{\max(|Y[m,k]|^2,\varepsilon)}}\right),\qquad
\widehat S[m,k]=G[m,k]Y[m,k].
$$

$G$ is dimensionless amplitude gain and $\varepsilon>0$ is a numerical power floor in matching units. Capping at one prevents boosting bins where the noise-relative floor exceeds observed power. Noisy phase is retained. Amplitude subtraction and power subtraction are different algorithms: do not subtract amplitude from a power spectrum. [Boll's original spectral-subtraction paper](https://course.ece.cmu.edu/~ece491/homework/Boll79.pdf) establishes the stationary-noise/nonspeech-estimation context; the displayed clipped power-gain version specifies this lesson's educational variant.

```mermaid
flowchart LR
    Y[Noisy audio STFT] --> P[Observed magnitude-squared]
    N[Noise-only frames or tracked noise model] --> E[Estimate noise power]
    E --> S[Subtract scaled noise and apply floor]
    P --> S
    S --> G[Bounded amplitude gain]
    Y --> A[Apply gain to complex noisy coefficients]
    G --> A
    A --> I[Inverse STFT and overlap normalization]
    I --> O[Estimated audio]
```

**Numerical example:** observed power is 10 and estimated noise power is 4 in common arbitrary squared units. With $\alpha=1.5$, $\beta=0.02$, residual estimate is $\max(10-6,0.08)=4$; amplitude gain is $\sqrt{4/10}=0.632456$. If observed power is 1 with the same noise estimate, the floor yields 0.08 and gain $\sqrt{0.08}=0.282843$. These are algorithm outputs, not true desired-power measurements.

A stationary estimate can become wrong when a fan changes speed or speech enters the “noise-only” interval. A recursive estimator $\widehat P_v[m,k]=\lambda\widehat P_v[m-1,k]+(1-\lambda)|Y[m,k]|^2$ with $0\le\lambda<1$ can track noise **only with a suitable update/speech-presence policy**; unconditional updates absorb desired speech into the noise model. Fast updates react but fluctuate; slow updates lag. Voice-activity detection, minimum-statistics methods and more advanced estimators need their own assumptions.

Random isolated residual peaks can appear and disappear as subtraction clips adjacent bins: **musical noise**. Smoothing gains/noise estimates and retaining a spectral floor can reduce some artifacts but leave more background noise or smear desired detail. Over-subtraction may attenuate weak speech, and reusing noisy phase limits reconstruction. No one setting of $\alpha,\beta$ guarantees intelligibility or a fixed SNR improvement across signals.

### 23.12 Wiener Filtering as a Minimum-MSE Estimator

For one stationary frequency/bin, let $Y=S+V$ with uncorrelated desired/noise powers $P_s=E[|S|^2]$ and $P_v=E[|V|^2]$. Seek a complex scalar gain $G$ minimizing $E[|S-GY|^2]$. Independence is stronger than required here; zero cross-correlation suffices for this second-order expression.

$$
\begin{aligned}
J(G)&=P_s-G^*P_s-GP_s+|G|^2(P_s+P_v),\\
\frac{\partial J}{\partial G^*}&=-P_s+G(P_s+P_v)=0,\\
\boxed{G_{\mathrm W}=\frac{P_s}{P_s+P_v}=\frac{\xi}{1+\xi}},\qquad \xi=P_s/P_v.
\end{aligned}
$$

Powers use matching units, $\xi$ is the linear a priori SNR, and the resulting gain is real between zero and one. With $P_s=9$, $P_v=1$, $G=0.9$; residual MSE is $P_sP_v/(P_s+P_v)=0.9$ in those squared units. At equal powers, $G=0.5$: the estimator trades desired-signal attenuation against noise reduction. It does not recover the exact original waveform from an ambiguous mixture.

Practical spectral Wiener filters estimate time-varying $P_s,P_v$; estimation bias, causal delay and speech nonstationarity weaken ideal optimality. A full time-domain Wiener filter solves correlation equations and may have constraints absent from this per-bin gain. The demo implements spectral subtraction, not a purported optimum Wiener enhancer.

### 23.13 Lossless Compression and Predictive Residual Coding

Lossless source coding reconstructs exactly the original **digital sample words**; it cannot recover pre-ADC detail. Redundant PCM values can be predicted and residuals encoded more economically. For an integer first-difference predictor,

$$
\widehat x[n]=x[n-1],\qquad r[n]=x[n]-x[n-1],\qquad
x[n]=r[n]+x[n-1].
$$

Transmit the first sample/reset state and signed residuals without quantizing them. With exact integer arithmetic and matching state, the decoder recovers every sample. A source $[100,103,105,104]$ becomes first sample 100 plus residuals $[3,2,-1]$. An unsigned word cannot directly represent every signed residual, and two signed $q$-bit samples can differ by as much as $2^q-1$, requiring additional range. Smaller typical residuals do not imply every residual fits fewer fixed bits.

```mermaid
flowchart LR
    X[Integer PCM words] --> P[Exact integer predictor]
    P --> R[Signed residual without quantization]
    R --> E[Lossless entropy code plus model/reset metadata]
    E --> D[Entropy decoder]
    D --> A[Add matching predictor]
    A --> O[Original PCM words exactly]
```

An entropy coder exploits residual probabilities; predictor coefficients, frame headers, channel decorrelation and reset state also cost bits. [FLAC's format documentation](https://xiph.org/flac/format.html) describes predictive residual coding and Rice coding in a real lossless format. This chapter's first-difference/cumulative-sum example is not a FLAC encoder. Unpredictable/noise-like PCM may compress poorly or expand after metadata. Lower empirical residual entropy is a diagnostic, not a measured file-size ratio or a guaranteed saving.

Contrast with [DPCM](#74-pcm-dpcm-and-predictive-coding): quantizing residuals makes the representation lossy, and predictor synchronization should then use reconstructed samples. “Predictive” does not automatically mean lossless or lossy; the residual representation and state rules decide.

### 23.14 Entropy, Huffman Coding and Real Bit Counts

For discrete symbol probabilities $p_i$, symbol information is $-\log_2p_i$ bits and mean information is Shannon entropy

$$
\boxed{H=-\sum_{i:p_i>0}p_i\log_2p_i}\quad\mathrm{bits/symbol}.
$$

Here $i$ indexes symbols, $\sum_i p_i=1$, and the zero-probability contribution is defined by its zero limit. Equiprobable $K$ symbols give $H=\log_2K$; a constant symbol has $H=0$ for the known source model. A 16-bit sample alphabet does not imply 16 bits of entropy in every recording. Dependence over time matters: empirical **marginal** symbol entropy need not equal the source's entropy rate. The source-coding interpretation comes from [Shannon's original communication theory](https://www.nokia.com/bell-labs/publications-and-media/publications/a-mathematical-theory-of-communication/).

Huffman coding repeatedly merges the two least-probable symbols/subtrees, producing a binary prefix code with shorter words for more likely symbols. Prefix-free means no full codeword prefixes another, permitting unique sequential parsing. For a known memoryless alphabet with a suitable binary Huffman code, $H\le\overline\ell<H+1$ bits/symbol in the usual nondegenerate setting, where $\overline\ell=\sum_i p_i\ell_i$ and $\ell_i$ is codeword length. Model signaling and finite frames add overhead; coding blocks or arithmetic/range coding can approach entropy differently.

**Worked tree:** probabilities $[1/2,1/4,1/8,1/8]$ merge $1/8+1/8=1/4$, then $1/4+1/4=1/2$, then the two halves. One code is `0`, `10`, `110`, `111`; $H=0.5(1)+0.25(2)+2(0.125)(3)=1.75$ bits/symbol, equal to average length. Eight symbols with counts $[4,2,1,1]$ need 14 coded bits instead of 16 fixed two-bit symbols **before codebook/framing cost**. Four equally probable symbols would instead need two bits/symbol and gain nothing from a variable-length code.

The MATLAB empirical entropy function counts exact observed integer symbols, normalizes their frequencies and computes the sum; it never reports an arbitrary floating-point audio histogram as if it were a codec. It also demonstrates an exact toy prefix-code encode/decode, separate from the PCM residual path.

### 23.15 Lossy Audio Coding and Psychoacoustic Masking

Lossy compression intentionally discards/reduces information to meet a rate, distortion or perceptual target. It can predict samples, transform blocks, quantize coefficients and entropy-code the results; the decoder reconstructs an approximation. Lower bit rate alone is not proof of acceptable quality. Lossless entropy coding can be a stage **inside** a lossy codec after quantization.

**Masking** means a sound can make another sound/noise less perceptible under specified listening conditions. Simultaneous masking acts across nearby auditory frequency regions; temporal masking concerns nearby times, with forward/backward effects depending on conditions. Perceptual encoders estimate tolerable coding error and allocate bits accordingly. Masking is not a guarantee that any tone below a stronger tone is inaudible; auditory bands, level, temporal structure, listeners and playback matter. Transients complicate long-block coding because quantization error can spread before an attack (**pre-echo**).

```mermaid
flowchart LR
    X[Audio blocks] --> T[Transform or prediction analysis]
    X --> P[Perceptual and transient model]
    P --> B[Rate and distortion allocation]
    T --> Q[Quantize representation]
    B --> Q
    Q --> E[Entropy code and metadata]
    E --> D[Decode inverse quantization and synthesis]
    D --> O[Approximate audio]
```

| Property | Lossless compression | Lossy compression |
|---|---|---|
| Sample recovery | Exact original digital words | Approximate waveform |
| Main leverage | Statistical redundancy, prediction and reversible coding | Redundancy plus controlled information loss |
| Quantization of original information | No additional lossy step | Usually a central rate/distortion control |
| Typical behavior | Data-dependent size, no guaranteed shrinkage | Adjustable target rate/quality with artifacts possible |
| Fit | Archiving, analysis, repeated exact interchange | Constrained-rate streaming/communication |
| Shared tools | Prediction and entropy coding can appear in both | Transform/predictive choices do not alone determine losslessness |

### 23.16 DCT, MDCT and Lapped Transform Reconstruction

The orthonormal type-II discrete cosine transform (DCT) of $M$ real samples is

$$
C[k]=\gamma_k\sum_{n=0}^{M-1}x[n]\cos\left[\frac{\pi}{M}(n+1/2)k\right],\quad 0\le k<M,
$$

where $\gamma_0=1/\sqrt M$ and $\gamma_k=\sqrt{2/M}$ for $k>0$. The cosine rows are orthonormal: their pairwise inner products are zero for unequal rows and one for the same row after these scalings. Thus with transform matrix $A$, $C=Ax$, $A^TA=I$, inverse $x=A^TC$ and energy conservation $\sum x[n]^2=\sum C[k]^2$. The transform itself is invertible; dropping/quantizing coefficients causes loss. Smooth/correlated blocks can concentrate energy in relatively few coefficients, but white noise need not.

For the modified DCT (MDCT), take overlapping **2K-sample** blocks with hop $K$ and produce $K$ real coefficients per block. A conventional unnormalized definition is

$$
C_m[k]=\sum_{n=0}^{2K-1}x[n+mK]w[n]
\cos\left[\frac\pi K(n+1/2+K/2)(k+1/2)\right],\quad0\le k<K.
$$

$m$ is block index, $n$ within-block index, $k$ coefficient index and $w$ the analysis window. An individual block is not invertible from only $K$ values. Matching inverse transform, window and 50% overlap cancel the designed time-domain aliasing across adjacent blocks (TDAC); it is not ordinary alias removal from an under-sampled analog signal.

For the matching synthesis $\widetilde x_m[n]=(2/K)w[n]\sum_k C_m[k]\cos[\cdots]$ plus overlap-add, a standard symmetric sine window is $w[n]=\sin[\pi(n+1/2)/(2K)]$. It satisfies the Princen–Bradley condition $w[n]^2+w[n+K]^2=1$ for $0\le n<K$. Together with the matched transform/overlap conventions and boundary handling, this enables perfect reconstruction of unmodified coefficients. The squared-window condition alone does not make an arbitrary transform invertible. Padding or startup/end rules supply the neighboring blocks at boundaries.

MDCT-style lapped coding is used in the transform portion of [Opus, RFC 6716](https://www.rfc-editor.org/rfc/rfc6716.html); actual codec modes, scaling, allocation and windows require its specification. The demonstration is an STFT enhancer and arithmetic example, **not** an MDCT audio codec or Opus implementation.

### 23.17 Coefficient Quantization and Adaptive Bit Allocation

For transform coefficient $C_k$ and step $\Delta_k$ in matching amplitude units, uniform scalar quantization might transmit integer $q_k=\operatorname{round}(C_k/\Delta_k)$ and reconstruct $\widehat C_k=q_k\Delta_k$. Ties, clipping and scale-factor transmission must be defined in a real encoder. For centered nonoverloaded approximately uniform quantization error, $E[(C_k-\widehat C_k)^2]\approx\Delta_k^2/12$. This assumption can fail for sparse/small coefficients; it is not a universal perceptual-distortion law.

For an orthonormal block transform, Parseval's identity gives

$$
\sum_n(x[n]-\widehat x[n])^2=\sum_k(C_k-\widehat C_k)^2.
$$

Consequently a step schedule controls time-domain squared error as well as coded symbol distributions. MDCT/lapped systems require their own normalization/overlap accounting rather than copying a nonoverlapped DCT block formula blindly.

An idealized high-rate allocation assigns $b_k$ bits to coefficient/band $k$ with error model $D_k\approx c_k2^{-2b_k}$, where $c_k$ is a positive variance/scale factor in squared amplitude units. Minimize $\sum_k w_kD_k$ subject to $\sum_k b_k\le B_{\mathrm{bits}}$; $w_k>0$ are dimensionless importance weights. In a continuous interior solution, differentiate the Lagrangian:

$$
-2\ln2\,w_kc_k2^{-2b_k}+\lambda=0
\quad\Rightarrow\quad
b_k=\frac12\log_2\left(\frac{2\ln2\,w_kc_k}{\lambda}\right).
$$

$\lambda>0$ enforces the total bit budget. Clip negative allocations to zero and apply integer, framing and codec constraints afterward. Larger weighted variance gets more bits in this simplified model; a perceptual encoder can choose weights/thresholds from masking and transient information. Entropy-coded lengths, scale factors and side information mean the actual rate is not simply this continuous sum.

**Worked scalar example:** $C=0.73$, $\Delta=0.1$ gives $q=7$, reconstruction 0.7 and error 0.03, whose square is 0.0009. Halving the step approximately quarters model error variance (about 6.02 dB reduction) but generally needs more rate. A four-times larger weighted scale $w_kc_k$ gets one extra bit in the unconstrained interior formula, because $\tfrac12\log_2 4=1$.

### 23.18 Source Coding, Channel Coding and Neural Enhancement

**Source coding** reduces representation redundancy or accepts controlled source distortion. **Channel coding** adds structured redundancy to detect/correct transmission errors. An entropy code can make compressed data sensitive to bit errors; an outer framing/error-control design protects delivery. Source bit rate, transport overhead, FEC rate and line modulation remain separate layers.

```mermaid
flowchart LR
    A[PCM audio] --> S[Source codec: fewer representation bits]
    S --> P[Packetization and framing]
    P --> C[Channel error-control code if used]
    C --> M[Modulation and physical link]
    M --> D[Demodulation and channel decoding]
    D --> R[Depacketization and source decoding]
    R --> O[Audio output]
```

A neural speech enhancer learns parameters that map a noisy waveform or time-frequency representation to an estimated desired signal, mask, complex spectrum or latent representation. Training can use paired clean/noisy examples, other supervision or self-supervised objectives; deployment assumptions depend on the actual model. A learned prior can help distinguish overlapping sources that a fixed frequency cutoff cannot separate, but can suppress quiet speech, create artifacts or fail on unfamiliar noises, accents, microphones and reverberation.

```mermaid
flowchart LR
    Y[Noisy audio] --> F[Waveform or STFT features]
    F --> N[Trained causal or noncausal neural estimator]
    N --> S[Predicted mask spectrum or waveform]
    S --> O[Synthesis and output]
    C[Training distribution and loss function] -.-> N
    R[Latency memory and compute budget] -.-> N
```

Causal models use available past/present samples; lookahead models incur additional delay. Objective signal metrics, perceptual listening tests, robustness, compute and privacy requirements need separate evaluation. The [Microsoft DNS Challenge research](https://www.microsoft.com/en-us/research/publication/the-interspeech-2020-deep-noise-suppression-challenge-datasets-subjective-testing-framework-and-challenge-results/) provides a primary example of real-time single-channel enhancement evaluation emphasizing subjective quality. No neural model is trained, benchmarked or assigned an invented improvement here.

### 23.19 Real-Time MCU and FPGA Considerations

For a direct $M$-tap mono FIR at $F_s$ samples/s, roughly $MF_s$ coefficient multiplications/s are needed before symmetry optimizations. The demo's $M=101$, $F_s=16000$ gives 1.616 million tap multiplications/s. A biquad uses about five coefficient multiplications/output in a usual normalized form, or 80000/s at that rate, with feedback state dependencies. This is operation counting, not a measured MCU throughput comparison.

At STFT hop $R=128$, $F_s=16000$, there are 125 frames/s and 8 ms between frame arrivals. A 512-point FFT scales as $O(512\log_2 512)$ arithmetic, plus inverse FFT, gain estimation, buffering and memory movement; the big-O expression is not an exact instruction count. Meeting an 8 ms processing deadline does not mean only 8 ms total latency: collecting a frame, window centering/lookahead, peripherals and output buffers also contribute.

MCUs need DMA/double-buffering, interrupt budgeting, cache/memory behavior, state continuity and explicit underrun policy. Fixed-point FIR accumulation can grow as $|y[n]|\le\max|x|\sum_k|b_k|$; select accumulator width, rounding and saturation from that bound. IIR state ranges can exceed output range, and coefficient quantization can move near-unit-circle poles. Test quantized transfer functions, zero-input limit cycles and overload recovery.

FPGAs can pipeline/multiply in parallel using DSP slices and block RAM, but feedback timing, memory bandwidth and sample-valid alignment constrain architectures. A block FFT engine needs scheduling across channels, bit-growth/scale management and overlap buffers. Clock-domain crossings and reset state must be designed, not assumed away. Neural inference adds weight/activation memory and MAC requirements; small models still need measured worst-case latency and power. This laboratory uses double precision and offline frame processing, not real-time MCU/FPGA synthesis or timing closure.

### 23.20 Reproducible MATLAB Laboratory and Its Limits

Run [communication_examples/audio_dsp_demo.m](communication_examples/audio_dsp_demo.m):

```matlab
run('communication_examples/audio_dsp_demo.m')
```

Base MATLAB R2016b+ is sufficient; no Signal Processing Toolbox is required. The default four-second, 16 ksample/s signal begins with 0.4 s of exact clean silence, then adds smooth-envelope harmonics and a chirp. Fixed `rng(123,'twister')` adds Gaussian samples of standard deviation 0.06 normalized amplitude and a 50 Hz sinusoid of peak 0.05. Floating-point mixtures are not clipped to a file range. An optional local WAV input uses `audioread` and arithmetic channel downmixing; a valid noise-only interval must then be selected explicitly.

Experiments include independent FIR low-pass and causal notch paths; coherent-gain-normalized whole-record FFT views; explicit STFT with matching inverse; stationary noise estimation from known noise-only frames; clipped/floored power spectral subtraction; and exact bitrate, entropy, predictive residual and toy Huffman calculations. Six figure windows show waveforms, filter responses, FFTs, clean/noisy/processed spectrograms, short/long window comparisons and subtraction gain/output. Spectrograms use a consistent log-magnitude color range rather than calibrated acoustic units. The notch plot marks the analytical 50 Hz zero, which a sampled frequency grid may miss.

The unchanged-spectrum STFT round trip is asserted, as are FIR symmetry/DC gain, stable notch poles and its algebraic zero, real-signal conjugate symmetry, bounded subtraction gains, exact integer residual recovery, 1.75-bit toy entropy and exact prefix decoding. Error-ratio outputs are measured on the constructed arrays over the documented active interval; the FIR view compensates its known delay offline and excludes invalid trailing samples. Causal notch startup is retained in waveform plots and the evaluation interval starts later. The subtraction path operates directly on noisy audio, not silently on a delay-shifted FIR result.

No external audio download, microphone capture, automatic playback or output file is used. There is no speech-recognition/intelligibility test, listening score, real codec compression ratio, bit-exact FLAC/Opus, neural inference, hardware or real-time deployment test. Imported recordings require revised sample-rate/cutoff and noise-estimation choices as appropriate. Simulation and rendering execution status belongs in the update log; the presence of figure commands does not mean they ran.

The standalone illustration below was generated and checked with an independent Python/NumPy/SciPy calculation. It shows analytical filter responses and a separate synthetic-noise record; it is not an output from executing the MATLAB script and has no listening-quality interpretation.

![Analytical notch/FIR responses and synthetic noisy versus spectral-subtraction spectrograms](communication_examples/audio_dsp_reference_figures.png)

### 23.21 Formula Sheet and Solved Examination Questions

| Formula | Meaning and assumptions |
|---|---|
| $R=F_sqC$ | Raw PCM bit/s; stored bits $q$, channel count $C$ |
| $y[n]=\sum_kh[k]x[n-k]$ | LTI zero-state convolution |
| $H_{\mathrm{FIR}}(z)=\sum_{k=0}^{M-1}b_kz^{-k}$ | M finite taps; finite coefficients imply BIBO stability |
| $H_{\mathrm{IIR}}(z)=B(z)/A(z)$ | Causal rational stability requires reduced poles inside unit circle |
| $D=(M-1)/(2F_s)$ | Symmetric FIR group delay in seconds |
| $\Omega_0=2\pi f_0/F_s$ | Notch angle rad/sample |
| $\mathrm{BW}\approx(1-r)F_s/\pi$ | Approximate narrow-notch width Hz; inspect actual response |
| $\tau=-1/(F_s\ln r)$ | Pole-envelope decay time in s |
| $T_w=M/F_s$, $\Delta f=F_s/N_F$, $T_h=R/F_s$ | Window duration, FFT grid spacing and hop duration; different quantities |
| $\widehat P_v[k]=J^{-1}\sum_{m\in\mathcal N}\lvert Y[m,k]\rvert^2$ | Noise-only frame-power estimate in matching coefficient units |
| $G_{\mathrm W}=P_s/(P_s+P_v)$ | Scalar minimum-MSE gain for uncorrelated additive signal/noise |
| $r[n]=x[n]-x[n-1]$ | First-difference residual; exact when represented without loss |
| $H=-\sum_i p_i\log_2p_i$ | Entropy bits/symbol, not automatically entropy rate |
| $\overline\ell=\sum_i p_i\ell_i$ | Mean coded bits/symbol before metadata |
| $\widehat C_k=\Delta_k\operatorname{round}(C_k/\Delta_k)$ | Example scalar transform quantizer, with specified range/ties |
| $D_k\approx c_k2^{-2b_k}$ | High-rate error model for illustrative bit allocation |

1. **Find 48 kHz, 16-bit stereo PCM rate and one-minute storage.** $48000(16)(2)=1.536$ Mbit/s and $1.536\times10^6(60)/8=11.52$ decimal MB, excluding headers. Compression ratio cannot be inferred from this raw rate alone.
2. **Convolve $[1,2,0]$ with $[0.5,0.5]$.** The four full-convolution values are $[0.5,1.5,1,0]$ by summing overlapping products. Elementwise multiplication would give a different operation and length.
3. **Derive the two-tap FIR transfer.** For $y[n]=0.5x[n]+0.5x[n-1]$, $H(z)=0.5(1+z^{-1})$. At DC its gain is one; at $z=-1$ it is zero, rejecting the alternating Nyquist sequence.
4. **Is $y[n]=0.9y[n-1]+0.1x[n]$ stable?** Yes: its pole is 0.9 and its causal impulse absolute sum is one. A unit input settles to one, with zero-state response $1-0.9^{n+1}$.
5. **Calculate 101-tap FIR delay at 16 ksample/s.** Symmetry gives 50 samples = 3.125 ms. Removing this delay offline for a plot does not remove real-time latency.
6. **Design the notch angle and pole radius interpretation.** At 16 ksample/s, 50 Hz gives $\Omega_0=\pi/160\approx0.019635$ rad/sample. Zeros at that unit-circle angle reject the steady tone; radius 0.999 gives stable poles and approximately 5.093 Hz bandwidth.
7. **How long does that notch ring?** $\tau=-1/[16000\ln(0.999)]\approx62.469$ ms. Narrowing by increasing the radius extends decay; immediate hum disappearance at startup is not predicted.
8. **Compare 128-, 512- and 1024-sample windows.** At 16 ksample/s they span 8, 32 and 64 ms. With FFT length equal to window length their grids are 125, 31.25 and 15.625 Hz. Longer windows improve frequency discrimination but smear transients; zero-padding a short window does not give it the long window's resolving power.
9. **What proves unchanged-spectrum STFT inversion?** Inverse FFT returns $y[q]w[q-mR]$ per frame. Multiply by $g$, sum and divide by $\sum_mwg$; the shared $y[q]$ cancels wherever overlap weight is nonzero. Cover the ends with valid padding.
10. **Compute subtraction gain for power 10, noise 4 and $\alpha=1.5$, $\beta=0.02$.** Residual power is 4 and gain is $\sqrt{0.4}=0.632456$. The estimator retains noisy phase and does not prove the true source power was four.
11. **Why might subtraction produce musical noise?** Random estimation errors and binwise clipping leave isolated moving residual tones. Smoothing/floors trade artifact reduction for residual noise or signal smearing; more subtraction is not always better.
12. **Derive Wiener gain for signal/noise powers 9 and 1.** Minimize the expanded quadratic MSE: $G=9/(9+1)=0.9$. MSE is $9(1)/10=0.9$; attenuation and estimation error remain.
13. **Recover a predictive lossless sequence.** With initial 100 and residuals $3,2,-1$, successive additions give 103,105,104. Quantizing or overflowing a residual invalidates exact recovery; decoder state must match.
14. **Compute entropy and Huffman length for $[1/2,1/4,1/8,1/8]$.** Entropy is 1.75 bits/symbol. Prefix words `0`, `10`, `110`, `111` have the same mean length; eight symbols in a 4:2:1:1 ratio use 14 bits before codebook/framing.
15. **Is transform coding necessarily lossy?** No: an invertible DCT preserves its block before finite-precision/quantization losses. Dropping or quantizing information generally makes the reconstruction approximate. MDCT relies on matched overlapping blocks, not independent inversion of one half-sized coefficient block.
16. **What makes the sine MDCT window suitable?** For a $2K$ block, $w[n]^2+w[n+K]^2=1$. With the matched transform, synthesis normalization, symmetry, 50% overlap and boundaries, adjacent time-domain alias terms cancel.
17. **Quantize a coefficient 0.73 with step 0.1.** Nearest integer index is seven; reconstruction is 0.7, error 0.03 and squared error 0.0009. Scale/index entropy and side information determine actual coded rate.
18. **A band has four times larger weighted variance. How does ideal interior allocation change?** The continuous formula gives $\Delta b=\frac12\log_2 4=1$ additional bit. Integer budgets, inactive bands and metadata can change the final allocation.
19. **Distinguish source and channel coding.** Source coding represents samples more economically or with controlled distortion; channel coding adds protection redundancy. A lossy transform codec can still use a lossless entropy stage and then an error-control code for transmission.
20. **Budget the FIR and frame processing.** A direct mono 101-tap, 16 ksample/s FIR needs about 1.616 million tap multiplications/s. Hop 128 gives 125 frames/s and an 8 ms frame cadence. Neither count alone proves an MCU/FPGA meets worst-case latency, memory or power requirements.

### 23.22 Misconceptions and Concise Revision

| Misconception | Correction |
|---|---|
| Any low-pass improves speech quality | Wanted high-frequency content may be lost while in-band noise remains |
| A 50 Hz notch removes only hum | It attenuates all content near its response zero and has settling behavior |
| Feedback automatically means instability | Stable pole locations and implementation determine behavior |
| Every FIR has linear phase | Suitable coefficient symmetry is required |
| FFT bin spacing equals physical frequency resolution | Window duration/shape and signal conditions set discrimination |
| A spectrogram identifies noise by itself | It displays structure; desired/noise labels require a model or context |
| Inverse STFT needs proprietary toolbox support | Explicit FFT/IFFT and valid normalized overlap-add suffice |
| Spectral subtraction recovers clean phase or guarantees SNR gain | It normally reuses noisy phase and depends on estimated noise |
| Wiener optimality means perfect recovery | It minimizes a specified expected squared error under assumptions |
| Prediction is inherently lossy | Exact residual/state representation can be reversible |
| Entropy of a histogram is a file-size prediction | Temporal dependence, models, finite frames and metadata matter |
| DCT/MDCT alone perform compression | Representation changes must be combined with allocation, coding and often quantization |
| Masked quantization noise is always inaudible | Perceptual models, signal transients and listening conditions limit that claim |
| Neural enhancement fixes all overlapping noise | Learned priors can fail or distort wanted sound; independent evaluation is needed |

**Revision:** audio samples have a rate, channels and a code convention. Convolution applies an impulse response; FIR taps and IIR feedback realize selected spectral behavior with different delay/cost/stability tradeoffs. A notch rejects a narrow band, not a semantic noise source. STFT windows expose local spectra with a time-frequency tradeoff; valid inverse overlap-add restores unmodified frames. Spectral subtraction and Wiener gains estimate desired components under noise assumptions and can introduce artifacts. Lossless prediction plus entropy coding preserves digital samples; lossy transform/predictive coding trades information for rate and perceptual goals. DCT/MDCT, quantization, masking and adaptive allocation describe parts of that process, distinct from channel error protection. Neural enhancement and MCU/FPGA deployment add model and implementation constraints that must be tested separately from an offline demonstration.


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
| ADC verification laboratory | Lesson 1.21 educational models added; practical study pending | Coherent FFT setup, code-density tests, uncertainty and calibration |
| FPGA fixed-point implementation | Arithmetic, FFT/FIR scaling and pipeline expanded; pending HDL implementation | Verilog quantizers, saturation, rounding, and bit-accurate testbench |
| Anti-alias and reconstruction filter design | Lesson 1.21 ZOH/interpolation/RC models added; circuit design lab pending | Order selection, ripple, attenuation budget, op-amp limitations |
| Line coding | Lesson 1.10 coverage and educational lab added; advanced study pending | Measured channel response, block-code implementation, disparity verification and code-error handling |
| Clock recovery | Lesson 1.10 principles and holdover example added; implementation pending | Timing error detectors, PLL/CDR loop design, acquisition, jitter tolerance and frame synchronization |
| Pulse modulation and PDM conversion laboratory | Lesson 1.9 educational script added; practical study pending | Measured ripple, alias-noise budgets, verified decimation filters and fixed-point CIC implementation |
| Pulse shaping | Lesson 1.11 RC/RRC derivations and finite-FIR demo added; advanced implementation pending | Spectral-mask design, polyphase optimization, coefficient quantization and analog reconstruction |
| Intersymbol interference (ISI) | Lesson 1.11 sampled model and echo examples added; advanced equalization pending | Channel estimation, adaptive MMSE/DFE, sequence detection and measured channels |
| Nyquist pulse criterion | Lesson 1.11 time/frequency criteria and bandwidth derivations added; design study pending | Alternative Nyquist pulses, truncation budgets, timing robustness and constrained optimization |
| Eye diagrams | Lesson 1.11 construction and interpretations added; practical measurements pending | Statistical eye definitions, jitter decomposition, masks, rare events and hardware measurements |
| ASK | Lesson 1.12 foundations added; advanced study pending | Amplitude mapping, coherent/noncoherent detection, spectra and noise performance |
| FSK | Lesson 1.12 foundations added; advanced study pending | Frequency deviation, orthogonality, coherent/noncoherent detection and bandwidth |
| PSK | Lesson 1.12 foundations added; advanced study pending | Phase mapping, carrier recovery, coherent detection and error probability |
| QPSK | Lesson 1.12 foundations added; advanced study pending | I/Q mapping, constellation, symbol/bit rate and receiver synchronization |
| QAM | Lesson 1.12 foundations added; advanced study pending | Amplitude/phase constellations, Gray mapping, pulse shaping, EVM and noise tradeoffs |
| Error detection and correction | Lesson 1.13 foundations added; advanced implementation pending | Error models, redundancy, distance, rate and coding gain |
| CRC | Lesson 1.13 foundations added; advanced implementation pending | Generator polynomials, division, error detection and practical framing |
| Hamming codes | Lesson 1.13 foundations added; advanced implementation pending | Parity checks, syndromes, minimum distance and correction limits |
| Convolutional codes | Lesson 1.13 foundations added; advanced implementation pending | Trellises, generators, code rate and state memory |
| Viterbi decoding | Lesson 1.13 foundations added; advanced implementation pending | Path metrics, traceback, hard/soft decisions and complexity |
| Turbo codes | Lesson 1.13 foundations added; advanced implementation pending | Iterative constituent decoding, interleaving and convergence |
| LDPC | Lesson 1.13 foundations added; advanced implementation pending | Sparse parity checks, belief propagation and implementation |
| Polar codes | Lesson 1.13 foundations added; advanced implementation pending | Channel polarization, construction, successive/list decoding |
| FDM | Lesson 1.14 foundations added; advanced study pending | Frequency bands, guard bands, filtering and channel allocation |
| TDM | Lesson 1.14 foundations added; advanced study pending | Time slots, framing, synchronization and deterministic schedules |
| WDM | Lesson 1.14 foundations added; advanced study pending | Optical wavelengths, filters and multiplexing constraints |
| Statistical multiplexing | Lesson 1.14 foundations added; advanced study pending | Traffic models, queues, utilization, delay and packet loss |
| Multiple-access techniques | Fundamentals covered in Lesson 1.15 | FDMA, TDMA, CDMA, OFDMA, SDMA and NOMA; advanced implementation and random access remain pending |
| FDMA | Lesson 1.15 foundations covered; advanced implementation pending | User frequency allocation, guards, oscillator control and interference |
| TDMA | Lesson 1.15 foundations covered; advanced implementation pending | User slot timing, uplink synchronization, guards and scheduling |
| CDMA | Lesson 1.15 foundations covered; advanced implementation pending | Spreading/despreading, code correlation, power control and multipath |
| OFDMA | Lesson 1.15 foundations covered; advanced implementation pending | Subcarrier/resource allocation, synchronization and multiuser scheduling |
| SDMA | Lesson 1.15 foundations covered; advanced implementation pending | Spatial channels, antenna arrays, beamforming and multiuser interference |
| NOMA | Lesson 1.15 foundations covered; advanced implementation pending | Nonorthogonal sharing, power/code-domain schemes and successive interference cancellation |
| PCM/TDM framing implementation | Rate arithmetic covered; pending protocol lab | Slot timing, frame synchronization, signaling and line coding |
| Detailed OFDM | Covered in Lesson 1.16; advanced implementation pending | Full OFDM foundations/link example covered; practical acquisition, RF, fixed-point design and standards labs remain |
| Channel estimation | Pending detailed lesson | Pilots, interpolation, estimation error, tracking and CSI feedback |
| PAPR | Pending detailed lesson | OFDM peak statistics, amplifier backoff, clipping and reduction methods |
| Resource scheduling | Pending detailed lesson | Time/frequency/spatial allocation, fairness, latency and modulation/coding adaptation |
| DS0 | Covered in Lesson 1.17; standards implementation pending | Channel units, payload mapping and transport context |
| T1 / DS1 | Covered in Lesson 1.17; standards implementation pending | Line interface, framing, signaling and hierarchy mapping |
| E1 | Covered in Lesson 1.17; standards implementation pending | Time-slot allocation, signaling, framing and hierarchy mapping |
| PDH | Covered in Lesson 1.17; standards implementation pending | Plesiochronous hierarchy, clock offsets, justification and tributary multiplexing |
| SONET | Covered in Lesson 1.17; standards implementation pending | Synchronous optical framing, hierarchy, payload mapping and protection |
| SDH | Covered in Lesson 1.17; standards implementation pending | Synchronous digital hierarchy, virtual containers, pointers and transport |
| Digital transmission hierarchies | Covered in Lesson 1.17 | DS/E-carrier, PDH, SONET/SDH rates, timing, framing and payload distinctions |
| Packet switching | Fundamentals covered in Lesson 1.18; advanced implementation pending | Packet forwarding, queues, statistical sharing and circuit-service comparison |
| VoIP | Fundamentals covered in Lesson 1.18; advanced implementation pending | Speech packetization, codec negotiation, signaling and packet-network transport |
| RTP | Lesson 1.18 foundations added; detailed implementation pending | Sequence numbers, timestamps, media timing and RTCP context |
| Network jitter | Lesson 1.18 foundations added; detailed implementation pending | Packet-delay variation, playout buffering and clock recovery |
| Latency | Lesson 1.18 foundations added; detailed implementation pending | Serialization, propagation, processing, queuing and end-to-end budgets |
| Modern optical transport | Pending detailed lesson | Ethernet/IP clients, OTN mapping/FEC, wavelength transport and current equipment-specific architectures |
| Cellular architecture | Upcoming detailed lesson | Radio access, packet cores, IMS, control/user planes and service provisioning |
| 1G–5G evolution | Upcoming detailed lesson | Historical generations, access technology and circuit/packet voice transitions |
| Mobility | Upcoming detailed lesson | Registration, tracking, roaming and session continuity |
| Handover | Upcoming detailed lesson | Measurements, access transitions, interruptions and continuity mechanisms |
| Massive MIMO | Upcoming detailed lesson | Arrays, spatial multiplexing, channel estimation and beam management |
| Introductory 6G/ISAC | Upcoming introductory lesson | Research motivations, integrated sensing/communication and distinction from deployed standards |
| Audio DSP filtering and enhancement | Lesson 1.23 foundations and educational demo added; advanced study pending | Measured audio, robust noise estimation, artifacts, perceptual assessment and real-time evaluation |
| Perceptual audio coding | Lesson 1.23 DCT/MDCT/quantization/entropy foundations added; codec implementation pending | Bit-exact coding formats, masking models, transient handling and rate control |
| Neural speech enhancement | Lesson 1.23 introduction added; detailed study pending | Training objectives, generalization, subjective evaluation and deployment latency |

## Documentation Maintenance Workflow

For future changes, read this document first, locate the appropriate chapter, and edit it incrementally. Keep useful material and resolve contradictions rather than duplicating explanations. Define conventions, assumptions, units, and signal ranges before adding calculations. Recompute worked examples when their assumptions change. Update navigation when headings change, record the update below, and keep pending-study status consistent with explicit student instructions. Modify unrelated project files only when separately authorized.

Codex instructions in [AGENTS.md](AGENTS.md) and project instructions in [CLAUDE.md](CLAUDE.md) guide maintenance. The CLAUDE.md instructions apply to Claude Code sessions operating in this directory. They do not make future ChatGPT conversations automatically visible to Claude Code. To continue elsewhere, point the assistant at this repository and describe the requested addition; it must actually edit the files before reporting success.

## Documentation Update Log

| Date | Topic added or modified | Description |
|---|---|---|
| 2026-12-06 | Diagrams and worked examples | Combined the analog repeater and digital regenerator comparisons into one flowchart and added worked symbol-decision and transmission-line reflection examples. |
| 2026-11-07 | Initial communication-systems knowledge base | Added eight chapters, mathematical derivations, physical ADC operation, sampling and quantization examples, SAR bit trials, MATLAB snippets, Mermaid architectures, telephony rates, references, and a pending-study tracker. Added persistent project maintenance instructions in CLAUDE.md. |

| 2026-11-07 | Quantization lesson expansion | Expanded Chapter 5 in place with ADC resolution examples, explicit error-sign convention, SQNR comparisons, quantizer diagrams, Lloyd–Max derivations, dither, distortion, fixed-point/FFT/FIR precision, and INT8/INT4/QAT connections. Linked existing companding equations; added experiments/quantization_demo.m and Codex AGENTS.md; updated navigation and pending-study entries. MATLAB batch startup failed; no successful MATLAB simulation claimed. |

| 2026-11-07 | Lesson 1.7 — Companding and Speech Coding | Expanded existing Chapter 7 with quiet-speech SQNR and local-step derivations, μ-law/A-law examples, segmented versus bit-exact G.711, rate and processing comparisons, predictive residuals, applications, four conceptual Mermaid paths, and revision tables. Added experiments/companding_demo.m; updated navigation and retained DPCM/delta modulation/ADPCM as pending detailed studies. Python independently checked numerical examples and finite-record SQNR (9.3412/34.0351 dB at 0.01 peak; 24.0385/37.6771 dB at 0.05 peak, uniform/μ-law). MATLAB batch exited 1 with no MATLAB output; MATLAB execution, plots, and Mermaid rendering unverified. |

| 2026-11-08 | Lesson 1.8 — DPCM, Delta Modulation and ADPCM | Expanded Sections 7.4–7.6 with autocorrelation, normalized correlation, first/higher-order prediction and Wiener–Hopf derivations, closed-loop residual coding and worked sequence, DM staircase/slope/granular analysis, ADM step control, ADPCM adaptation and G.726 rates. Added architecture diagrams, Section 7.10 comparison/applications, navigation, pending-study refinements, and experiments/predictive_coding_demo.m. Python checked examples, simulation arithmetic, decoder synchronization, and zero DPCM residual overloads for the selected sine; checked preservation, local links, 112 anchors, fences and diagram brackets. MATLAB batch exited 1 without MATLAB output; MATLAB execution, plots, and Mermaid rendering unverified. No standard codec conformance or hardware tests performed. |

| 2026-11-08 | Lesson 1.9 — Pulse Modulation | Added Chapter 9 with analog/digital classification, PAM and PAM-4, comparator/timer PWM, PPM and optical timing, PCM/G.711 links, sigma-delta PDM and MEMS architecture, filtering/decimation and CIC derivations, nine Mermaid diagrams, numerical examples and comparison. Added experiments/pulse_modulation_demo.m; updated navigation and pending line coding/clock recovery topics. Python verified numerical examples, bounded-state PDM density (0.6000), independent FIR/decimation arithmetic (aligned sine RMS error 0.00119386), and CIC integrator/comb equivalence and 20 kHz droop (−7.917874 dB). Checked exact preservation of prior README content, 107 heading anchors, 140 internal links, local file links, TOC additions, fences, and nine new diagram structures. MATLAB batch exited 1 with no output; MATLAB execution/plots and Mermaid rendering remain unverified. No hardware or standards-conformance tests performed. |

| 2026-11-08 | Mathematical Foundations for Digital Communication and DSP | Added a dedicated chapter before Sampling Theory without renumbering existing chapters: complex geometry, phasors, Fourier series/CTFT/DTFT/DFT/FFT, leakage, Z-transform/ROC/delay/initial conditions, FIR/IIR/accumulator derivations, sigma-delta/CIC and hardware connections, notation and formula sheets, misconceptions, and 16 solved problems. Added requested communication_examples/dsp_mathematical_foundations.m and synthesizable communication_examples/dsp_foundations_hw.v; updated TOC and cross-references. Python checked worked examples, DFT/FFT normalization/leakage, delay/ROC/initial-condition identities, FIR/IIR responses, and NTF/CIC algebra. Verified exact preservation of existing README content and pre-existing file hashes, 123 anchors, 175 internal links, TOC, local paths, math delimiters and four diagram structures. Icarus Verilog passed 513 transactions across the three modules (reset, valid gaps, extrema, rounding and wrap); Yosys synthesized all three and reported zero check problems. Verilator lint passed with file-name/multiple-top and intentionally unused redundant sign-bit diagnostics suppressed. MATLAB batch exited 1 without output; MATLAB simulations/plots, optional zplane and Mermaid rendering remain unverified. No hardware timing tests performed. |

| 2026-11-08 | Lesson 1.10 — Line Coding and Clock Recovery | Added Chapter 10 with physical line coding, explicit NRZ/RZ/AMI/Manchester conventions, HDB3 and B8ZS state traces, timing recovery, DC/PSD/rectangular-pulse bandwidth derivations, modern links, eight architecture diagrams, comparisons, 15 worked exam questions, equation sheet, misconceptions and one-page revision. Added communication_examples/line_coding_demo.m; updated TOC, lesson navigation, cross-references and pending pulse shaping/ISI/Nyquist/eye-diagram topics without marking advanced study complete. Independent Python parity-based encodings matched all eight MATLAB example vectors and their means; basic decoder/inversion checks exhausted binary lengths 1–10. Independent look-ahead and retrospective HDB3/B8ZS encoders agreed and round-tripped through separate decoders on 16382 cases (all binary lengths 0–12 with both initial polarities), plus initial-parity, long-run and random tests. Checked substitution trace vectors, zero-run bounds, rectangular/Manchester Fourier identities, PSD areas, finite-periodogram Parseval normalization, bit times, averages and timing drift. Verified existing-content preservation, pre-existing file hashes, 142 unique anchors, 206 internal links, local paths, TOC additions, eight Mermaid structures, table columns, math braces, fences and whitespace. MATLAB batch exited 1 with no output; MATLAB simulation/plots, Mermaid rendering and mathematical typesetting remain unverified. No CDR, channel, BER or physical-interface conformance simulation performed. |

| 2026-11-08 | Lesson 1.11 — Pulse Shaping, ISI, Nyquist Criterion and Eye Diagrams | Added a dedicated chapter after line coding with physical pulse/channel models, sampled ISI and worked echoes, time/frequency Nyquist derivations, sinc/RC/RRC formulas and bandwidths, matched-filter SNR proof, eye interpretation, Z-domain inverse equalizer, mitigation and FPGA architecture, seven Mermaid diagrams, comparison/formula sheets, 15 solved questions and revision. Added communication_examples/pulse_shaping_isi_demo.m with base-MATLAB RRC/RC and eye alternatives; updated navigation, cross-references, study tracking and pending ASK/FSK/PSK/QPSK/QAM lessons. Independent Python quadrature verified RC/RRC Fourier pairs and singular limits, RC grid zeros/spectral sum, root energy, bandwidths, and matched-filter Cauchy–Schwarz equality. A separate finite numerical model checked unit-energy 129-tap filters, 128-sample pair delay, echo placement/convolution, eye-center extraction, guarded symbol comparisons and inverse cancellation; alpha=0.25 baseline RMS error was 0.00124391 for that Python record (not a MATLAB result). Checked exact echo examples, inverse truncation/noise gain, preservation of prior README material, 143 unchanged pre-existing file hashes, 159 unique heading anchors, 235 internal links, local paths, TOC, seven Mermaid structures, table columns, math braces/fences and whitespace. MATLAB batch exited 1 with no output; MATLAB simulations/plots, Mermaid rendering and mathematical typesetting remain unverified. No timing-recovery, hardware or standards-conformance tests performed. |

| 2026-11-08 | Lesson 1.12 — Digital Modulation | Added ASK/FSK/BPSK, coherent/noncoherent reception, I/Q derivations, Gray QPSK and square-QAM energy/distance, BPSK BER derivation, SNR/energy/noise conventions, bandwidth/throughput/AMC, modern links and FPGA SDR connections, nine Mermaid diagrams, comparisons/formulas, 16 solved questions and misconceptions. Added communication_examples/digital_modulation_demo.m, qpsk_symbol_mapper.v and analytical constellation PNG; updated navigation, study tracker and pending coding lessons. Python independently verified mappings/Gray neighbors, energies/distances for all requested QAM orders, I/Q orthogonality and recovery, rates, RC bandwidths, SNR conversions, complex noise variance and the 10 dB BPSK value 3.8721082e-6. Independent Python Monte Carlo used 400000 bits per point at 0–10 dB for BPSK/QPSK; nearest-point/sign detectors agreed and estimates met the stated statistical tolerance (10 dB counts 2/1 respectively, not MATLAB results). Generated and visually inspected the analytical constellation PNG. Icarus Verilog passed 210 mapper transactions; Verilator lint and Yosys synthesis/check passed. Verified exact preservation of prior notes, 138 unchanged pre-existing file hashes, 179 unique anchors, 265 internal links, local paths, TOC, nine Mermaid structures, 16 questions, tables, math braces/fences and HDL source identity. MATLAB batch exited 1 without output; MATLAB execution/plots, Mermaid rendering and mathematical typesetting remain unverified. No RF hardware or standards-conformance tests performed. |

| 2026-11-08 | Lesson 1.13 — Error Detection and Error Correction | Added error-control fundamentals, distance/rate proofs, parity, complete CRC division/LFSR example, Hamming (7,4) matrices/syndrome/SECDED, convolutional state traces and trellis, hard/soft Viterbi and LLRs, Turbo/LDPC/Polar concepts, source/channel distinctions, 5G/satellite/FPGA connections, 12 Mermaid diagrams, comparison/formula sheets, 16 solved questions and revision. Added communication_examples/error_control_coding_demo.m; updated navigation, cross-references, study tracking and pending multiplexing/multiple-access lessons. Independent Python integer-polynomial and serial-register calculations verified the complete CRC example, all message lengths 1–10, 23 short-burst masks and a deliberately undetected generator multiple. Checked H/G matrices, required syndrome and distances, 112 Hamming single errors, 128 extended-code single corrections and 448 SECDED double detections. Independently convolved generators to verify convolutional outputs; checked required path metrics, 192 single-flip terminated frames and Viterbi agreement with exhaustive ML search for all 4096 received 12-bit words. Verified parity/rate/distance, LLR, LDPC and Polar algebra. Preserved prior notes and 141 pre-existing file hashes; checked 200 unique anchors, 295 internal links, local paths, TOC, 12 Mermaid structures, 16 worked questions, tables, math braces/fences, whitespace and source matrices. MATLAB batch exited 1 without output; MATLAB execution/plot, Mermaid rendering and mathematical typesetting remain unverified. No hardware, random-channel BER or standard-conformance tests performed. |

| 2026-11-08 | Lesson 1.14 — Multiplexing | Added FDM allocation/guard derivations and architectures, synchronous/statistical TDM rates and queue examples, WDM wavelength/frequency/grid/capacity analysis, DS0/T1/E1 PCM-TDM derivations and payload qualifications, multiplexing/multiple-access distinctions and modern network connections. Added six Mermaid architectures plus precise frequency/slot/frame diagrams and tables, comparison/formula resources, 15 worked questions and revision. Added communication_examples/multiplexing_demo.m; updated navigation, study tracking and pending FDMA/TDMA/CDMA/OFDMA/SDMA/NOMA lessons. Independent Python checked FDM channel/guard spans, coherent sideband locations and FFT amplitudes, Parseval normalization, and block-filter demultiplexing (maximum reconstruction errors about 4.25e-13 and 2.22e-13 for that Python calculation, not MATLAB results). Checked exact numeric TDM interleaving/recovery and misalignment, frame/slot timing, overhead and DS0/T1/E1 rates, four-user overload probability/fluid queue trace, optical wavelength/frequency spacing and WDM gross/net sums. Preserved prior notes and 142 pre-existing file hashes; checked 215 unique anchors, 327 internal links, local paths, TOC, six Mermaid structures, allocation/frame diagrams, 15 worked questions, tables, math braces/fences and whitespace. MATLAB batch exited 1 without output; MATLAB execution/plots, Mermaid rendering and mathematical typesetting remain unverified. No causal real-time filter, physical PCM link, optical hardware or standard-conformance tests performed. |

| 2026-11-09 | Lesson 1.15 — Multiple Access Techniques | Added FDMA/TDMA/CDMA/OFDMA/SDMA/NOMA foundations, resource and orthogonality assumptions, guard/duty/spreading/FFT/CP/rate derivations, exact two-user chip recovery, normalized multiuser precoding, SIC and residual interference, referenced cellular evolution and conceptual OFDM ISAC architecture. Added seven Mermaid diagrams, an analytical allocation/chip/resource-grid PNG, comparison/formula sheets, 16 worked questions and revision. Added communication_examples/multiple_access_demo.m; updated TOC/cross-references, marked multiple-access fundamentals covered, and added detailed OFDM, channel estimation, PAPR and resource scheduling to pending lessons. Independent Python verified FDMA/TDMA arithmetic, all four CDMA data-sign combinations and orthogonality, discrete Fourier orthogonality and transform energy, CP/channel/equalization recovery (maximum bin error 7.11e-16 in that Python model), OFDMA rates, MIMO zero forcing and average power, and NOMA energy/residual-SINR examples. Generated and visually inspected the PNG. Verified exact preservation of prior README content outside authorized additions/tracker/log, 142 unchanged pre-existing file hashes, 233 unique anchors, 358 internal links, local paths, TOC, seven Mermaid structures, tables, math braces/fences, questions, whitespace and MATLAB source/dependency conventions. Excluded externally changing Digital Comms/.obsidian/workspace.json from the unchanged-hash count and left it untouched. MATLAB batch exited 1 with no output; MATLAB demo execution/plots, Mermaid rendering and mathematical typesetting remain unverified. No RF, antenna, noisy link, standards-conformance or ISAC performance measurements performed. No Git commit created. |

| 2026-11-09 | Lesson 1.16 — Orthogonal Frequency Division Multiplexing | Added a dedicated detailed OFDM chapter covering physical multipath motivation, full conjugate orthogonality/IFFT derivations and normalization, exact four-point FFT round trip, eight-sample CP/circular-convolution example, frequency-domain channel proof and noise scaling, ZF/MMSE and LS-pilot derivations, timing/CFO/SCO/Doppler/phase-noise limits, PAPR/EVM/amplifier tradeoffs, referenced LTE/NR numerologies, MIMO/resource-rate connections, and monostatic OFDM radar delay/Doppler/resolution. Added nine Mermaid architectures, formula sheet, 18 solved questions and conceptual revision page. Added communication_examples/ofdm_transceiver_demo.m with reproducible uncoded 64-point QPSK/16-prefix serialized link, complex multipath/AWGN, known-channel ZF, BER prediction and estimates, PAPR and nine MATLAB figure definitions including separate spectra/pilot/CFO/radar illustrations. Updated TOC/cross-references, marked detailed OFDM covered and added DS0/T1/E1/PDH/SONET/SDH upcoming hierarchy lessons while retaining existing telephony rate material. Independent Python quadrature and numerical checks verified orthogonality, worked transforms/CP, FFT energy/noise conventions, serialized noiseless recovery (maximum bin model error 1.16e-15), valid and invalid timing windows, ZF/MMSE/pilot arithmetic, CFO coefficients/energy, oversampled PAPR sample inclusion, rates and synthetic radar peak/resolution calculations. Independent Python Monte Carlo checked 512000 bits per SNR at 0–24 dB in 3 dB steps against fixed-channel QPSK predictions within the stated finite-record tolerance; these are Python results, not MATLAB results. Preserved prior README material outside authorized additions/tracker/log and 144 pre-existing file hashes (excluding externally managed Obsidian workspace state, left untouched). Checked 252 unique anchors, 393 internal links, local paths, TOC, nine Mermaid structures, 18 questions, tables, math braces/fences, whitespace and MATLAB source/dependency conventions. MATLAB batch exited 1 without output; MATLAB execution and all MATLAB-generated plots, Mermaid rendering and mathematical typesetting remain unverified. No RF, hardware, practical synchronization/estimator, standards-conformance or physical radar experiments performed. No Git commit created. |

| 2026-11-09 | Lesson 1.17 — Digital Telephony and Transmission Hierarchies | Added a dedicated chapter extending existing telephony notes with analog-exchange/FDM-to-PCM motivation, DS0/G.711 sampling and companding, T1/DS1 and E1 exact frames and signaling qualifications, North American and E-carrier tributary/voice-capacity tables, PDH clock/buffer/justification and multistage extraction, SONET STS/OC and SDH STM framing/pointers, envelope/path/client capacity distinctions, add/drop, monitoring/protection and qualified Ethernet/IP/OTN connections. Verified references against ITU-T G.702/G.703/G.704/G.707, G.742 justification context, standards-oriented SONET documentation and RFC 4842 rate/capacity tables. Added eight Mermaid architectures, exact frame-region tables, formula sheet, 20 worked questions and revision. Added communication_examples/digital_telephony_tdm_demo.py; updated TOC/cross-references, marked hierarchy foundations covered and added packet switching, VoIP, RTP, network jitter, latency and modern optical transport to pending lessons. Executed the Python demo successfully for 32 T1 and 32 E1 frames, source/slot recovery, all 256 byte values, fixed MSB-first vectors, malformed inputs and a wrong-boundary example. Independent integer packing verified another 512 T1 and 256 E1 frames and every channel/slot across byte values. Exact rational/integer checks verified PCM/frame periods, tributary sums and new/inherited overhead differences, DS/E conventional channel counts, buffer drift and SONET/SDH frame/region/rate budgets. Python syntax compiled in memory. Verified preservation of prior README material outside authorized additions/tracker/log and 145 pre-existing file hashes, excluding externally managed Obsidian workspace state left untouched; checked 271 unique anchors, 423 internal links, local paths, TOC, eight Mermaid structures, 20 questions, tables, math braces/fences and whitespace. Mermaid rendering and mathematical typesetting were not executed; no G.711, complete standards framing/signaling, physical line code, timing recovery or hardware/conformance test was implemented or claimed. No modern deployment-share claims or Git commit created. |

| 2026-11-09 | Lesson 1.17 — Verification follow-up | Reviewed the pre-existing lesson and demonstration against the requested scope without duplicating the chapter. Added explicit channelized/concatenated and VT-mapped payload examples, a standards verification guide with checked G.704 edition-specific clauses, and TOC navigation. Extended executable rate checks for concatenated and tributary-mapped capacities. Re-ran the Python demonstration, independent integer packing of every byte value across every T1/E1 slot, exact rate/overhead arithmetic, syntax compilation, internal navigation, fences and prior-chapter preservation checks. Mermaid rendering, mathematical typesetting and full standards/physical-interface conformance remain unverified. No unrelated files or Git commit changed. |

| 2026-11-09 | Lesson 1.18 — Packet Switching, VoIP and Modern Telecommunication Networks | Added circuit/packet switching, routers/queues/congestion, five-layer encapsulation, TCP/UDP and QUIC distinction, VoIP capture-to-playback, G.711 packetization and explicit IPv4/Ethernet/occupancy budgets, serialization/propagation and complete latency examples, RTP/RTCP timing, SIP call flow, fixed/adaptive jitter-buffer principles, loss/PLC/FEC/deadline repair, QoS and qualified cellular/WebRTC/IoT connections. Included 13 Mermaid diagrams, comparison/formula tables and 20 worked questions. Created communication_examples/packet_switching_voip_demo.py with exact rational budgets and deterministic arrival/playout/occupancy simulation. Executed the Python demo successfully: 10/20/40 ms budgets; 1.6 ms transmission and 0.5 ms propagation; 60 ms target played 8 packets with 1 prescribed loss and 1 late arrival, versus 7/1/2 at 20 ms. Independently checked deadlines and every occupancy event for 121 buffer targets, an alternative weighted-sum jitter estimator, overhead equations, full latency arithmetic, invalid inputs and boundary cases; syntax compiled in memory. Checked 291 unique anchors, 455 internal links, local example paths, fences, 13 diagram structures, 20 questions, prior-chapter preservation and unchanged pre-existing example hashes. Updated TOC/study navigation and log, marked packet switching/VoIP fundamentals covered and added cellular architecture, 1G–5G evolution, mobility, handover, massive MIMO and introductory 6G/ISAC upcoming topics. Protocol facts referenced IETF RFCs, Cisco bandwidth documentation and GSMA/ETSI material; GSMA NG.114 full PDF fetch was access-restricted, so no edition-specific clauses or deployment-share claims were made. No Mermaid rendering, mathematical typesetting, measured network/audio, actual codecs, protocol conformance, adaptive clock/buffer, cellular or hardware tests performed. No unrelated files or Git commit changed. |

| 2026-11-09 | Lesson 1.21 — DACs, Reconstruction Filters and ADC Performance | Integrated the authorized converter lesson drafted before the interrupted turn: explicit DAC code conventions, binary/R–2R ladder derivations, hold/sinc/image and filter budgets, interpolation/oversampling, static/dynamic converter errors, full variance/SQNR and jitter derivations, ENOB examples, architecture/application comparison, six Mermaid diagrams, formulas and 16 worked questions. Created communication_examples/dac_adc_performance_demo.m with six reproducible figure definitions and assertions for mapping, RC approximation, interpolation, error statistics, bit-depth SQNR and isolated sampling jitter. MATLAB was found at /usr/local/bin/matlab, but batch execution and a minimal version diagnostic each exited 1 without output; no MATLAB log, numerical execution or rendering was verified. Independent NumPy/SciPy checks solved 510 ladder codes by nodal analysis, integrated hold/variance formulas, checked RC recursion against direct impulse convolution, interpolation and exact numerical examples, coherent SQNR and Gaussian jitter predictions. Python maximum SQNR benchmark discrepancy was 0.174014 dB; interpolation RMS error was 0.002072943 V including source quantization; these are Python results, not MATLAB results. Preserved earlier chapters and examples, updated navigation/cross-references and descriptive study tracking; practical hardware/calibration/filter labs remain pending. No hardware, standards conformance or Git commit. |

| 2026-11-09 | Lesson 1.23 — Audio DSP: Filtering, Noise Reduction and Compression | Added progressive convolution/FIR/IIR/Z-domain analysis, exact 50 Hz notch design, filter/noise limitations, windows/leakage/STFT resolution and normalized inverse overlap-add, spectral subtraction/noise estimation/artifacts, Wiener MSE derivation, lossless prediction, entropy/Huffman, perceptual lossy coding, DCT/MDCT/TDAC, transform quantization/allocation, source/channel coding, neural enhancement and real-time MCU/FPGA budgeting. Included ten Mermaid diagrams, comparison/formula tables and 20 worked questions. Created communication_examples/audio_dsp_demo.m with deterministic synthetic or optional local audio, Gaussian noise/hum, FIR/notch paths, six figure definitions, custom base-MATLAB STFT/inverse, subtraction and bitrate/entropy/residual/prefix-code checks. MATLAB batch exited 1 without output; MATLAB execution/plots remain unverified. Independent Python checked biquad recursion/poles/zero, FIR agreement with scipy.signal.firwin, frame spectra against scipy.signal.stft, inverse reconstruction (maximum error 3.34e-16), gain bounds/symmetry, DCT energy and MDCT time-alias cancellation, entropy/Huffman exact decoding, residual recovery and bitrates. Generated and visually inspected communication_examples/audio_dsp_reference_figures.png from an explicitly separate Python synthetic record, not from MATLAB or a measurement. Checked 333 unique heading anchors, 525 internal links, local examples/figure paths, math/fence/table structure, 16 new Mermaid structures across Lessons 1.21/1.23, 36 worked questions, prior-chapter preservation and unchanged pre-existing example hashes. Updated TOC, study paths, shared-definition cross-references and pending implementation entries without declaring advanced work complete. Mermaid rendering, mathematical typesetting, listening/intelligibility assessment, actual codec/neural/hardware implementation and measured performance remain unverified. No unrelated files or Git commit changed. |
