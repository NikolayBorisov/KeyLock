# KeyLock 🔐

A lightweight, zero-dependency, open-source macOS menu bar utility designed to lock your keyboard with a single click. Perfect for cleaning your MacBook keyboard without triggering unwanted keypresses or waking up the system.

![macOS 12.0+](https://img.shields.io/badge/macOS-12.0%2B-blue.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![Build Script](https://img.shields.io/badge/Build-Bash%2FSwift-orange.svg)

---

## ✨ Features

* **Zero Marketing / Zero Tracking:** Completely open-source, no analytical frameworks, no ads, no paywalls.
* **Pure Native AppKit:** Extremely lightweight, launches instantly, uses negligible memory.
* **Suppresses All Input:** Intercepts standard keys, modifier keys (Cmd, Shift, Option), `Caps Lock` layout toggles, and system-defined media keys using low-level `CGEvent` taps.
* **One-Click Control:** Resides quietly in your macOS Menu Bar.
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

The script will automatically compile the binary, generate icon assets, create `KeyLock.app`, register it, and launch it.

---

## 🔒 Permissions Notice

Because `KeyLock` intercepts hardware input events globally to prevent keypresses, macOS requires **Accessibility** permission.

1. Open **System Settings** -> **Privacy & Security** -> **Accessibility**.
2. Enable the toggle next to **KeyLock**.
*(If it's not in the list, drag `KeyLock.app` into the Accessibility window manually).*
3. Relaunch the app if prompted.

---

## 🧼 How to Use

1. Click the **Padlock icon** in your macOS Menu Bar.
2. Select **Lock Keyboard**.
3. Safely wipe down your MacBook keyboard with a microfiber cloth.
4. Click the icon again using your trackpad/mouse and select **Unlock Keyboard**.

---

## 📄 License

Distributed under the MIT License. Feel free to modify and use it however you like!
