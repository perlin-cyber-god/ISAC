#!/usr/bin/env python3
"""Educational PCM-sized byte multiplexing; Python 3.9+, standard library only.

Run from project root:
    python3 communication_examples/digital_telephony_tdm_demo.py

T1: 24 sample bytes plus one illustrative alternating framing bit.
E1: 32 octet slots; TS0/TS16 are separate synthetic test/control bytes.
All bits are serialized MSB-first and extraction is GIVEN the frame boundary.
This is NOT G.711 encoding or complete SF/ESF/G.704/CAS framing, robbed-bit
signaling, line coding, timing acquisition, or a physical-channel simulation.
"""

from fractions import Fraction
from math import pi, sin

SAMPLE_RATE = 8_000
FRAME_RATE = SAMPLE_RATE
FRAME_COUNT = 32
T1_CHANNELS = 24
E1_SLOTS = 32
VOICE_SLOTS = tuple(slot for slot in range(E1_SLOTS) if slot not in (0, 16))


def byte_to_bits(value: int) -> tuple[int, ...]:
    """Return exactly eight binary digits, most significant first."""
    if not isinstance(value, int) or not 0 <= value <= 255:
        raise ValueError("sample value must be an integer byte")
    return tuple((value >> shift) & 1 for shift in range(7, -1, -1))


def bits_to_byte(bits: tuple[int, ...]) -> int:
    if len(bits) != 8 or any(bit not in (0, 1) for bit in bits):
        raise ValueError("one byte requires exactly eight binary digits")
    return sum(bit * (2 ** (7 - position)) for position, bit in enumerate(bits))


def synthetic_pcm_bytes(channels: int, frames: int) -> tuple[bytes, ...]:
    """Unsigned linear-PCM-sized test values, NOT A-law/mu-law codewords.

    Distinct sine frequencies/phases make channel swaps visible. These samples
    are generated mathematically; there is no analog filter or ADC model.
    Python round() uses ties-to-even. Every value remains within byte range.
    """
    if channels < 1 or frames < 1:
        raise ValueError("positive channel and frame counts required")
    frequencies = [200 + 75 * channel for channel in range(channels)]
    if max(frequencies) >= SAMPLE_RATE / 2:
        raise ValueError("test tones must be below Nyquist")
    return tuple(
        bytes(
            round(127.5 + 110 * sin(2 * pi * frequency * frame / SAMPLE_RATE
                                  + channel * pi / 17))
            for channel, frequency in enumerate(frequencies)
        )
        for frame in range(frames)
    )


def construct_t1_frame(samples: bytes, framing_bit: int) -> tuple[int, ...]:
    if len(samples) != T1_CHANNELS or framing_bit not in (0, 1):
        raise ValueError("T1 toy frame needs 24 bytes and one binary framing bit")
    return (framing_bit,) + tuple(bit for sample in samples for bit in byte_to_bits(sample))


def extract_t1_frame(frame: tuple[int, ...]) -> tuple[int, bytes]:
    if len(frame) != 193 or any(bit not in (0, 1) for bit in frame):
        raise ValueError("T1 toy frame needs exactly 193 binary digits")
    # Bit 0 is the framing position; channel 0 starts at bit 1.
    samples = bytes(bits_to_byte(frame[1 + 8 * ch:1 + 8 * (ch + 1)])
                    for ch in range(T1_CHANNELS))
    return frame[0], samples


def construct_e1_frame(slots: bytes) -> tuple[int, ...]:
    if len(slots) != E1_SLOTS:
        raise ValueError("E1 toy frame needs all 32 slot bytes")
    return tuple(bit for sample in slots for bit in byte_to_bits(sample))


def extract_e1_frame(frame: tuple[int, ...]) -> bytes:
    if len(frame) != 256 or any(bit not in (0, 1) for bit in frame):
        raise ValueError("E1 toy frame needs exactly 256 binary digits")
    return bytes(bits_to_byte(frame[8 * slot:8 * (slot + 1)])
                 for slot in range(E1_SLOTS))


def verify_rate_budgets() -> None:
    """Exact integer and rational arithmetic, not rounded Mbps comparisons."""
    assert Fraction(1, SAMPLE_RATE) == Fraction(125, 1_000_000)
    assert 8 * SAMPLE_RATE == 64_000
    assert (24 * 8 + 1) * FRAME_RATE == 1_544_000
    assert 24 * 64_000 + 8_000 == 1_544_000
    assert 32 * 8 * FRAME_RATE == 2_048_000
    assert 30 * 64_000 == 1_920_000
    assert 31 * 64_000 == 1_984_000
    assert 6_312_000 - 4 * 1_544_000 == 136_000
    assert 6_312_000 - 96 * 64_000 == 168_000
    assert 44_736_000 - 7 * 6_312_000 == 552_000
    assert 8_448_000 - 4 * 2_048_000 == 256_000
    assert 34_368_000 - 4 * 8_448_000 == 576_000
    assert 139_264_000 - 4 * 34_368_000 == 1_792_000
    assert 9 * 90 * 8 * FRAME_RATE == 51_840_000
    assert 9 * 3 * 8 * FRAME_RATE == 1_728_000
    assert 9 * 87 * 8 * FRAME_RATE == 50_112_000
    assert 9 * 86 * 8 * FRAME_RATE == 49_536_000
    assert 9 * 270 * 8 * FRAME_RATE == 155_520_000
    assert 9 * 261 * 8 * FRAME_RATE == 150_336_000
    assert 9 * 260 * 8 * FRAME_RATE == 149_760_000
    # Capacity boundaries: separate STS-1 paths versus one concatenated path.
    assert 3 * 774 * 8 * FRAME_RATE == 148_608_000
    assert (2349 - 9) * 8 * FRAME_RATE == 149_760_000
    # STS-12c: one POH column and N/3 - 1 fixed-stuff columns.
    assert (12 * 87 - 1 - (12 // 3 - 1)) * 9 == 9360
    assert 9360 * 8 * FRAME_RATE == 599_040_000
    # Example VT-structured STS-1: two further fixed-stuff columns.
    assert (87 - 1 - 2) * 9 == 756
    assert 756 * 8 * FRAME_RATE == 48_384_000
    for sonet, sdh in ((3, 1), (12, 4), (48, 16), (192, 64)):
        assert sonet * 51_840_000 == sdh * 155_520_000


def main() -> None:
    verify_rate_budgets()
    # Exhaustive byte/bit round trip, with a fixed vector to anchor bit order.
    assert byte_to_bits(0xA5) == (1, 0, 1, 0, 0, 1, 0, 1)
    assert byte_to_bits(0x80) == (1, 0, 0, 0, 0, 0, 0, 0)
    for value in range(256):
        assert bits_to_byte(byte_to_bits(value)) == value

    t1_samples = synthetic_pcm_bytes(T1_CHANNELS, FRAME_COUNT)
    t1_frames = tuple(construct_t1_frame(row, f % 2)
                      for f, row in enumerate(t1_samples))
    assert all(len(frame) == 193 for frame in t1_frames)
    t1_stream = tuple(bit for frame in t1_frames for bit in frame)
    assert len(t1_stream) == FRAME_COUNT * 193
    for f, original in enumerate(t1_samples):
        frame = t1_stream[f * 193:(f + 1) * 193]
        framing, recovered = extract_t1_frame(frame)
        assert framing == f % 2 and recovered == original
        # Independent extraction of one known channel's slot via binary text.
        channel = 7  # zero-based: CH8 in the chapter's diagram
        start = 1 + 8 * channel
        direct = int("".join(str(bit) for bit in frame[start:start + 8]), 2)
        assert direct == original[channel]

    # E1 conventional CAS allocation: 30 voice-sample slots plus test TS0/16.
    e1_voice = synthetic_pcm_bytes(30, FRAME_COUNT)
    e1_slots = []
    for f, voice in enumerate(e1_voice):
        slots = bytearray(E1_SLOTS)
        slots[0] = (0xA5 + f) % 256  # NOT a G.704 alignment/CRC sequence
        slots[16] = (0x5A + f) % 256  # NOT a CAS multiframe signaling sequence
        for slot, sample in zip(VOICE_SLOTS, voice):
            slots[slot] = sample
        e1_slots.append(bytes(slots))
    e1_frames = tuple(construct_e1_frame(slots) for slots in e1_slots)
    assert all(len(frame) == 256 for frame in e1_frames)
    e1_stream = tuple(bit for frame in e1_frames for bit in frame)
    assert len(e1_stream) == FRAME_COUNT * 256
    for f, original in enumerate(e1_slots):
        frame = e1_stream[f * 256:(f + 1) * 256]
        recovered = extract_e1_frame(frame)
        assert recovered == original
        assert bytes(recovered[slot] for slot in VOICE_SLOTS) == e1_voice[f]
        assert recovered[0] == original[0] and recovered[16] == original[16]
        direct = int("".join(str(bit) for bit in frame[17 * 8:18 * 8]), 2)
        assert direct == original[17]  # first voice slot after reserved TS16

    # Wrong boundary still passes a length check: frame acquisition is omitted.
    misaligned = t1_frames[0][1:] + t1_frames[0][:1]
    assert len(misaligned) == 193
    assert extract_t1_frame(misaligned)[1] != t1_samples[0]

    # Exercise validation failures as well as valid dimensions.
    invalid_calls = (
        lambda: byte_to_bits(256), lambda: byte_to_bits(-1),
        lambda: bits_to_byte((0,) * 7), lambda: bits_to_byte((2,) * 8),
        lambda: construct_t1_frame(bytes(23), 0),
        lambda: construct_t1_frame(bytes(24), 2),
        lambda: extract_t1_frame((0,) * 192),
        lambda: construct_e1_frame(bytes(31)),
        lambda: extract_e1_frame((0,) * 255),
    )
    for call in invalid_calls:
        try:
            call()
        except ValueError:
            pass
        else:
            raise AssertionError("invalid frame/byte was accepted")

    print(f"PASS: {FRAME_COUNT} T1 frames x 193 bits; 24 recovered sample bytes per frame")
    print(f"PASS: {FRAME_COUNT} E1 frames x 256 bits; 32 recovered slot bytes per frame")
    print("PASS: all 256 byte values, MSB-first vectors, slot extraction, invalid inputs")
    print("Rates: DS0 64000; T1 1544000; E1 2048000 bit/s; frame period 125 us")
    print("STS-1: line 51840000; SPE 50112000; post-POH 49536000 bit/s")
    print("STM-1: line 155520000; VC-4 150336000; C-4 149760000 bit/s")
    print("Toy framing only: no G.711 codec, standards framing/signaling, line code or clock recovery.")


if __name__ == "__main__":
    main()
