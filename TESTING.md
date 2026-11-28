# Testing report — Viron Emerald Glass 1.0

## Environment
Qt 5.15.13 (QtQuick 2.15), SDDM 0.20.0 greeter (`sddm-greeter --test-mode`), Xvfb, software scene graph.
Two harnesses were used:

1. **The real `sddm-greeter` in test mode** with the real `UserModel` / `SessionModel`
   (system users, `.face.icon` photos, `/usr/share/xsessions` + `wayland-sessions` entries).
2. **A Qt 5.15 host** that provides mock `sddm`, `userModel`, `sessionModel`, `keyboard` and `config`
   objects with SDDM's names, roles and signals, drives real mouse and keyboard events, takes
   screenshots and records every call the theme makes (`login`, `powerOff`, `reboot`, `suspend`).
   Mock objects deliberately omit properties that real SDDM does not have (e.g. `sessionModel.count`).

## Validated
| Area | Result |
|---|---|
| `qmllint` (Qt 5.15) on all 18 QML files | clean |
| Asset, config and metadata references; duplicate object ids; forbidden/extra imports | no problems; only `QtQuick 2.15` imported |
| Runtime output in every run | no QML warnings or errors (see "Harmless output") |
| Real greeter with real users and sessions | loads; users, avatars and session selector populated |
| Layout at 23 sizes (1024×600, 1280×720, 1366×768, 1536×864, 1536×960, 1920×1080, 2560×1440, 3840×2160, 3440×1440, 2560×1080, 1024×768, 800×600, 720×1280, 1920×1200, 1280×800, 1600×900, 1680×1050, 2048×1152, 1440×900, 900×1600, 768×1024, 600×800, 1080×1920) | programmatic check: every panel inside the screen, no overlaps, selector clear of panels; screenshots reviewed |
| Qt scale factor 2 (simulated HiDPI) | renders correctly |
| Enter and the Sign in button call `sddm.login(user, password, sessionIndex)` with the right user, password length and session | pass |
| Failed login: busy cleared, error text, shake, password re-selected and focused | pass (via emitted `loginFailed`) |
| Successful login: exit fade starts | pass (via emitted `loginSucceeded`) |
| User click selects the user, clears the password, focuses the field; arrow keys + Enter | pass, incl. 15 users with long names |
| Session popup: open, select by click, close with Escape; chosen index reaches `sddm.login` | pass |
| Shut down / Restart: two-step confirm, confirm expires after 3 s; Suspend; correct SDDM call counts; Recovery never calls anything | pass (wide, compact and stacked layouts) |
| Caps Lock warning, show/hide password, Esc clears, typing from any control goes to the field, Tab order | pass |
| No installed session: clear error, sign-in blocked, `sddm.login` never called | pass |
| Circular avatar from a non-square photo (centre crop); stock SDDM silhouette → initials | pass in the real greeter |
| Custom `background`, `showSystemInfo=false`, single user, very long names, no power rights | pass |
| CPU / memory / disk readings | real values read from `/proc` in the test machine |

Automated suite: 19 interaction checks (all pass) and 23 layout checks (all pass).

## Defects found by testing and fixed
* Real SDDM's `SessionModel` has no `count` property (the first mock hid this): the selector would have
  reported "no session". Now counted through a Repeater.
* SDDM's stock avatar is an almost invisible dark silhouette; initials are shown instead.
* Canvas images must be loaded by URL; hidden Canvas items drop paint requests; supersampled
  canvases are cropped, not scaled. All fixed.
* Left panel overflowed at 720p; avatar overflowed short panels; a property named `onAccent`
  collided with QML's signal-handler naming. All fixed.

## Harmless output (environment, not theme defects)
* `QLocalSocket::connectToServer: Invalid name`: test mode has no SDDM daemon socket.
* `XMLHttpRequest: Using GET on a local file is dangerous…`: Qt 5.15 notice for the `/proc` readings;
  set `QML_XHR_ALLOW_FILE_READ=1` (see README) to silence it.
* `XDG_RUNTIME_DIR not set`, xcb size-hint notes: headless X server.

## Not validated — needs a real SDDM login environment
* A real PAM login (success and failure), session start and the exit fade timing with the real daemon.
* Real power actions (`powerOff`/`reboot`/`suspend`) with elogind/systemd/runit; only the calls are verified.
* GPU (OpenGL) rendering; the software scene graph was used. Canvas drawing is backend independent
  but this was not run on real graphics hardware.
* Real monitors / DPI settings, and the exact fonts installed on Viron OS.
* Wayland greeter, Qt 6 greeters (a different theme API), and Void-specific packaging.
* Telemetry on Viron OS itself: it works wherever Qt allows local-file reads; otherwise the rows read
  "Unavailable".
* The bundled wallpaper is 1024×683; on 2560×1440 and 3840×2160 screens it is upscaled and soft.
  A higher-resolution master can be dropped in via `background` (custom images get tinted glass).

---

## Current Viron OS validation — 2026-11-28

This section records the native telemetry migration and current SDDM theme
validation on the Viron OS development environment. It supplements the
historical test report above; it does not claim that every historical test
was repeated on this host.

### Environment

- Void Linux, musl.
- Qt 5.15.11.
- SDDM 0.21.0_2.
- Qt 5 SDDM greeter.
- KDE Wayland desktop; SDDM test preview launched with the XCB platform.
- Native plugin compiled locally with CMake and the system C++ toolchain.

### Native plugin build

| Check | Result |
|---|---|
| CMake configuration | Passed |
| C++17 native plugin build | Passed |
| StorageVolumes compilation | Passed |
| SystemTelemetry compilation | Passed |
| QML plugin metadata discovery | Passed |
| Native plugin loading | Passed |
| Unresolved StorageVolumes symbols | None after clean rebuild |

### Native storage diagnostic

The diagnostic detected two eligible mounted filesystems:

| Mount | Device | Filesystem |
|---|---|---|
| `/` | `/dev/mmcblk0p2` | btrfs |
| `/boot/efi` | `/dev/mmcblk0p1` | vfat |

The root filesystem reported approximately 115.48 GiB total, 52.78 GiB used
and 62.70 GiB free at the time of the test.

### Native telemetry diagnostic

The QML test successfully loaded `Viron.Storage 1.0` and instantiated
`SystemTelemetry`.

Observed readings included:

- CPU model: Intel(R) Atom(TM) x5-Z8350 CPU @ 1.44GHz.
- Total memory: approximately 3.69 GiB.
- Memory used: approximately 2.24 GiB.
- CPU utilization: successive samples produced changing numeric percentages.
- First CPU sample: `-1`, as expected while establishing the baseline.

### QML and complete theme validation

| Check | Result |
|---|---|
| `qmllint` on Main.qml and component QML files | Passed; no reported diagnostics |
| Native telemetry QML test | Passed |
| Complete SDDM theme test mode | Passed |
| Actual project Main.qml loaded | Confirmed |
| Display creation | Confirmed at 1920×1200 |
| Embedded theme fallback | Not observed |
| XMLHttpRequest local-file warnings | Not observed |
| QFont::fromString warnings | Not observed |

The expected test-mode socket message was not treated as a theme defect.

### Not yet validated

- Actual PAM authentication through the running SDDM daemon.
- Real session start and exit-fade timing.
- Real power operations through SDDM and the host's power-management stack.
- Installed-system execution after packaging.
- XBPS package build, dependency resolution and package installation.
- Qt 6 greeter compatibility; this release targets Qt 5.
- Repeated long-duration telemetry operation and recovery after temporary `/proc`
  read failures.
