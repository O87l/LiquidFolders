import SwiftUI

// MARK: - Liquid folder overlay
//
// The folder's glass sheet morphs from its home-grid rect to a large floating
// sheet. Width and height run on *different* springs (height is slower), so the
// sheet stretches non-uniformly like liquid instead of scaling rigidly. Icons
// interpolate from their mini-grid spots inside the closed tile to full-size
// spots inside the open sheet.

struct LiquidOverlay: View {
    let folder: FolderModel
    let sourceRect: CGRect
    let screenSize: CGSize
    let speed: Double
    let bounce: Double
    let blurEnabled: Bool
    let onClose: () -> Void

    @State private var pW: CGFloat = 0   // width progress 0...1
    @State private var pH: CGFloat = 0   // height progress 0...1
    @State private var closing = false

    private var mainP: CGFloat { (pW + pH) / 2 }

    // MARK: Target (open) rect

    private var targetRect: CGRect {
        let w = min(screenSize.width - 36, 372)
        let cols = 4
        let rows = max(1, Int(ceil(Double(folder.apps.count) / Double(cols))))
        let h = 62 + CGFloat(rows) * fullCellH + 30
        let x = (screenSize.width - w) / 2
        let idealY = sourceRect.midY - h * 0.38
        let y = min(max(idealY, 64), screenSize.height - h - 30)
        return CGRect(x: x, y: y, width: w, height: h)
    }

    private var currentRect: CGRect {
        CGRect(x: lerp(sourceRect.minX, targetRect.minX, pW),
               y: lerp(sourceRect.minY, targetRect.minY, pH),
               width: lerp(sourceRect.width, targetRect.width, pW),
               height: lerp(sourceRect.height, targetRect.height, pH))
    }

    private func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }

    // MARK: Icon geometry

    private let fullIcon: CGFloat = 58
    private let fullCellH: CGFloat = 86

    /// Center of icon i inside the *closed* tile (mini grid), absolute coords.
    private func miniCenter(_ i: Int) -> CGPoint {
        let cols = folder.size.miniCols, rows = folder.size.miniRows
        let pad: CGFloat = 11, gap: CGFloat = 5
        let availW = sourceRect.width - pad * 2
        let availH = sourceRect.height - pad * 2
        let icon = floor(min((availW - gap * CGFloat(cols - 1)) / CGFloat(cols),
                             (availH - gap * CGFloat(rows - 1)) / CGFloat(rows)))
        let gridW = icon * CGFloat(cols) + gap * CGFloat(cols - 1)
        let gridH = icon * CGFloat(rows) + gap * CGFloat(rows - 1)
        let ox = sourceRect.minX + (sourceRect.width - gridW) / 2
        let oy = sourceRect.minY + (sourceRect.height - gridH) / 2
        let r = i / cols, c = i % cols
        // RTL: first icon sits at the right of its row.
        let cx = ox + gridW - (CGFloat(c) * (icon + gap) + icon / 2)
        let cy = oy + CGFloat(r) * (icon + gap) + icon / 2
        return CGPoint(x: cx, y: cy)
    }

    private var miniIconSize: CGFloat {
        let cols = folder.size.miniCols, rows = folder.size.miniRows
        let pad: CGFloat = 11, gap: CGFloat = 5
        return floor(min((sourceRect.width - pad * 2 - gap * CGFloat(cols - 1)) / CGFloat(cols),
                         (sourceRect.height - pad * 2 - gap * CGFloat(rows - 1)) / CGFloat(rows))))
    }

    /// Center of icon i inside the *open* sheet (4-column grid), absolute coords.
    private func fullCenter(_ i: Int) -> CGPoint {
        let cols = 4
        let t = targetRect
        let cellW = (t.width - 32) / CGFloat(cols)
        let r = i / cols, c = i % cols
        let cx = t.maxX - 16 - (CGFloat(c) * cellW + cellW / 2)   // RTL rows
        let cy = t.minY + 62 + CGFloat(r) * fullCellH + fullIcon / 2
        return CGPoint(x: cx, y: cy)
    }

    // MARK: Body

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Backdrop: dim + optional backdrop blur
            Rectangle()
                .fill(Color.black.opacity(0.30 * Double(mainP)))
                .frame(width: screenSize.width, height: screenSize.height)
                .onTapGesture { close() }
            if blurEnabled {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .opacity(0.5 * Double(mainP))
                    .frame(width: screenSize.width, height: screenSize.height)
                    .onTapGesture { close() }
            }

            sheet
            icons
            titleBar
            handleNub
        }
        .frame(width: screenSize.width, height: screenSize.height)
        .onAppear {
            withAnimation(AnimSettings.spring(speed: speed, bounce: bounce)) { pW = 1 }
            withAnimation(AnimSettings.springHeight(speed: speed, bounce: bounce)) { pH = 1 }
        }
    }

    // The morphing glass sheet
    private var sheet: some View {
        let r = currentRect
        let radius = lerp(20, 38, mainP)
        return ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color(hex: "0D1526").opacity(0.45 + 0.25 * Double(mainP)))
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [folder.glow.color.opacity(0.9),
                                            Color.white.opacity(0.55),
                                            folder.glow.color.opacity(0.7)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: lerp(1, 2, mainP))
        }
        .frame(width: r.width, height: r.height)
        .shadow(color: folder.glow.color.opacity(0.45 * Double(mainP)), radius: 26, y: 10)
        .shadow(color: .black.opacity(0.4), radius: 18, y: 8)
        .position(x: r.midX, y: r.midY)
        .onTapGesture { /* taps on the sheet don't close */ }
    }

    // Icons flying from mini spots to full spots
    private var icons: some View {
        let jelly = 1 + 0.07 * sin(Double(mainP) * Double.pi)   // mid-flight jelly pop
        return ZStack(alignment: .topLeading) {
            ForEach(Array(folder.apps.enumerated()), id: \.element.id) { i, app in
                let mc = miniCenter(i)
                let fc = fullCenter(i)
                let cx = lerp(mc.x, fc.x, pW)
                let cy = lerp(mc.y, fc.y, pH)
                let size = lerp(miniIconSize, fullIcon, mainP) * CGFloat(jelly)
                ZStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                            .fill(app.gradient)
                        Image(systemName: app.symbol)
                            .font(.system(size: size * 0.44, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: size, height: size)
                    Text(app.name)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                        .opacity(Double(max(0, (mainP - 0.45) * 2)))
                        .offset(y: size / 2 + 11)
                }
                .position(x: cx, y: cy)
            }
        }
    }

    // Folder name + close button, fading in near the end of the morph
    private var titleBar: some View {
        let r = currentRect
        return ZStack(alignment: .topLeading) {
            Text(folder.name)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.white)
                .position(x: r.midX, y: r.minY + 30)
            Button { close() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Circle().fill(Color.white.opacity(0.18)))
            }
            .position(x: r.minX + 28, y: r.minY + 30)
        }
        .opacity(Double(mainP))
    }

    // The little "curl" handle at the sheet's bottom-right corner
    private var handleNub: some View {
        let r = currentRect
        let t = max(0, (mainP - 0.6) / 0.4)
        return ZStack {
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 30, height: 9)
                .rotationEffect(.degrees(-38))
                .shadow(color: folder.glow.color.opacity(0.8), radius: 6)
            Circle()
                .fill(folder.glow.color)
                .frame(width: 7, height: 7)
        }
        .opacity(Double(t))
        .position(x: r.maxX - 13, y: r.maxY - 13)
    }

    // MARK: Close

    private func close() {
        guard !closing else { return }
        closing = true
        withAnimation(AnimSettings.spring(speed: speed, bounce: bounce)) { pW = 0 }
        withAnimation(AnimSettings.springHeight(speed: speed, bounce: bounce)) { pH = 0 }
        let wait = AnimSettings.response(speed: speed) * 1.9
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { onClose() }
    }
}
