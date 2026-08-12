import AppKit
import CoreGraphics

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var eventTap: CFMachPort?
    var runLoopSource: CFRunLoopSource?
    var isLocked = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        updateIcon()

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Lock Keyboard", action: #selector(toggleLock), keyEquivalent: "l"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(terminate), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc func toggleLock() {
        isLocked.toggle()
        if isLocked {
            startLock()
        } else {
            stopLock()
        }
        updateIcon()
        if let menuItem = statusItem.menu?.item(at: 0) {
            menuItem.title = isLocked ? "Unlock Keyboard" : "Lock Keyboard"
        }
    }

    func startLock() {
        // Чётко указываем типы через NSEvent.EventType, включая SystemDefined (NSSystemDefined = 14)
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
                // Сбрасываем флаги (чтобы Caps Lock и языки не переключались)
                if type == .flagsChanged {
                    event.flags = CGEventFlags()
                }
                // Возвращаем nil — выкидываем нажатие
                return nil
            },
            userInfo: observer
        )

        if let eventTap = eventTap {
            runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
            CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            CGEvent.tapEnable(tap: eventTap, enable: true)
        } else {
            let alert = NSAlert()
            alert.messageText = "Permission Required"
            alert.informativeText = "Please grant 'Accessibility' permission to KeyLock in System Settings."
            alert.runModal()
            isLocked = false
        }
    }

    func stopLock() {
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            if let runLoopSource = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            }
            self.eventTap = nil
            self.runLoopSource = nil
        }
    }

    func updateIcon() {
        if let button = statusItem.button {
            let iconName = isLocked ? "lock.fill" : "lock.open.fill"
            button.image = NSImage(systemSymbolName: iconName, accessibilityDescription: nil)
        }
    }

    @objc func terminate() {
        stopLock()
        NSApplication.shared.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
