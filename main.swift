import AppKit
import CoreGraphics

// The keyboard is locked for as long as the app is running:
// launching locks it, quitting unlocks it.
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var eventTap: CFMachPort?
    var runLoopSource: CFRunLoopSource?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard startLock() else {
            showPermissionAlert()
            NSApp.terminate(nil)
            return
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "lock.fill", accessibilityDescription: "KeyLock")

        // No key equivalent: the keyboard is locked whenever this menu is available
        let menu = NSMenu()
        let quitItem = NSMenuItem(title: "Unlock & Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        quitItem.target = NSApp
        menu.addItem(quitItem)
        statusItem.menu = menu
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopLock()
    }

    func startLock() -> Bool {
        // Spell out the types via NSEvent.EventType, including SystemDefined (NSSystemDefined = 14)
        let keyDownMask = 1 << NSEvent.EventType.keyDown.rawValue
        let keyUpMask = 1 << NSEvent.EventType.keyUp.rawValue
        let flagsMask = 1 << NSEvent.EventType.flagsChanged.rawValue
        let sysMask = 1 << NSEvent.EventType.systemDefined.rawValue

        let mask: CGEventMask = CGEventMask(keyDownMask | keyUpMask | flagsMask | sysMask)

        let observer = Unmanaged.passUnretained(self).toOpaque()

        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                // macOS can disable a tap on its own (e.g. on timeout); turn it back on to stay locked
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    if let refcon = refcon {
                        let delegate = Unmanaged<AppDelegate>.fromOpaque(refcon).takeUnretainedValue()
                        if let eventTap = delegate.eventTap {
                            CGEvent.tapEnable(tap: eventTap, enable: true)
                        }
                    }
                    return nil
                }
                // Clear the flags (so Caps Lock and input sources don't switch)
                if type == .flagsChanged {
                    event.flags = CGEventFlags()
                }
                // Return nil to drop the key press
                return nil
            },
            userInfo: observer
        )

        guard let eventTap = eventTap else { return false }

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)

        // Without permission macOS may return a tap that can't be enabled, so check that it's really on
        guard CGEvent.tapIsEnabled(tap: eventTap) else {
            stopLock()
            return false
        }
        return true
    }

    func stopLock() {
        guard let eventTap = eventTap else { return }
        // Clear the property first so the callback can't re-enable the tap
        self.eventTap = nil
        CGEvent.tapEnable(tap: eventTap, enable: false)
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
    }

    func showPermissionAlert() {
        // A menu bar app isn't active on launch, so bring the alert to the front
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Permission Required"
        alert.informativeText = """
            The keyboard is not locked. Please allow KeyLock in System Settings > Privacy & Security > \
            Device Control and Data Access (called Accessibility in earlier macOS versions), then launch it again.
            """
        alert.addButton(withTitle: "Quit")
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
