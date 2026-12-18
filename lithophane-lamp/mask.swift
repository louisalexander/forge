// People mask for litho.py (macOS): white on the people, black elsewhere.
//   swift mask.swift photo/family.jpg photo/mask.png
// Uses Apple's Vision person segmentation. The mask may be smaller than the photo; litho.py stretches it.
import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision

let args = CommandLine.arguments
guard args.count == 3 else {
    FileHandle.standardError.write("usage: swift mask.swift PHOTO MASK.png\n".data(using: .utf8)!)
    exit(2)
}
let src = URL(fileURLWithPath: args[1]), dst = URL(fileURLWithPath: args[2])

let request = VNGeneratePersonSegmentationRequest()
request.qualityLevel = .accurate
request.outputPixelFormat = kCVPixelFormatType_OneComponent8

// The URL handler applies the photo's EXIF orientation, so the mask comes out upright like the photo.
let handler = VNImageRequestHandler(url: src, options: [:])
do { try handler.perform([request]) } catch {
    FileHandle.standardError.write("mask.swift: \(error.localizedDescription)\n".data(using: .utf8)!)
    exit(1)
}
guard let buffer = request.results?.first?.pixelBuffer else {
    FileHandle.standardError.write("mask.swift: no people found in \(args[1])\n".data(using: .utf8)!)
    exit(1)
}
let image = CIImage(cvPixelBuffer: buffer)
let grey = CGColorSpace(name: CGColorSpace.linearGray)!
guard let cg = CIContext().createCGImage(image, from: image.extent, format: .L8, colorSpace: grey),
      let out = CGImageDestinationCreateWithURL(dst as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    FileHandle.standardError.write("mask.swift: cannot write \(args[2])\n".data(using: .utf8)!)
    exit(1)
}
CGImageDestinationAddImage(out, cg, nil)
guard CGImageDestinationFinalize(out) else { exit(1) }
print("\(args[2]): \(cg.width) x \(cg.height)")
