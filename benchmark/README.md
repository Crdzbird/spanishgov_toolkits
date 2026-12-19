# Benchmark

How the packages compare with their published versions and with other libraries.

```sh
./run.sh      # seven rounds, about four minutes
./run.sh 15   # more rounds, for a busy computer
```

`run.sh` compiles everything ahead of time and gives the versions turns, so that
whatever else the computer is doing affects them alike. Each figure is the median
of the rounds. These are from 2026-12-19, on an Apple silicon Mac with Dart 3.14.

## Against the published versions

`felectronic_x509` 1.0.0, and `felectronic_triphase` as it was before this work,
since it is not published.

| | Before | Now | |
|---|---|---|---|
| Parse a DNIe-like certificate, RSA 2048 | 31.3 us | 4.8 us | 6.5 times |
| The same, from PEM | 41.2 us | 12.5 us | 3.3 times |
| Parse one with every extension, RSA 4096 | 82.5 us | 6.0 us | 13.8 times |
| Parse a minimal one, P-256 | 4.8 us | 3.0 us | 1.6 times |
| Parse and read nine extensions | 90.9 us | 12.4 us | 7.3 times |
| Read a hostile 64 KB integer | 783.6 ms | 3.1 ms | 251 times |
| Three-phase requests, 100 KB document | 1.2 ms | 0.3 ms | 4.1 times |
| Three-phase requests, 5 MB document | 71.2 ms | 16.3 ms | 4.4 times |

The three-phase figures leave out the network, the service and the key.

### App size

What `felectronic_dnie` adds to a release build of the same small app:

| | Without it | Published 2.0.0 | Now | Cost |
|---|---|---|---|---|
| Android, arm64 APK | 13.8 MB | 16.3 MB | 14.1 MB | 2.6 MB to 0.4 MB |
| iOS, app bundle | 12.4 MB | 101.4 MB | 60.7 MB | 89.0 MB to 48.4 MB |

On Android the published version is also missing the classes that read the card,
which R8 removes, so it cannot read a DNIe in a release build.

## Against other libraries

Each parses a certificate and reads its serial number, the subject's common name
and the expiry date. The result is checked before anything is timed.

| Library | Minimal, P-256 | DNIe-like, RSA 2048 | Every extension, RSA 4096 |
|---|---|---|---|
| **`felectronic_x509`** | **3.1 us** | **4.8 us** | **6.1 us** |
| `eid_icao` 0.1.2 | 3.1 us | 6.1 us | 8.2 us |
| `pkcs7` 1.0.6 | 10.9 us | 18.1 us | 16.3 us |
| `x509` 0.2.4+3 | 13.2 us | 38.6 us | 52.5 us |
| `x509_plus` 1.0.0 | 13.2 us | 38.9 us | 52.2 us |
| `basic_utils` 5.8.2 | 60.3 us | 172.2 us | 319.3 us |

The libraries do different amounts of work in that time. `basic_utils` starts
from PEM and always computes three fingerprints. `x509` and `x509_plus` decode
every extension, `eid_icao` the three that passports need, and `pkcs7` and this
one decode them when they are read.

## What is not measured

- Anything with a card: the secure channel, the PIN, reading and signing. No
  emulator has NFC.
- Cl@ve and the signing service, where the network and the server take nearly all
  the time. What changed there is how many requests are made.
- Phones. These are from a desktop, and only the ratios carry over.
