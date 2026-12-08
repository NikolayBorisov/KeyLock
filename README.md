# KeyLock 🔐

A lightweight, zero-dependency, open-source macOS menu bar utility that locks your keyboard while it's running: launch it to lock, quit it to unlock. Perfect for cleaning your MacBook keyboard without triggering unwanted keypresses or waking up the system.

![macOS 12.0+](https://img.shields.io/badge/macOS-12.0%2B-blue.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![Build Script](https://img.shields.io/badge/Build-Bash%2FSwift-orange.svg)

---

## ✨ Features

* **Zero Marketing / Zero Tracking:** Completely open-source, no analytical frameworks, no ads, no paywalls.
* **Pure Native AppKit:** Extremely lightweight, launches instantly, uses negligible memory.
* **Suppresses All Input:** Intercepts standard keys, modifier keys (Cmd, Shift, Option), `Caps Lock` layout toggles, and system-defined media keys using low-level `CGEvent` taps.
* **Nothing to Configure:** Locks on launch, unlocks on quit. The Menu Bar icon has a single item: **Unlock & Quit**.
* **Xcode-Free Build:** Clean Bash script that compiles the Swift binary, generates a custom vector icon set, packages the `.app` bundle, and registers it with `LaunchServices`.

---

## 🚀 Quick Start & Installation

### 1. Clone the repository

```bash
git clone [https://github.com/NikolayBorisov/KeyLock.git](https://github.com/NikolayBorisov/KeyLock.git)
cd KeyLock

```

### 2. Make the build script executable and run

```bash
chmod +x build.sh
./build.sh

```

The script will automatically compile the binary, generate icon assets, create `KeyLock.app`, register it, and launch it. Launching locks the keyboard right away (once the permission below is granted), so have a mouse or trackpad at hand to unlock it.

---

## 🔒 Permissions Notice

Because `KeyLock` intercepts hardware input events globally to prevent keypresses, macOS requires the **Device Control and Data Access** permission (called **Accessibility** in earlier macOS versions).

1. Open **System Settings** -> **Privacy & Security** -> **Device Control and Data Access** (or **Accessibility**).
2. Enable the toggle next to **KeyLock**.
*(If it's not in the list, drag `KeyLock.app` into that list manually).*
3. Launch KeyLock again. Without the permission it can't lock the keyboard, so it shows an alert and quits.

---

## 🧼 How to Use

1. Launch **KeyLock**. The keyboard is locked immediately, and a **Padlock icon** appears in your macOS Menu Bar.
2. Safely wipe down your MacBook keyboard with a microfiber cloth.
3. Click the icon using your trackpad/mouse and select **Unlock & Quit**.

---

## 📄 License

Distributed under the MIT License. Feel free to modify and use it however you like!
