import SwiftUI

// MARK: - Pixel Sprite Renderer

struct PixelSprite: View {
    let pixels: [[Int]]
    let color: Color
    let pixelSize: CGFloat

    init(_ pixels: [[Int]], color: Color, pixelSize: CGFloat = 3) {
        self.pixels = pixels
        self.color = color
        self.pixelSize = pixelSize
    }

    var body: some View {
        Canvas { context, _ in
            for (row, line) in pixels.enumerated() {
                for (col, val) in line.enumerated() {
                    guard val == 1 else { continue }
                    let rect = CGRect(
                        x: CGFloat(col) * pixelSize,
                        y: CGFloat(row) * pixelSize,
                        width: pixelSize,
                        height: pixelSize
                    )
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .frame(
            width: CGFloat(pixels.first?.count ?? 0) * pixelSize,
            height: CGFloat(pixels.count) * pixelSize
        )
    }
}

// MARK: - Pixel Border Box

struct PixelBorder<Content: View>: View {
    let borderColor: Color
    let fillColor: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background(fillColor)
            .overlay(
                Rectangle()
                    .strokeBorder(borderColor, lineWidth: 2)
            )
            .overlay(
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let p: CGFloat = 2
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addLine(to: CGPoint(x: p, y: 0))
                        path.addLine(to: CGPoint(x: p, y: p))
                        path.addLine(to: CGPoint(x: 0, y: p))
                        path.move(to: CGPoint(x: w - p, y: 0))
                        path.addLine(to: CGPoint(x: w, y: 0))
                        path.addLine(to: CGPoint(x: w, y: p))
                        path.addLine(to: CGPoint(x: w - p, y: p))
                        path.move(to: CGPoint(x: 0, y: h - p))
                        path.addLine(to: CGPoint(x: p, y: h - p))
                        path.addLine(to: CGPoint(x: p, y: h))
                        path.addLine(to: CGPoint(x: 0, y: h))
                        path.move(to: CGPoint(x: w - p, y: h - p))
                        path.addLine(to: CGPoint(x: w, y: h - p))
                        path.addLine(to: CGPoint(x: w, y: h))
                        path.addLine(to: CGPoint(x: w - p, y: h))
                    }
                    .fill(fillColor)
                }
            )
    }
}

// MARK: - Scanline Overlay (CRT effect)

struct ScanlineOverlay: View {
    let lineSpacing: CGFloat
    let opacity: Double

    init(lineSpacing: CGFloat = 3, opacity: Double = 0.06) {
        self.lineSpacing = lineSpacing
        self.opacity = opacity
    }

    var body: some View {
        GeometryReader { _ in
            Canvas { context, size in
                var y: CGFloat = 0
                while y < size.height {
                    let rect = CGRect(x: 0, y: y, width: size.width, height: 1)
                    context.fill(Path(rect), with: .color(.black))
                    y += lineSpacing
                }
            }
            .opacity(opacity)
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Pixel Progress Bar

struct PixelProgressBar: View {
    let progress: Double
    let color: Color
    let height: CGFloat

    init(progress: Double = 1.0, color: Color = Pixel.green, height: CGFloat = 4) {
        self.progress = progress
        self.color = color
        self.height = height
    }

    var body: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let filledWidth = totalWidth * progress
            let blockSize = height
            let blocks = Int(filledWidth / blockSize)

            HStack(spacing: 1) {
                ForEach(0..<blocks, id: \.self) { i in
                    Rectangle()
                        .fill(color.opacity(Double(i) / Double(max(blocks, 1)) * 0.5 + 0.5))
                        .frame(width: blockSize - 1, height: blockSize)
                }
            }
            .frame(width: totalWidth, height: blockSize, alignment: .leading)
        }
        .frame(height: height)
    }
}

// MARK: - Blinking Cursor

struct BlinkingCursor: View {
    @State private var visible = true

    var body: some View {
        Rectangle()
            .fill(Pixel.green)
            .frame(width: 6, height: 10)
            .opacity(visible ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    visible = false
                }
            }
    }
}

// MARK: - Pixel Divider

struct PixelDivider: View {
    let color: Color

    init(_ color: Color = Pixel.border) {
        self.color = color
    }

    var body: some View {
        GeometryReader { _ in
            Canvas { context, size in
                var x: CGFloat = 0
                let dash: CGFloat = 4
                let gap: CGFloat = 4
                while x < size.width {
                    let rect = CGRect(x: x, y: 0, width: dash, height: 1)
                    context.fill(Path(rect), with: .color(color))
                    x += dash + gap
                }
            }
        }
        .frame(height: 1)
    }
}

// MARK: - Pixel Blink Modifier

struct PixelBlinkModifier: ViewModifier {
    let isActive: Bool
    @State private var blinkOn = true

    func body(content: Content) -> some View {
        content
            .opacity(isActive && !blinkOn ? 0.3 : 1.0)
            .onChange(of: isActive) { _, active in
                if active { startBlink() }
            }
            .onAppear {
                if isActive { startBlink() }
            }
    }

    private func startBlink() {
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
            blinkOn.toggle()
        }
    }
}

extension View {
    func pixelBlink(when active: Bool) -> some View {
        modifier(PixelBlinkModifier(isActive: active))
    }
}

// MARK: - Context Mini Bar (compact, for headers)

struct ContextMiniBar: View {
    let percent: Double

    private var barColor: Color {
        if percent > 0.7 { return Pixel.red }
        if percent > 0.4 { return Pixel.orange }
        return Pixel.green
    }

    var body: some View {
        ZStack(alignment: .leading) {
            Rectangle()
                .fill(Pixel.dimWhite.opacity(0.15))
            Rectangle()
                .fill(barColor)
                .frame(width: max(40 * percent, 2))
        }
        .frame(width: 40, height: 4)
    }
}

// MARK: - Context Bar (full, for detail view)

struct ContextBar: View {
    let percent: Double
    let label: String

    private var barColor: Color {
        if percent > 0.7 { return Pixel.red }
        if percent > 0.4 { return Pixel.orange }
        return Pixel.green
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                    .pixelFont(8)
                    .foregroundStyle(Pixel.dimWhite.opacity(0.6))
                Spacer()
                Text("\(Int(percent * 100))%/1M")
                    .pixelFont(8)
                    .foregroundStyle(percent > 0.7 ? Pixel.red : Pixel.dimWhite)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Pixel.dimWhite.opacity(0.12))
                    Rectangle()
                        .fill(barColor)
                        .frame(width: max(geo.size.width * percent, 2))
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Tag Pill

struct TagPill: View {
    let text: String
    var color: Color = Pixel.dimWhite.opacity(0.7)

    var body: some View {
        Text(text)
            .pixelFont(7)
            .foregroundStyle(color)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(
                Rectangle()
                    .fill(Pixel.bgCard.opacity(0.5))
                    .overlay(
                        Rectangle()
                            .strokeBorder(Pixel.border.opacity(0.6), lineWidth: 1)
                    )
            )
    }
}

// MARK: - Notch Drop Shape (trapezoid widening from notch)

struct NotchDropShape: Shape {
    var topInset: CGFloat
    var cornerRadius: CGFloat

    init(topInset: CGFloat = 12, cornerRadius: CGFloat = 8) {
        self.topInset = topInset
        self.cornerRadius = cornerRadius
    }

    func path(in rect: CGRect) -> Path {
        let r = cornerRadius
        let transitionY: CGFloat = min(50, rect.height * 0.1)

        var path = Path()

        // Top edge (narrower)
        path.move(to: CGPoint(x: topInset, y: 0))
        path.addLine(to: CGPoint(x: rect.width - topInset, y: 0))

        // Right side: angle out to full width
        path.addLine(to: CGPoint(x: rect.width, y: transitionY))

        // Right side down to bottom-right corner
        path.addLine(to: CGPoint(x: rect.width, y: rect.height - r))

        // Bottom-right rounded corner
        path.addArc(
            center: CGPoint(x: rect.width - r, y: rect.height - r),
            radius: r,
            startAngle: .zero,
            endAngle: .degrees(90),
            clockwise: false
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: r, y: rect.height))

        // Bottom-left rounded corner
        path.addArc(
            center: CGPoint(x: r, y: rect.height - r),
            radius: r,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        // Left side up
        path.addLine(to: CGPoint(x: 0, y: transitionY))

        // Left side: angle in to narrow top
        path.addLine(to: CGPoint(x: topInset, y: 0))

        return path
    }
}
