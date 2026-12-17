# TCP Monitoring on Linux

## Conference presentation — TCP refresher and introduction to `ss --tcp --info`

**Audience:** Linux engineers, developers, systems administrators and networking engineers.  
**Duration:** Approximately 4–5 minutes for the refresher, before the main monitoring presentation.

**Central question:** What is limiting this TCP connection right now?

## Opening narrative

TCP is arguably one of the most successful pieces of software infrastructure ever developed. It runs billions of connections, across networks ranging from loopback interfaces to intercontinental links, and most of the time it just works.

In fact, TCP works so well that many of us have stopped thinking about how it works.

Underneath every TCP connection is a remarkably sophisticated, continuously adapting control system. It measures latency, detects loss, estimates delivery rates, manages congestion and reacts to the behaviour of applications at both ends.

Linux already exposes much of this information. We just need to know where to look, what the numbers mean, and how to interpret them.

---

## Slide 1 — TCP: The protocol we take for granted

**TCP is not simply a reliable transport protocol. It is a continuously adapting feedback control system.**

```mermaid
sequenceDiagram
    participant S as TCP sender
    participant R as TCP receiver
    S->>R: Data segment 1
    S->>R: Data segment 2
    S->>R: Data segment 3
    R-->>S: Cumulative ACK + advertised receive window
    Note over S: Measure, adapt, transmit
```

- **Reliability:** sequence numbers, acknowledgements and retransmissions.
- **Flow control:** avoid overwhelming the receiver.
- **Congestion control:** avoid overwhelming the network.
- **Loss recovery:** detect and recover missing data.
- **Adaptive timing:** estimate RTT and retransmission timeouts.
- **Pacing:** regulate the rate at which packets enter the network.

### Speaker notes

Every TCP connection has independent state in each direction. The sender continuously measures and adapts to the network and receiving application. Linux exposes much of this control loop's internal state.

Avoid spending time on the three-way handshake or OSI model; focus on concepts that will help interpret socket telemetry.

---

## Slide 2 — How much data can TCP have in flight?

```text
                  Unacknowledged data in flight
             |<-------------------------------->|
 TCP sender  [====][====][====][====][====][====]  TCP receiver
             ----------------------------------->  Data
             <-----------------------------------  ACKs

             CWND: sender's congestion window
             RWND: receiver's advertised window
```

- **CWND:** sender-side congestion control limit.
- **RWND:** receiver-advertised flow control limit.
- **Effective flight-size limit:** approximately `min(CWND, RWND)` when both are expressed in bytes.
- Actual flight size may be smaller due to application behaviour, pacing, buffering or recovery.

### Bandwidth-delay product (BDP)

The amount of data that must be in flight to fully utilize a path under ideal steady-state conditions.

```text
BDP (bytes) = bandwidth (bits/s) × RTT (seconds) / 8
BDP (MB)    = bandwidth (Gbps) × RTT (ms) / 8

Ideal window-limited throughput (Gbps) = window (MB) × 8 / RTT (ms)
```

| Bandwidth | RTT | BDP |
|---:|---:|---:|
| 1 Gbps | 1 ms | 125 KB |
| 10 Gbps | 1 ms | 1.25 MB |
| 10 Gbps | 10 ms | 12.5 MB |
| 100 Gbps | 10 ms | 125 MB |
| 100 Gbps | 50 ms | 625 MB |
| 400 Gbps | 50 ms | 2.5 GB |

All units in this table are decimal.

### Speaker notes

You can have a perfectly healthy 100 Gbps network, zero packet loss, and still achieve terrible single-flow throughput because your TCP windows are too small.

The maximum scaled advertised TCP receive window is 65,535 × 2^14 bytes (approximately 1 GiB), per RFC 7323. A 400 Gbps path with 50 ms RTT therefore cannot be filled by a single conventional TCP flow, even with the maximum receive window.

### Optional live demonstration

Use a 100 Gbps path with 10 ms RTT (125 MB BDP):

| Effective window | Ideal throughput ceiling | Link utilization |
|---:|---:|---:|
| 1 MB | 0.8 Gbps | 0.8% |
| 16 MB | 12.8 Gbps | 12.8% |
| 64 MB | 51.2 Gbps | 51.2% |
| 125 MB | 100 Gbps | 100% |

These are idealized upper bounds, excluding overhead, loss and application limitations.

---

## Slide 3 — TCP is continuously adapting

```text
 CWND
   ^                 Loss                 Loss
   |                 /|                   /|
   |               /  |                 /  |
   |             /    |               /    |
   |          __/     |_____________/      |____/
   |       __/
   |    __/
   |___/
   +------------------------------------------------> Time
      Slow start       Congestion avoidance / recovery
```

Illustrative Reno-style behaviour only; CUBIC and BBR behave differently.

| Observed signal | TCP mechanism |
|---|---|
| Round-trip time | SRTT, RTTVAR, RTO |
| Packet loss | Retransmission, SACK, RACK |
| Network congestion | CWND, ECN, congestion control |
| Receiver capacity | Advertised receive window |
| Delivery rate | Bandwidth estimation |
| Transmission rate | Pacing |
| Application behaviour | Application-limited detection |

### Linux congestion control algorithms

- **Reno:** traditional additive increase, multiplicative decrease.
- **CUBIC:** widely used loss-based congestion control with cubic window growth.
- **BBR:** model-based congestion control using bandwidth and propagation-delay estimates.
- **DCTCP:** ECN-based congestion control designed for data center environments.

### Speaker notes

Two TCP connections traversing exactly the same network can have very different performance. They have independent congestion windows, RTT estimates, loss histories, application behaviour and potentially different congestion control algorithms.

---

## Slide 4 — TCP acronym survival guide

Reference slide: allow attendees approximately 20–30 seconds to photograph it or scan a QR code.

| Acronym | Meaning | Acronym | Meaning |
|---|---|---|---|
| RTT | Round-Trip Time | ACK | Acknowledgement |
| SRTT | Smoothed RTT | SACK | Selective Acknowledgement |
| RTTVAR | RTT Variation | DSACK | Duplicate SACK |
| BDP | Bandwidth-Delay Product | RTO | Retransmission Timeout |
| CWND | Congestion Window | RACK | Recent ACKnowledgment |
| RWND | Receive Window | TLP | Tail Loss Probe |
| SSTHRESH | Slow Start Threshold | ECN | Explicit Congestion Notification |
| MSS | Maximum Segment Size | CE | Congestion Experienced |
| MTU | Maximum Transmission Unit | CC | Congestion Control |
| PMTU | Path MTU | BBR | Bottleneck Bandwidth and Round-trip propagation time |
| WS | Window Scaling | DCTCP | Data Center TCP |

**QR code placeholder:** Link to a public repository or conference resource page containing this cheat sheet, slides, commands and sample outputs. Generate the QR code once the permanent URL is known.

---

## Slide 5 — TCP through the eyes of Linux

```bash
ss --tcp --info --numeric

# Established connections only
ss -tin state established
```

Illustrative output (not a captured live socket):

```text
ESTAB  0  0  10.0.0.1:443  10.0.0.2:52314
    cubic wscale:7,7 rto:210 rtt:10.2/0.8
    mss:1448 pmtu:1500 rcvmss:1448 cwnd:128 ssthresh:96
    bytes_sent:18432000 bytes_acked:18246656
    segs_out:12730 segs_in:6400 send 145Mbps
    pacing_rate 180Mbps delivery_rate 140Mbps
    busy:1052ms retrans:0/12 minrtt:9.8 snd_wnd:1048576
```

### Mapping TCP concepts to Linux telemetry

| `ss` field | Meaning | Units / type |
|---|---|---|
| `cubic` | Active congestion control algorithm | Name |
| `wscale` | Send and receive window scaling shifts | Bits of shift |
| `rtt` | Smoothed RTT / RTT variation | ms, estimates |
| `minrtt` | Minimum RTT estimate | ms |
| `rto` | Retransmission timeout | ms |
| `mss` | Current send MSS | Bytes |
| `pmtu` | Path MTU | Bytes |
| `rcvmss` | Receive MSS estimate | Bytes |
| `cwnd` | Congestion window | Segments, gauge |
| `ssthresh` | Slow start threshold | Segments, gauge |
| `snd_wnd` | Peer's advertised receive window | Bytes, gauge |
| `send` | CWND × MSS × 8 / SRTT | bits/s, estimate |
| `pacing_rate` | Configured pacing rate | bits/s, gauge |
| `delivery_rate` | Estimated delivery rate from ACK-based sampling | bits/s, estimate |
| `bytes_sent` | Data bytes transmitted, including retransmissions | Bytes, counter |
| `bytes_acked` | Data bytes acknowledged | Bytes, counter |
| `segs_out` / `segs_in` | Segments sent / received | Counters |
| `retrans` | Currently outstanding retransmitted segments / total retransmissions | Gauge / counter |
| `busy` | Cumulative time busy sending data | ms |
| `rwnd_limited` | Cumulative time limited by peer receive window | ms |
| `sndbuf_limited` | Cumulative time limited by local send buffer | ms |
| `app_limited` | Delivery-rate sample marked application-limited | Flag |
| `notsent` | Bytes queued but not yet transmitted | Bytes, gauge |

### Worked interpretation

For the example socket:

```text
CWND in bytes = 128 × 1448 = 185,344 bytes
CWND-based rate = 185,344 × 8 / 0.0102 ≈ 145.4 Mbps
Peer receive window = 1,048,576 bytes
```

The congestion window is smaller than the advertised receive window. The estimated `send` rate is consistent with the congestion window and RTT, but a single snapshot does not establish that congestion control is the actual throughput bottleneck.

### Important monitoring caveats

- Not all fields have the same units: segments, bytes, milliseconds and bits per second all appear together.
- Distinguish gauges, cumulative counters, flags and estimates.
- `send` is a calculated rate, not measured throughput.
- `delivery_rate` is a sampled estimate, not necessarily the average application throughput.
- Use counter deltas over time to calculate interval rates.
- `ss` exposes a snapshot; transient events between observations can be missed.
- Field availability and formatting depend on kernel and iproute2 versions.
- An absent field is not necessarily a zero value.

---

## Main presentation transition — What is limiting this TCP connection?

| Possible limitation | Relevant telemetry |
|---|---|
| Congestion control | `cwnd`, `mss`, `rtt`, `send`, `ssthresh` |
| Receiver flow control | `snd_wnd`, `rwnd_limited` |
| Local send buffer | `sndbuf_limited`, `notsent`, socket memory |
| Application | `app_limited`, `notsent`, byte counter deltas |
| Network latency / queueing | `rtt`, `minrtt`, RTT variation |
| Loss / recovery | `retrans`, loss counters, SACK-related state |
| Pacing | `pacing_rate`, `delivery_rate` |

Use multiple signals and observations over time rather than treating any individual field as definitive proof of a bottleneck.

## Suggested timing

| Slide | Topic | Duration |
|---|---|---:|
| 1 | TCP as a feedback control system | 1 minute |
| 2 | Windows, data in flight and BDP | 2 minutes |
| 3 | Congestion control and adaptation | 1 minute |
| 4 | Acronym cheat sheet and QR code | 30 seconds |
| 5 onward | Linux TCP monitoring | Main presentation |

## Technical references

- [RFC 9293 — Transmission Control Protocol](https://www.rfc-editor.org/rfc/rfc9293)
- [RFC 5681 — TCP Congestion Control](https://www.rfc-editor.org/rfc/rfc5681)
- [RFC 7323 — TCP Extensions for High Performance](https://www.rfc-editor.org/rfc/rfc7323)
- [RFC 6298 — Computing TCP's Retransmission Timer](https://www.rfc-editor.org/rfc/rfc6298)
- [RFC 2018 — TCP Selective Acknowledgment Options](https://www.rfc-editor.org/rfc/rfc2018)
- [RFC 8985 — The RACK-TLP Loss Detection Algorithm for TCP](https://www.rfc-editor.org/rfc/rfc8985)
- [RFC 9438 — CUBIC for Fast and Long-Distance Networks](https://www.rfc-editor.org/rfc/rfc9438)
- [RFC 3168 — Explicit Congestion Notification](https://www.rfc-editor.org/rfc/rfc3168)
- [RFC 8257 — Data Center TCP](https://www.rfc-editor.org/rfc/rfc8257)
- [Linux ss(8) manual](https://man7.org/linux/man-pages/man8/ss.8.html)
- [Linux TCP_INFO UAPI definition](https://github.com/torvalds/linux/blob/master/include/uapi/linux/tcp.h)
- [iproute2 ss source](https://github.com/iproute2/iproute2/blob/main/misc/ss.c)
