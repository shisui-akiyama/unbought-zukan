import SwiftUI
import MononomaCore
struct LineIcon: View {
    let id: String?
    let size: CGFloat
    var body: some View {
        Group {
            if let id, let source = LineIconCatalog.paths[id] {
                Canvas { context, canvasSize in
                    let tokens = source.split(separator: " ").map(String.init)
                    var index = 0
                    var path = Path()
                    func point() -> CGPoint {
                        guard index + 1 < tokens.count else { index = tokens.count; return .zero }
                        let x = Double(tokens[index]) ?? 0, y = Double(tokens[index+1]) ?? 0
                        index += 2
                        return CGPoint(x: x, y: y)
                    }
                    while index < tokens.count {
                        let command = tokens[index]; index += 1
                        switch command {
                        case "M": path.move(to: point())
                        case "L": path.addLine(to: point())
                        case "Q": let control = point(); let end = point(); path.addQuadCurve(to: end, control: control)
                        case "C": let a = point(); let b = point(); let end = point(); path.addCurve(to: end, control1: a, control2: b)
                        case "Z": path.closeSubpath()
                        default: break
                        }
                    }
                    let scale = min(canvasSize.width, canvasSize.height) / 64
                    let transform = CGAffineTransform(scaleX: scale, y: scale)
                    context.stroke(path.applying(transform), with: .foreground, style: StrokeStyle(lineWidth: max(1.2, 1.9 * scale), lineCap: .round, lineJoin: .round))
                }
            } else {
                Image(systemName: IconCatalog.find(id)?.symbol ?? "square.dashed").font(.system(size: size * 0.72))
            }
        }.frame(width: size, height: size).foregroundStyle(Color.accentColor).accessibilityHidden(true)
    }
}
