import SwiftUI

// MARK: - Folder edit sheet (long-press a folder)
// Rename, pick one of the 3 HyperOS sizes, pick the frame glow color.
// Every change writes straight through to the store (and persists).

struct EditFolderView: View {
    @EnvironmentObject var store: FolderStore
    @Environment(\.dismiss) private var dismiss
    let folderID: String

    @State private var name: String = ""
    @State private var size: FolderSize = .square
    @State private var glow: GlowColor = .cyan

    private var folder: FolderModel? { store.folder(id: folderID) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    preview
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }

                Section("اسم المجلد") {
                    TextField("اسم المجلد", text: $name)
                        .onChange(of: name) { _ in push() }
                }

                Section("حجم المجلد") {
                    Picker("الحجم", selection: $size) {
                        ForEach(FolderSize.allCases) { s in
                            Text(s.arabicName).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: size) { _ in push() }
                }

                Section("لون توهج الإطار") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 14) {
                        ForEach(GlowColor.allCases) { g in
                            Button {
                                glow = g
                                push()
                            } label: {
                                Circle()
                                    .fill(g.color)
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle().strokeBorder(Color.primary.opacity(glow == g ? 0.9 : 0),
                                                              lineWidth: 2.5)
                                    )
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                            .opacity(glow == g ? 1 : 0)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                    Text("اللون الحالي: \(glow.arabicName)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("تعديل المجلد")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("تم") { dismiss() }
                }
            }
            .onAppear {
                if let f = folder {
                    name = f.name; size = f.size; glow = f.glow
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // Live preview of the folder at its chosen size, with the glow frame.
    private var preview: some View {
        let demo = FolderModel(id: folderID, name: name.isEmpty ? "المجلد" : name,
                               size: size, glow: glow,
                               appIDs: folder?.appIDs ?? [])
        let w: CGFloat = size == .square ? 110 : (size == .wide ? 200 : 290)
        let h: CGFloat = size == .extraWide ? 200 : 110
        return FolderTileView(folder: demo, tileRect: CGSize(width: w, height: h))
            .padding(.vertical, 8)
    }

    private func push() {
        guard var f = folder else { return }
        f.name = name.isEmpty ? f.name : name
        f.size = size
        f.glow = glow
        store.update(f)
    }
}
