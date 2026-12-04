import SwiftUI

// MARK: - Frame reporting for folder tiles (in the "homeRoot" coordinate space)

struct FramePreferenceKey: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

extension View {
    func reportFrame(id: String) -> some View {
        background(
            GeometryReader { geo in
                Color.clear.preference(key: FramePreferenceKey.self,
                                       value: [id: geo.frame(in: .named("homeRoot"))])
            }
        )
    }
}

// MARK: - Home screen items

enum HomeItem: Identifiable {
    case app(AppItem)
    case folder(FolderModel)
    var id: String {
        switch self {
        case .app(let a): return "app-" + a.id
        case .folder(let f): return f.id
        }
    }
    var colSpan: Int {
        switch self {
        case .app: return 1
        case .folder(let f): return f.size.colSpan
        }
    }
    var rowSpan: Int {
        switch self {
        case .app: return 1
        case .folder(let f): return f.size.rowSpan
        }
    }
}

// MARK: - Home view

struct HomeView: View {
    @EnvironmentObject var store: FolderStore
    @AppStorage("lf.speed") private var speed: Double = 0.6
    @AppStorage("lf.bounce") private var bounce: Double = 0.55
    @AppStorage("lf.blur") private var blurEnabled: Bool = true

    @State private var openFolderID: String?
    @State private var editingFolder: FolderModel?
    @State private var showSettings = false
    @State private var tileFrames: [String: CGRect] = [:]
    @State private var tappedAppID: String?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                wallpaper

                homeContent(screenWidth: geo.size.width)
                    .scaleEffect(openFolderID == nil ? 1 : 0.93)
                    .animation(AnimSettings.spring(speed: speed, bounce: bounce), value: openFolderID)

                if let fid = openFolderID, let folder = store.folder(id: fid),
                   let src = tileFrames[fid] {
                    LiquidOverlay(folder: folder,
                                  sourceRect: src,
                                  screenSize: geo.size,
                                  speed: speed, bounce: bounce,
                                  blurEnabled: blurEnabled,
                                  onClose: { openFolderID = nil })
                        .zIndex(10)
                }
            }
            .coordinateSpace(name: "homeRoot")
            .onPreferenceChange(FramePreferenceKey.self) { tileFrames = $0 }
        }
        .ignoresSafeArea()
        .sheet(item: $editingFolder) { folder in
            EditFolderView(folderID: folder.id)
                .environmentObject(store)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    // MARK: Wallpaper

    private var wallpaper: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "1B1035"), Color(hex: "0B1E3A"), Color(hex: "05070F")],
                           startPoint: .top, endPoint: .bottom)
            Circle().fill(Color(hex: "7C3AED").opacity(0.5)).frame(width: 340).blur(radius: 90)
                .offset(x: -120, y: -260)
            Circle().fill(Color(hex: "0EA5E9").opacity(0.4)).frame(width: 300).blur(radius: 90)
                .offset(x: 140, y: 240)
            Circle().fill(Color(hex: "EC4899").opacity(0.25)).frame(width: 240).blur(radius: 100)
                .offset(x: 60, y: 420)
        }
        .ignoresSafeArea()
    }

    // MARK: Content (header + grid + dock)

    private func homeContent(screenWidth: CGFloat) -> some View {
        VStack(spacing: 10) {
            header
                .padding(.top, 58)
                .padding(.horizontal, 20)
            ScrollView(.vertical, showsIndicators: false) {
                grid(screenWidth: screenWidth)
                    .padding(.top, 6)
            }
            DockView()
                .padding(.bottom, 26)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("الشاشة الرئيسية")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                Text("اضغط أي مجلد وشوف السحر ✨")
                    .font(.system(size: 12.5))
                    .foregroundColor(.white.opacity(0.65))
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.16)))
            }
        }
    }

    // MARK: Grid with skyline placement

    private func grid(screenWidth: CGFloat) -> some View {
        let layout = computeLayout(width: screenWidth)
        return ZStack(alignment: .topLeading) {
            ForEach(layout.items) { entry in
                tileView(entry: entry)
                    .frame(width: entry.frame.width, height: entry.frame.height + labelBlock)
                    .position(x: entry.frame.minX + entry.frame.width / 2,
                              y: entry.frame.minY + (entry.frame.height + labelBlock) / 2)
            }
        }
        .frame(width: screenWidth, height: layout.height)
    }

    @ViewBuilder
    private func tileView(entry: LayoutEntry) -> some View {
        switch entry.item {
        case .app(let app):
            AppTileView(app: app, size: entry.frame.width)
                .scaleEffect(tappedAppID == app.id ? 0.82 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: tappedAppID)
                .onTapGesture {
                    tappedAppID = app.id
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { tappedAppID = nil }
                }
        case .folder(let folder):
            FolderTileView(folder: folder,
                           tileRect: entry.frame.size,
                           contentOpacity: openFolderID == folder.id ? 0 : 1)
                .reportFrame(id: folder.id)
                .onTapGesture {
                    guard openFolderID == nil else { return }
                    openFolderID = folder.id
                }
                .onLongPressGesture(minimumDuration: 0.45) {
                    editingFolder = folder
                }
        }
    }

    // Layout constants
    private var margin: CGFloat { 18 }
    private var hGap: CGFloat { 14 }
    private var vGap: CGFloat { 16 }
    private var labelBlock: CGFloat { 20 }

    private struct LayoutEntry: Identifiable {
        let item: HomeItem
        let frame: CGRect   // tile rect only (label hangs below inside the entry height)
        var id: String { item.id }
    }

    private func computeLayout(width: CGFloat) -> (items: [LayoutEntry], height: CGFloat) {
        let cellW = (width - margin * 2 - hGap * 3) / 4
        func tileW(_ cs: Int) -> CGFloat { CGFloat(cs) * cellW + CGFloat(cs - 1) * hGap }
        func tileH(_ rs: Int) -> CGFloat { rs == 1 ? cellW : 2 * cellW + vGap }
        func itemH(_ rs: Int) -> CGFloat { tileH(rs) + labelBlock }

        // Ordered home items: singles interleaved with folders.
        let singles = Catalog.homeSingles.compactMap { Catalog.apps[$0] }
        var seq: [HomeItem] = []
        func app(_ i: Int) -> HomeItem { .app(singles[i]) }
        let social = store.folder(id: "folder-social")
        let appsF = store.folder(id: "folder-apps")
        let gamesF = store.folder(id: "folder-games")
        seq = [app(0), app(1), app(2), app(3)]
        if let f = social { seq.append(.folder(f)) }
        seq += [app(4), app(5), app(6), app(7)]
        if let f = appsF { seq.append(.folder(f)) }
        seq += [app(8), app(9)]
        if let f = gamesF { seq.append(.folder(f)) }
        seq += [app(10), app(11), app(12), app(13)]

        // Skyline placement over 4 columns (filled right-to-left for RTL).
        var heights = [CGFloat](repeating: 0, count: 4)
        var entries: [LayoutEntry] = []
        for item in seq {
            let cs = item.colSpan, rs = item.rowSpan
            var bestCol = 0
            var bestTop = CGFloat.greatestFiniteMagnitude
            for start in 0...(4 - cs) {
                let top = heights[start..<(start + cs)].max() ?? 0
                if top < bestTop { bestTop = top; bestCol = start } // strict <: ties keep col 0 = rightmost after mirroring
            }
            let w = tileW(cs), h = tileH(rs)
            let ltrX = margin + CGFloat(bestCol) * (cellW + hGap)
            let x = width - ltrX - w   // mirror for RTL
            let rect = CGRect(x: x, y: bestTop, width: w, height: h)
            entries.append(LayoutEntry(item: item, frame: rect))
            for c in bestCol..<(bestCol + cs) { heights[c] = bestTop + itemH(rs) + vGap }
        }
        return (entries, (heights.max() ?? 0))
    }
}
