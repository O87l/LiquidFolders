import SwiftUI

// MARK: - Hex color helper

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r = Double((v >> 16) & 0xFF) / 255.0
        let g = Double((v >> 8) & 0xFF) / 255.0
        let b = Double(v & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - App item (a single stylized app tile)

struct AppItem: Identifiable, Codable, Equatable {
    var id: String
    var name: String        // Arabic label
    var symbol: String      // SF Symbol name
    var colors: [String]    // two hex colors for the tile gradient

    var gradient: LinearGradient {
        let cs = colors.map { Color(hex: $0) }
        return LinearGradient(colors: cs.count > 1 ? cs : cs + cs,
                              startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Folder size class (home-screen tile footprint + mini grid)

enum FolderSize: String, Codable, CaseIterable, Identifiable {
    case square, wide, extraWide
    var id: String { rawValue }

    var arabicName: String {
        switch self {
        case .square: return "مربع"
        case .wide: return "عريض"
        case .extraWide: return "عريض جداً"
        }
    }
    /// Grid footprint in home-grid cells.
    var colSpan: Int { self == .square ? 1 : (self == .wide ? 2 : 3) }
    var rowSpan: Int { self == .extraWide ? 2 : 1 }
    /// Mini icon grid shown inside the closed tile.
    var miniCols: Int { self == .square ? 3 : (self == .wide ? 4 : 5) }
    var miniRows: Int { self == .square ? 3 : (self == .wide ? 2 : 3) }
    var miniCount: Int { miniCols * miniRows }
}

// MARK: - Glow color for folder frames

enum GlowColor: String, Codable, CaseIterable, Identifiable {
    case cyan, violet, pink, orange, green, blue
    var id: String { rawValue }

    var color: Color {
        switch self {
        case .cyan: return Color(hex: "22D3EE")
        case .violet: return Color(hex: "A78BFA")
        case .pink: return Color(hex: "F472B6")
        case .orange: return Color(hex: "FB923C")
        case .green: return Color(hex: "4ADE80")
        case .blue: return Color(hex: "60A5FA")
        }
    }
    var arabicName: String {
        switch self {
        case .cyan: return "سماوي"
        case .violet: return "بنفسجي"
        case .pink: return "وردي"
        case .orange: return "برتقالي"
        case .green: return "أخضر"
        case .blue: return "أزرق"
        }
    }
}

// MARK: - Folder model

struct FolderModel: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var size: FolderSize
    var glow: GlowColor
    var appIDs: [String]

    var apps: [AppItem] { appIDs.compactMap { Catalog.apps[$0] } }
}

// MARK: - Catalog of all stylized apps

enum Catalog {
    static let all: [AppItem] = [
        // Single home-screen apps
        AppItem(id: "phone",    name: "الهاتف",    symbol: "phone.fill",                    colors: ["34C759", "1E9E4A"]),
        AppItem(id: "messages", name: "الرسائل",   symbol: "message.fill",                  colors: ["5BE584", "22B455"]),
        AppItem(id: "camera",   name: "الكاميرا",   symbol: "camera.fill",                   colors: ["8E8E93", "48484A"]),
        AppItem(id: "photos",   name: "الصور",      symbol: "photo.fill",                    colors: ["F6C453", "F2784B"]),
        AppItem(id: "maps",     name: "الخرائط",    symbol: "map.fill",                      colors: ["7ED321", "2E9E5B"]),
        AppItem(id: "weather",  name: "الطقس",      symbol: "cloud.sun.fill",                colors: ["4FACFE", "2563EB"]),
        AppItem(id: "clock",    name: "الساعة",     symbol: "clock.fill",                    colors: ["3A3A3C", "111113"]),
        AppItem(id: "notes",    name: "الملاحظات",  symbol: "note.text",                     colors: ["FFD60A", "F5A623"]),
        AppItem(id: "music",    name: "الموسيقى",   symbol: "music.note",                    colors: ["FC5C7D", "E8254C"]),
        AppItem(id: "store",    name: "المتجر",     symbol: "bag.fill",                      colors: ["38BDF8", "2563EB"]),
        AppItem(id: "settings", name: "الإعدادات",  symbol: "gearshape.fill",                colors: ["AEAEB2", "636366"]),
        AppItem(id: "calc",     name: "الحاسبة",    symbol: "calculator",                    colors: ["FF9F0A", "1C1C1E"]),
        AppItem(id: "compass",  name: "البوصلة",    symbol: "safari.fill",                   colors: ["64D2FF", "0A84FF"]),
        AppItem(id: "health",   name: "الصحة",      symbol: "heart.fill",                    colors: ["FF6482", "E8254C"]),

        // Apps that live inside folders
        AppItem(id: "browser",  name: "المتصفح",    symbol: "safari.fill",                   colors: ["64D2FF", "0A84FF"]),
        AppItem(id: "files",    name: "الملفات",    symbol: "folder.fill",                   colors: ["FFD60A", "FF9F0A"]),
        AppItem(id: "mail",     name: "البريد",     symbol: "envelope.fill",                 colors: ["5E9CFF", "2743C7"]),
        AppItem(id: "calendar", name: "التقويم",    symbol: "calendar",                      colors: ["FF6B5E", "D7263D"]),
        AppItem(id: "reminders",name: "التذكيرات",  symbol: "list.bullet",                   colors: ["FFB340", "FF7A18"]),
        AppItem(id: "books",    name: "الكتب",      symbol: "books.vertical.fill",           colors: ["FF9F0A", "B25F00"]),
        AppItem(id: "translate",name: "الترجمة",    symbol: "character.bubble.fill",         colors: ["7ED6FF", "3B6FE0"]),
        AppItem(id: "wallet",   name: "المحفظة",    symbol: "wallet.pass.fill",              colors: ["4A4A52", "17171C"]),

        AppItem(id: "gamepad",  name: "التحكم",     symbol: "gamecontroller.fill",           colors: ["B18CFF", "6D28D9"]),
        AppItem(id: "puzzle",   name: "الألغاز",    symbol: "puzzlepiece.fill",              colors: ["F6C453", "E07B00"]),
        AppItem(id: "dice",     name: "النرد",      symbol: "die.face.5.fill",               colors: ["F2F2F7", "9A9AA0"]),
        AppItem(id: "race",     name: "السباق",     symbol: "flag.checkered",                colors: ["3A3A3C", "000000"]),
        AppItem(id: "target",   name: "الهدف",      symbol: "target",                        colors: ["FF6B5E", "C81E1E"]),
        AppItem(id: "soccer",   name: "الكرة",      symbol: "soccerball",                    colors: ["34C759", "0B6E2E"]),
        AppItem(id: "space",    name: "الفضاء",     symbol: "moon.stars.fill",               colors: ["5E5CE6", "1B1B4D"]),
        AppItem(id: "car",      name: "السيارات",   symbol: "car.fill",                      colors: ["FF9F0A", "C2410C"]),

        AppItem(id: "chat",     name: "المحادثة",   symbol: "bubble.left.and.bubble.right.fill", colors: ["4ADE80", "15803D"]),
        AppItem(id: "video",    name: "الفيديو",    symbol: "video.fill",                    colors: ["38BDF8", "0369A1"]),
        AppItem(id: "share",    name: "المشاركة",   symbol: "square.and.arrow.up",           colors: ["F472B6", "BE185D"]),
        AppItem(id: "friends",  name: "الأصدقاء",   symbol: "person.2.fill",                 colors: ["FBBF24", "B45309"]),
        AppItem(id: "live",     name: "البث",       symbol: "dot.radiowaves.left.and.right", colors: ["F87171", "991B1B"]),
        AppItem(id: "stories",  name: "القصص",      symbol: "play.rectangle.fill",           colors: ["C084FC", "7E22CE"]),
        AppItem(id: "send",     name: "الإرسال",    symbol: "paperplane.fill",               colors: ["38BDF8", "1D4ED8"]),
        AppItem(id: "groups",   name: "المجموعات",  symbol: "person.3.fill",                 colors: ["2DD4BF", "0F766E"])
    ]

    static let apps: [String: AppItem] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    /// Home screen order: singles interleaved with the three folders.
    static let homeSingles: [String] = [
        "phone", "messages", "camera", "photos",
        "weather", "clock",
        "notes", "music", "maps",
        "store", "settings", "calc", "compass", "health"
    ]

    static let defaultFolders: [FolderModel] = [
        FolderModel(id: "folder-apps", name: "تطبيقات", size: .square, glow: .cyan,
                    appIDs: ["browser", "files", "mail", "calendar", "reminders", "books", "translate", "wallet"]),
        FolderModel(id: "folder-games", name: "ألعاب", size: .extraWide, glow: .violet,
                    appIDs: ["gamepad", "puzzle", "dice", "race", "target", "soccer", "space", "car"]),
        FolderModel(id: "folder-social", name: "تواصل", size: .wide, glow: .pink,
                    appIDs: ["chat", "video", "share", "friends", "live", "stories", "send", "groups"])
    ]

    static let dockApps: [String] = ["phone", "browser", "messages", "music"]
}
