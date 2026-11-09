#!/usr/bin/env python3
"""Deterministic educational calculations and synthetic jitter-buffer events.

Python 3.9+, standard library only. Run from the project root. No sockets,
G.711 encoder, RTP serializer, real network measurements, adaptive buffer,
clock drift, codec PLC or standards-conformance testing are implemented.
Rates are one-way continuous mono G.711, no silence suppression. Ethernet
counts 14 header + 4 FCS bytes; occupancy adds 8 preamble/SFD + 12 IFG byte-times.
"""
from dataclasses import dataclass
from fractions import Fraction
from typing import Optional

SAMPLE_RATE = 8000
BITS_PER_SAMPLE = 8
RTP_BYTES, UDP_BYTES, IPV4_BYTES = 12, 8, 20
ETHERNET_BYTES = 14 + 4
PREAMBLE_IFG_TIMES = 8 + 12


def packet_budget(interval_ms: int) -> dict:
    if not isinstance(interval_ms, int) or interval_ms <= 0:
        raise ValueError('packet interval must be a positive integer in milliseconds')
    period = Fraction(interval_ms, 1000)
    samples = SAMPLE_RATE * period
    if samples.denominator != 1:
        raise ValueError('packet must contain an integral number of samples')
    payload = int(samples) * BITS_PER_SAMPLE // 8
    ip_bytes = payload + RTP_BYTES + UDP_BYTES + IPV4_BYTES
    frame_bytes = 14 + max(ip_bytes, 46) + 4  # Ethernet minimum data field
    return dict(interval_ms=interval_ms, payload_bytes=payload,
                packets_per_second=1 / period,
                payload_bps=payload * 8 / period,
                ip_bps=ip_bytes * 8 / period,
                ethernet_bps=frame_bytes * 8 / period,
                occupancy_bps=(frame_bytes + PREAMBLE_IFG_TIMES) * 8 / period)


def transmission_delay(byte_count: int, rate_bps: int) -> Fraction:
    if byte_count < 0 or rate_bps <= 0:
        raise ValueError('nonnegative bytes and positive link rate required')
    return Fraction(byte_count * 8, rate_bps)


def propagation_delay(distance_m: int, velocity_mps: int) -> Fraction:
    if distance_m < 0 or velocity_mps <= 0:
        raise ValueError('nonnegative distance and positive speed required')
    return Fraction(distance_m, velocity_mps)


@dataclass(frozen=True)
class Packet:
    sequence: int
    send_ms: int
    timestamp: int  # 8000-Hz media clock; initial offset zero for readability
    arrival_ms: Optional[int]  # integer milliseconds or None for prescribed loss


def synthetic_arrivals() -> tuple:
    # Delays measured here from packet emission, after packetization.
    delays = (30, 35, 25, 80, None, 40, 110, 20, 30, 25)
    return tuple(Packet(i, 20 * i, 160 * i,
                        None if delay is None else 20 * i + delay)
                 for i, delay in enumerate(delays))


def jitter_buffer(packets: tuple, buffer_ms: int) -> dict:
    """Fixed deadlines anchored at first arrival + buffer_ms.

    Known initial media index, equal packet durations, no sequence wrap or
    clock drift. Arrival exactly at deadline is accepted (arrival event first).
    Late packets are discarded on arrival. Missing playout slots get a PLC
    placeholder, not synthesized audio. Final late/missing labels use offline
    knowledge of the prescribed trace, unavailable to a live receiver.
    """
    if buffer_ms < 0 or not packets or not any(p.arrival_ms is not None for p in packets):
        raise ValueError('nonnegative buffer and at least one arriving packet required')
    assert len({p.sequence for p in packets}) == len(packets)
    first_arrival = min(p.arrival_ms for p in packets if p.arrival_ms is not None)
    initial_ts = min(p.timestamp for p in packets)
    deadlines = {p.sequence: Fraction(first_arrival + buffer_ms)
                 + Fraction((p.timestamp - initial_ts) * 1000, SAMPLE_RATE)
                 for p in packets}
    events = [(p.arrival_ms, 0, p.sequence) for p in packets if p.arrival_ms is not None]
    events += [(deadlines[p.sequence], 1, p.sequence) for p in packets]
    waiting, outcomes, occupancy = set(), {}, []
    for time_ms, kind, seq in sorted(events):
        if kind == 0:
            if time_ms <= deadlines[seq]:
                waiting.add(seq)
                action = 'accept'
            else:
                action = 'discard late'
        else:
            outcomes[seq] = 'played' if seq in waiting else 'PLC placeholder'
            waiting.discard(seq)
            action = outcomes[seq]
        occupancy.append((time_ms, seq, action, len(waiting)))
    late = sum(p.arrival_ms is not None and p.arrival_ms > deadlines[p.sequence] for p in packets)
    lost = sum(p.arrival_ms is None for p in packets)
    assert not waiting
    return dict(deadlines=deadlines, outcomes=outcomes, occupancy=occupancy,
                played=sum(v == 'played' for v in outcomes.values()), late=late, lost=lost)


def rfc_jitter_ticks(packets: tuple) -> Fraction:
    """RFC 3550 estimator, initialized at zero, processed in arrival order.

    Arrival and RTP times use the same 8 kHz tick unit. This estimator is not
    maximum delay variation, required buffer size or an absolute one-way delay.
    """
    arrivals = sorted((p for p in packets if p.arrival_ms is not None),
                      key=lambda p: (p.arrival_ms, p.sequence))
    previous_transit, jitter = None, Fraction(0)
    for p in arrivals:
        transit = Fraction(p.arrival_ms * SAMPLE_RATE, 1000) - p.timestamp
        if previous_transit is not None:
            jitter += (abs(transit - previous_transit) - jitter) / 16
        previous_transit = transit
    return jitter


def main() -> None:
    expected = ((10, 80, 96000, 110400, 126400),
                (20, 160, 80000, 87200, 95200),
                (40, 320, 72000, 75600, 79600))
    print('One-way G.711 budgets (bit/s); frame bytes exclude preamble and IFG:')
    for ms, payload, ip, eth, occupancy in expected:
        b = packet_budget(ms)
        assert b['payload_bytes'] == payload and b['payload_bps'] == 64000
        assert (b['ip_bps'], b['ethernet_bps'], b['occupancy_bps']) == (ip, eth, occupancy)
        print(f'{ms:2} ms: {payload:3} payload bytes; IP {ip}; Ethernet {eth}; occupancy {occupancy}')
    assert transmission_delay(200, 1_000_000) == Fraction(16, 10000)
    assert propagation_delay(100_000, 200_000_000) == Fraction(5, 10000)
    print('Delay checks: 200 bytes / 1 Mbps = 1.6 ms; 100 km / 2e8 m/s = 0.5 ms')
    packets = synthetic_arrivals()
    large, small = jitter_buffer(packets, 60), jitter_buffer(packets, 20)
    assert (large['played'], large['lost'], large['late']) == (8, 1, 1)
    assert (small['played'], small['lost'], small['late']) == (7, 1, 2)
    assert large['deadlines'][0] == 90 and large['deadlines'][6] == 210
    assert large['outcomes'][6] == 'PLC placeholder'
    assert max(row[3] for row in large['occupancy']) == 3
    # Constant transit delay has zero estimator jitter, regardless of latency.
    constant = tuple(Packet(i, 20*i, 160*i, 20*i+30) for i in range(10))
    assert rfc_jitter_ticks(constant) == 0
    assert rfc_jitter_ticks(packets) > 0
    # Boundary convention: simultaneous arrival is usable, one ms later is late.
    boundary = (Packet(0, 0, 0, 30), Packet(1, 20, 160, 110))
    assert jitter_buffer(boundary, 60)['played'] == 2
    after = (boundary[0], Packet(1, 20, 160, 111))
    assert jitter_buffer(after, 60)['late'] == 1
    print('\nSynthetic timing: seq send arrival deadline60 outcome')
    for p in packets:
        print(p.sequence, p.send_ms, p.arrival_ms, large['deadlines'][p.sequence],
              large['outcomes'][p.sequence])
    print('\nSynthetic buffer events: time_ms sequence action occupancy_packets')
    for row in large['occupancy']:
        print(*row)
    for b, result in ((20, small), (60, large)):
        print(f'Buffer {b} ms: played={result["played"]}, network-lost={result["lost"]}, late={result["late"]}')
    print(f'RFC-style jitter estimate: {float(rfc_jitter_ticks(packets)/8):.6f} ms')
    print('PASS: exact budgets, delays, loss/late accounting, occupancy and deadline boundaries')
    print('All arrivals are prescribed synthetic data; no network or audio measurement.')


if __name__ == '__main__':
    main()
