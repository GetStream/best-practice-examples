import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
let payload = args[1]
let outPath = args[2]

let filter = CIFilter.qrCodeGenerator()
filter.message = Data(payload.utf8)
filter.correctionLevel = "M"
let scaled = filter.outputImage!.transformed(by: CGAffineTransform(scaleX: 20, y: 20))
let context = CIContext()
let cg = context.createCGImage(scaled, from: scaled.extent)!
let url = URL(fileURLWithPath: outPath)
let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, cg, nil)
CGImageDestinationFinalize(dest)
print("wrote \(outPath) \(cg.width)x\(cg.height)")
