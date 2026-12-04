import SwiftUI

// MARK: - Folder store (persisted to UserDefaults as JSON)

final class FolderStore: ObservableObject {
    @Published var folders: [FolderModel] {
        didSet { save() }
    }

    private let key = "liquidfolders.folders.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([FolderModel].self, from: data),
           !decoded.isEmpty {
            folders = decoded
        } else {
            folders = Catalog.defaultFolders
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(folders) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func folder(id: String) -> FolderModel? { folders.first { $0.id == id } }

    func update(_ folder: FolderModel) {
        guard let i = folders.firstIndex(where: { $0.id == folder.id }) else { return }
        folders[i] = folder
    }

    func reset() { folders = Catalog.defaultFolders }
}

// MARK: - Global animation settings (@AppStorage backed)

enum AnimSettings {
    // Speed slider 0...1 (default 0.6) -> spring response 0.85...0.35 (lower = faster)
    static func response(speed: Double) -> Double { 0.85 - 0.5 * speed }
    // Bounce slider 0...1 (default 0.55) -> damping 0.97...0.52 (lower = bouncier)
    static func damping(bounce: Double) -> Double { 0.97 - 0.45 * bounce }

    static func spring(speed: Double, bounce: Double) -> Animation {
        .spring(response: response(speed: speed), dampingFraction: damping(bounce: bounce))
    }
    /// Height spring runs a touch slower than width: that mismatch is the liquid stretch.
    static func springHeight(speed: Double, bounce: Double) -> Animation {
        .spring(response: response(speed: speed) * 1.18, dampingFraction: damping(bounce: bounce))
    }
}
