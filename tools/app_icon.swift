// The app's icon, composed from a 2880x2160 still of Play Demo's end picture (Modern look: the
// released picture through Super-xBR, as the app draws it). Run by tools/app_icon.sh, which makes the
// still and turns this tool's 1024x1024 PNG into Data/AppIcon/AppIcon.icns.
//
// usage: swift tools/app_icon.swift <still.png> <out.png>
//
// Apple's macOS icon grid: an 824-point rounded square centred on a 1024 canvas, with a soft shadow.
// Inside it a very dark blue gradient (so the icon keeps its outline on a dark Dock), and the two nuts
// laid over it with "lighten", so the picture's black lets the gradient through. No other change to
// the picture. Development tool only: the app and build.sh never run it.
import AppKit
import CoreGraphics

let arguments = CommandLine.arguments
guard arguments.count == 3,
      let still = NSImage(contentsOfFile: arguments[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil),
      still.width == 2880, still.height == 2160 else {
    FileHandle.standardError.write("usage: swift tools/app_icon.swift <2880x2160 still.png> <out.png>\n".data(using: .utf8)!)
    exit(1)
}

let size = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .high

let box = CGRect(x: 100, y: 100, width: 824, height: 824)
let shape = CGPath(roundedRect: box, cornerWidth: 185.4, cornerHeight: 185.4, transform: nil)

context.saveGState()
context.setShadow(offset: CGSize(width: 0, height: -10), blur: 28, color: CGColor(gray: 0, alpha: 0.45))
context.addPath(shape)
context.setFillColor(CGColor(gray: 0, alpha: 1))
context.fillPath()
context.restoreGState()

context.saveGState()
context.addPath(shape)
context.clip()
let gradient = CGGradient(colorsSpace: space,
                          colors: [CGColor(srgbRed: 0.10, green: 0.14, blue: 0.22, alpha: 1),
                                   CGColor(srgbRed: 0.01, green: 0.02, blue: 0.04, alpha: 1)] as CFArray,
                          locations: [0, 1])!
context.drawLinearGradient(gradient, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])

// In the still the nuts span about x 105...2745 and y 390...1980 (from the top). Their width is fitted
// to 92% of the rounded square, and their middle to its middle.
let nutsWidth = 2640.0, nutsCentreX = 1425.0, nutsCentreY = 1185.0
let scale = 824.0 * 0.92 / nutsWidth
let width = 2880.0 * scale, height = 2160.0 * scale
let left = 512 - nutsCentreX * scale
let top = 512 - nutsCentreY * scale
context.setBlendMode(.lighten)
context.draw(still, in: CGRect(x: left, y: Double(size) - top - height, width: width, height: height))
context.restoreGState()

let picture = NSBitmapImageRep(cgImage: context.makeImage()!)
try picture.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: arguments[2]))
print("Wrote \(arguments[2])")
