# KeyLock

A macOS menu bar app that locks the keyboard so you can clean it.

## Usage

1. Launch KeyLock. The keyboard locks immediately.
2. To unlock, click the padlock in the menu bar and choose **Unlock & Quit**.

## Install

Requires macOS 12 or later and Xcode Command Line Tools.

```bash
git clone https://github.com/NikolayBorisov/KeyLock.git
cd KeyLock
./build.sh
```

The script builds `KeyLock.app` in the project folder and launches it.

## Permission

KeyLock needs permission to block key presses:

1. Open **System Settings > Privacy & Security > Device Control and Data Access** (**Accessibility** in earlier macOS versions).
2. Add `KeyLock.app` and turn it on.
3. Launch KeyLock again.

## Signing

By default the app is signed ad hoc, and macOS drops the permission whenever the code changes. To keep it, sign with a code signing certificate from your keychain:

```bash
SIGN_IDENTITY="Certificate Name" ./build.sh
```

## License

[PolyForm Noncommercial 1.0.0](LICENSE). Commercial use is not allowed.
