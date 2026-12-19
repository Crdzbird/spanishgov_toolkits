# Improvement plan

What changes, in what order, and what it is worth against the code as it stood
on 2026-12-19 (`52b2f2d`). Each phase is one branch and one pull request, and
is merged only with its tests passed on an Android emulator and an iOS
simulator and with CI green.

## Where we started

What `felectronic_dnie` adds to a release build of the same small app, on
Flutter 3.50:

| | Without it | With it | Cost |
|---|---|---|---|
| Android, arm64 APK | 13.8 MB | 16.3 MB | 2.6 MB |
| iOS, app bundle | 12.4 MB | 101.4 MB | 89.0 MB |

On iOS the transpiled Java runtime is linked twice: its 2,882 classes are in
the app binary and again in the plugin framework.

The analysis was meant to find slow code. It mostly found wrong code, so
correctness comes first.

## Phases

| | Phase | What it fixes | Status |
|---|---|---|---|
| 1 | DNIe correctness | PIN check, release builds, lost errors, leaked keys | Done |
| 2 | Toolchain and CI | Dependencies, native SDK levels, native tests in CI | Done |
| 3 | Certificates | Signing with the wrong key, a password on screen, false import results | Done |
| 4 | X.509 | Dropped extensions, accents, quadratic integers | Done |
| 5 | Cl@ve | Lost sessions, polling, repeated discovery | Done |
| 6 | Three-phase signing | Silent failures, speed, the second Kotlin implementation | Done |
| 7 | iOS size | One copy of the runtime | Done, with phase 3 |
| 8 | Web and desktop | Which packages can run there, and making them do it | Done |
| 9 | Benchmark | Against the published versions and other libraries | Done |
| 10 | Cleanup | One style everywhere, and no test file over 100 lines | Done |

### 1. DNIe correctness

| Before | After |
|---|---|
| `verifyPin` accepted any PIN on both platforms: it read the certificate, which needs only the CAN | The card checks the PIN |
| No Android release build could read a DNIe: R8 removed the key store classes, which jmulticard names in strings | The plugin ships the rule that keeps them |
| Android error codes were class names, which R8 renames | Codes are spelled out |
| iOS dropped every native error, so a wrong PIN, a timeout or a dismissed sheet left Dart waiting forever | One reply per operation, whatever ends it |
| iOS broadcast the card's session keys and decrypted traffic to the whole app; Android logged the traffic in release builds | Neither does |
| Names lost their given name and the NIF came back empty on Android; iOS left out the issuer and the validity | Both decoded once, in Dart, from the certificate |
| `readFullIdentity` read the card twice | It reads it once |
| iOS ignored `timeout` | It keeps to it, with the same bounds as Android |
| `kotlin-stdlib` 2.1.0 under a 2.4.20 compiler broke coroutine cancellation when debugging | The same version |

### 2. Toolchain and CI

| | Before | After |
|---|---|---|
| Tests of native code in CI | Swift protocol package only | Kotlin, Swift, and end to end on both platforms |
| Release build in CI | None | Fails if R8 removes the DNIe key store |
| Android SDK level | 35 | 36 |
| BouncyCastle | 1.78.1 | 1.87 |
| Coroutines | 1.9.0 | 1.11.0 |
| Android dependencies nothing used | 8 | 0 |
| `flutter_appauth` | 12 | 13 |
| `flutter_secure_storage` | 10 | 11 |
| `xml` | 6 | 6 or 7 |
| Pigeon, DNIe bindings | 27 | 31 |

### 3. Certificates

| Before | After |
|---|---|
| On Android, the system installer showed the password of an imported certificate as its suggested name | The name is the alias, or nothing |
| `CertificateSession` signed with the current default and sent its own chain, which could belong to another certificate | It signs with its own certificate |
| Android signed with the last certificate picked, not the one set as default | It uses the default |
| An import succeeded as soon as the Android installer opened | It reports whether it was installed, cancelled, or had a wrong password |
| Apps had to add a Gradle module for a prebuilt AAR | Nothing to add |
| iOS evaluated the trust of every certificate, on the main thread, to find one | It compares serial numbers, off the main thread |
| iOS needed CocoaPods | Swift Package Manager works too |
| Two identical Dart classes, a 613 line plugin and a 518 line Keychain class | One shared class, and no hand-written file over 160 lines |

### 4. X.509

| | Before | After |
|---|---|---|
| Parse a certificate | 31 us | 4.8 us |
| Read a 256 KB integer | 13.5 s | under 0.1 s |
| Certificate with unique identifiers | Loses every extension | Keeps them |
| Latin-1 name | Garbled | Read |
| Repeated attribute | Last value only | Every value |
| Impossible date | Accepted | Refused |
| Longest file | 404 lines | 100 lines |

Compared field by field with the published 1.0.0 on 49 valid certificates, the
only differences are the repeated attributes it used to lose. On 6,000 corrupted
ones, nothing but `FormatException` is thrown.

### 5. Cl@ve

| Before | After |
|---|---|
| A rotated refresh token was dropped, and two refreshes at once logged the user out | It is stored, and they share one request |
| Any refusal to refresh logged the user out, even a temporary one | Only a spent refresh token does |
| A login without a refresh token kept the last user's | It replaces the whole session |
| `logout` waited up to 30 seconds for the server before forgetting the tokens | It forgets them first |
| A lost connection ended Cl@ve Movil polling | It goes on until the timeout |
| `validateToken` always refreshed: two requests | One, while the token is fresh |
| Login and refresh fetched the discovery document each time | Not if the configuration names the endpoints |
| One 487 line repository | 45 files, none over 106 lines |

### 6. Three-phase signing

| | Before | After |
|---|---|---|
| Both requests for a 20 MB document | 284 ms | 69 ms |
| Both requests for a 100 KB document | 1.17 ms | 0.29 ms |
| The service answers `OK` with nothing | An empty signature, as a success | A failure |
| A session with several payloads | Only the first is signed | All are |
| Native Android implementation | 10 files, Retrofit and OkHttp | 2 files, no libraries |
| Tests of the native implementation | None | Every field it sends, and every failure |

Peak memory did not change: the document is sent as text, whole.

The native Android signer stays native, so that the card is only held once. It
sends exactly what the old one did, compared byte for byte against a local
server.

**A mistake of phase 1, fixed here:** it broke `signCades` on Android, which
threw an exception after a successful signature. It was never released. The
tests above would have caught it.

### 7. iOS size

| Release app | Before | After |
|---|---|---|
| App bundle | 101.4 MB | 60.7 MB |
| Cost of the plugin | 89.0 MB | 48.4 MB |

The Java runtime is linked once, into the app. This came with phase 3, because
the same double linking made the first clean build fail, and removing the
certificates plugin from CocoaPods made that happen every time.

What is left is the runtime itself. It is loaded whole, because it finds some
classes by name. Leaving parts out could break a card operation in a way no
test here would show, so it waits for the native Swift port to replace it.

### 8. Web and desktop

| | Before | After |
|---|---|---|
| Compiles for the web | X.509 and three-phase | Every package |
| Tests run in a browser | None | 332, in CI |
| DNIe operation without NFC support | "Unable to establish connection on channel" | `DnieUnsupportedError` |
| Cl@ve login without a browser plugin | `MissingPluginException` | A `ClaveError` that says what to do |
| `AppleCertificates.isSupported` on macOS | `true`, and then nothing worked | `false` |

Device certificates on macOS are not done. They would use the user's own
keychain, and testing that needs a signed app with a keychain entitlement.
Shipping code that handles private keys untested is worse than not having it.

### 9. Benchmark

The code and the results are in [benchmark](../benchmark/README.md). In short:

| | Published | Now |
|---|---|---|
| Parse a DNIe-like certificate | 31.3 us | 4.8 us |
| The fastest other library, of five | 6.1 us | |
| `felectronic_dnie` in an Android app | 2.6 MB | 0.4 MB |
| `felectronic_dnie` in an iOS app | 89.0 MB | 48.4 MB |

It showed that `eid_icao` was still faster than the rewritten parser, so dates and
object identifiers are now read without regular expressions or buffers, which
took another third off.

### 10. Cleanup

Nothing here changes what a package does.

- The 20 test files over 100 lines are now 66, named after what they test,
  and their fakes are in `test/helpers`. The same 404 tests run.
- Comments inside functions moved to the documentation of the function or test
  they explain, or were dropped if they repeated the code.
- Plain punctuation replaces dashes, arrows and emoji in code, comments and
  documentation.

Three kinds of file stay longer, because a tool needs each in one piece: the
Pigeon definitions, generated code and the generated test certificates.

## What is still open

The Swift port of the card protocol, `DnieProtocol`, has 159 passing tests but has
never talked to a card, so the transpiled Java code stays until it has.

`felectronic_dnie_ios` was listed here as unable to support Swift Package Manager
before that port replaced the transpiled code. That was wrong, and it supports it
now: Swift and Objective-C cannot share a target, but they can have one each.
Against a fake card, 27 scripted conversations send the same bytes as before.

## What only a card can prove

No test here has read a DNIe with its CAN and PIN. Emulators and simulators
have no NFC, so the card protocol, the PIN check and signing are tested up to
the point where the card would answer, and no further. Try these on a phone
before relying on a release:

- `verifyPin` with the right PIN, and once with a wrong one. A wrong PIN uses
  up an attempt, and the card locks after three.
- `sign` and `readFullIdentity` on both platforms, in a release build.
