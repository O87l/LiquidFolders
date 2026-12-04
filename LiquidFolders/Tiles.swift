import SwiftUI

// MARK: - Single app tile (gradient rounded square + glyph + Arabic label)

struct AppTileView: View {
    let app: AppItem
    var size: CGFloat = 62
    var showLabel: Bool = true

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                    .fill(app.gradient)
                Image(systemName: app.symbol)
                    .font(.system(size: size * 0.44, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
            }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
            if showLabel {
                Text(app.name)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                    .lineLimit(1)
            }
        }
        .frame(width: size + 14)
    }
}

// MARK: - Mini icon used inside a closed folder tile

struct MiniIconView: View {
    let app: AppItem
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(app.gradient)
            Image(systemName: app.symbol)
                .font(.system(size: size * 0.46, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Closed folder tile (glass + mini grid), sized by FolderSize

struct FolderTileView: View {
    let folder: FolderModel
    let tileRect: CGSize          // tile size in points (without the label)
    var contentOpacity: Double = 1

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.10))
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(folder.glow.color.opacity(0.35), lineWidth: 1)
                miniGrid
                    .opacity(contentOpacity)
            }
            .frame(width: tileRect.width, height: tileRect.height)
            .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
            Text(folder.name)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                .lineLimit(1)
        }
    }

    private var miniGrid: some View {
        let cols = folder.size.miniCols
        let rows = folder.size.miniRows
        let pad: CGFloat = 11
        let gap: CGFloat = 5
        let availW = tileRect.width - pad * 2
        let availH = tileRect.height - pad * 2
        let icon = floor(min((availW - gap * CGFloat(cols - 1)) / CGFloat(cols),
                             (availH - gap * CGFloat(rows - 1)) / CGFloat(rows)))
        let apps = Array(folder.apps.prefix(folder.size.miniCount))
        return VStack(spacing: gap) {
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: gap) {
                    ForEach(0..<cols, id: \.self) { c in
                        let idx = r * cols + c
                        if idx < apps.count {
                            MiniIconView(app: apps[idx], size: icon)
                        } else {
                            Color.clear.frame(width: icon, height: icon)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Bottom dock

struct DockView: View {
    var body: some View {
        HStack(spacing: 18) {
            ForEach(Catalog.dockApps, id: \.self) { id in
                if let app = Catalog.apps[id] {
                    AppTileView(app: app, size: 60, showLabel: false)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.white.opacity(0.08)))
        )
    }
}
