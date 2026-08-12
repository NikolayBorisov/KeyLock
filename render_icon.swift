import AppKit

let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

let containerRect = NSRect(x: 84, y: 84, width: 856, height: 856)
let containerPath = NSBezierPath(roundedRect: containerRect, xRadius: 188, yRadius: 188)
containerPath.addClip()

let backgroundGradient = NSGradient(
    starting: NSColor(red: 0.12, green: 0.12, blue: 0.14, alpha: 1.0),
    ending: NSColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1.0)
)
backgroundGradient?.draw(in: containerRect, angle: -90)

let shacklePath = NSBezierPath()
shacklePath.lineWidth = 60
shacklePath.lineCapStyle = .round
shacklePath.move(to: NSPoint(x: 362, y: 560))
shacklePath.line(to: NSPoint(x: 362, y: 680))
shacklePath.appendArc(
    withCenter: NSPoint(x: 512, y: 680),
    radius: 150,
    startAngle: 180,
    endAngle: 0,
    clockwise: true
)
shacklePath.line(to: NSPoint(x: 662, y: 560))
NSColor.white.withAlphaComponent(0.9).setStroke()
shacklePath.stroke()

let bodyRect = NSRect(x: 312, y: 260, width: 400, height: 320)
let bodyPath = NSBezierPath(roundedRect: bodyRect, xRadius: 40, yRadius: 40)
NSColor(red: 0.95, green: 0.60, blue: 0.10, alpha: 1.0).setFill()
bodyPath.fill()

image.unlockFocus()

if let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff) {
    let png = bitmap.representation(using: .png, properties: [:])
    try? png?.write(to: URL(fileURLWithPath: "base.png"))
}
