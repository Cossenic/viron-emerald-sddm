# Viron Emerald Glass — SDDM theme

Responsive Emerald Glass login screen for Viron OS (v1.0).

- **Left:** live clock and date, host name, CPU / memory / storage readings, Shut down, Restart,
  Suspend (only when SDDM allows it) and Recovery.
- **Centre:** circular avatar, name, password field (show/hide, Caps Lock warning), Sign in.
- **Right:** users from SDDM's user model.
- **Bottom:** the session selector, populated from SDDM's session model.

Target: SDDM 0.19+ with a Qt 5.15 greeter.

The theme uses QtQuick 2.15 and a small native Qt 5 QML plugin. It does not use
QtQuick Controls, QtQuick Layouts, QtGraphicalEffects or QtQuick Window in the
greeter theme itself.

## Requirements

### Runtime

- SDDM with a Qt 5.15 greeter.
- Qt 5 Core, QML and Quick runtime libraries supplied by the SDDM / Qt installation.
- The Viron native storage and telemetry QML plugin, built for the same Qt 5 installation
  used by the greeter.

The plugin provides the `Viron.Storage 1.0` QML module.

A Qt 6 greeter is not supported by this release. Do not use a Qt 6 greeter with this theme.

### Build

- CMake 3.16 or newer.
- A C++17 compiler.
- Qt 5.15 development files for Core and QML.
- Qt 5 Declarative development package.
- pkg-config.

On Void Linux, the relevant build dependencies include:

    cmake
    pkg-config
    qt5-declarative-devel

The SDDM runtime dependency is supplied by the target system/package.

## Native system telemetry

The theme obtains system readings through the native `Viron.Storage 1.0` plugin.
It does not use QML XMLHttpRequest to read local files.

### CPU and memory

`SystemTelemetry` reads:

- `/proc/stat` for aggregate CPU time counters.
- `/proc/meminfo` for total and available memory.
- `/proc/cpuinfo` for the processor model.

CPU utilization is calculated from successive aggregate CPU counter samples.
The first sample establishes a baseline and may report `-1` (unavailable).
Subsequent samples report the calculated utilization percentage.

Memory usage is calculated as:

    MemTotal - MemAvailable

The exposed memory values are in KiB.

### Storage

`StorageVolumes` uses Qt's `QStorageInfo` to inspect mounted filesystems.

The theme prefers the root (`/`) filesystem. If it is unavailable, it selects
the first reported eligible mounted volume.

The plugin exposes the mount point, device, filesystem, total capacity,
used capacity, free capacity, available capacity and usage percentage.

These are mounted-filesystem figures, not the total capacity of physical disks.
For Btrfs, the values describe the mounted filesystem reported by Qt and should
not be interpreted as raw device allocation or pool-wide physical usage.

Virtual and non-physical filesystems are filtered by the native implementation.

### Polling

The telemetry component retains its adaptive polling schedule:

- First three samples: 1 second.
- Through sample 59: 3 seconds.
- From sample 60 onward: 30 seconds.

The component's `active` property controls its timer. The `showSystemInfo`
theme setting controls whether the system information is displayed.

No `QML_XHR_ALLOW_FILE_READ` setting or additional GreeterEnvironment entry
is required for telemetry.

If a native source cannot be read, its corresponding value remains unavailable.

## Build the native plugin

From the project directory:

    cd native/storage

    cmake -S . -B build \
      -DCMAKE_BUILD_TYPE=Release \
      -DQT5_QML_INSTALL_DIR=/usr/lib/qt5/qml

    cmake --build build --parallel 1

The build produces:

    build/qml/Viron/Storage/libvironstorageplugin.so
    build/qml/Viron/Storage/qmldir

The plugin must be built against the same Qt 5 ABI used by the SDDM greeter.

## Test the native plugin

Run the mounted-storage diagnostic:

    ./build/viron-storage-test

Run the native telemetry QML test:

    QML2_IMPORT_PATH="$PWD/build/qml" \
      qmlscene storage-telemetry-test.qml

The test displays the CPU model, CPU utilization and memory readings.

## Test the complete theme

From the project directory:

    THEME="$PWD"

    QML2_IMPORT_PATH="$THEME/native/storage/build/qml" \
      QT_QPA_PLATFORM=xcb \
      sddm-greeter --test-mode --theme "$THEME"

Always pass the actual theme directory explicitly. Confirm that the greeter
loads the project's `Main.qml`, rather than its embedded fallback theme.

The test-mode socket message:

    QLocalSocket::connectToServer: Invalid name

may appear because test mode has no running SDDM daemon socket. It does not
by itself indicate a theme failure.

## Install

The intended theme directory is:

    /usr/share/viron/sddm/themes/viron-emerald

The native QML module is installed under:

    /usr/lib/qt5/qml/Viron/Storage/

The theme and native plugin must both be installed for the system greeter
to load the theme.

For a manual installation, build the plugin first, then install the theme
directory and the plugin module using the paths above. A packaged installation
should perform these steps through the system package manager.

Select the theme in the SDDM configuration, for example:

    [Theme]
    Current=viron-emerald
    ThemeDir=/usr/share/viron/sddm/themes

Test the installed theme before making it the login screen:

    sddm-greeter --test-mode \
      --theme /usr/share/viron/sddm/themes/viron-emerald

Keep a TTY or administrator recovery route available in case a greeter fails
to load. Do not restart SDDM from an active desktop session merely to test
the theme.

## Configuration (`theme.conf`)

| Key | Default | Meaning |
|---|---|---|
| `background` | `assets/viron-wallpaper.jpg` | Wallpaper, relative to the theme directory or absolute. The bundled wallpaper gets true frosted glass; a custom image gets tinted glass. |
| `showSystemInfo` | `true` | Controls visibility of the CPU / memory / storage information block. |

## Behaviour notes

- **Power:** Shut down and Restart need a second click ("Confirm") within 3 seconds.
  Hovering or focusing a button explains it. Buttons SDDM reports as unavailable are dimmed.
- **Recovery:** Shown dimmed and unavailable; the greeter has no recovery backend yet.
  Fingerprint, trusted-phone and security-token buttons were removed because there is no
  implemented PAM backend. Add them back only together with a working authentication backend.
- **Sessions:** One selector at the bottom. The selected index is passed to `sddm.login()`.
  With no installed session, sign-in is blocked with a clear message.
- **Avatars:** Photos are clipped to a circle using a centre crop. SDDM's stock silhouette
  is treated as no picture and replaced by initials.
- **Keyboard:** Tab: password → sign in → users → session selector. Up/Down (Left/Right
  in the strip) choose a user; Enter confirms. Typing anywhere goes to the password field.
  Esc clears it.
- **Login feedback:** Busy state, wrong-password message with a shake, field re-selected
  and focused.

## Responsive layout

Three layouts are selected from the real screen size, without a global scale factor.
Each layout derives its own spacing and type scale.

| Layout | When | Composition |
|---|---|---|
| wide | Three panels fit at a readable size (e.g. ≥ 1280×720) | System + power / authentication / users |
| compact | Small landscape screens (e.g. 1024×600, 800×600) | Authentication + users; clock and power move to a top bar |
| stacked | Portrait or narrow screens | Users become a strip above the authentication panel |

The original layout validation covered 23 screen sizes, including portrait,
ultrawide and high-resolution displays. See `TESTING.md` for the historical report
and the current validation record.

## Qt version

This release targets the Qt 5.15 SDDM greeter. SDDM packages built for Qt 6
need a Qt 6-compatible theme and native plugin. Check the installed
`sddm-greeter` before configuring the theme. Do not guess a Qt version.

## Files

    Main.qml
    components/       Theme, GlassPanel, AuthPanel, UsersPanel, SessionSelector,
                      PowerRow, PowerButton, PasswordField, PrimaryButton, Avatar,
                      Icon, Spinner, ClockBlock, Meter, SystemMeters, Telemetry,
                      BrandHeader
    assets/           Wallpaper, pre-blurred wallpaper, logo
    native/storage/   Native storage and telemetry QML plugin, tests and CMake build
    theme.conf
    metadata.desktop
    preview.jpg
    LICENSE
    README.md
    TESTING.md
