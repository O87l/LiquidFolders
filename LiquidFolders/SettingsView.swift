import SwiftUI

// MARK: - Global settings: animation speed, bounciness, backdrop blur

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lf.speed") private var speed: Double = 0.6
    @AppStorage("lf.bounce") private var bounce: Double = 0.55
    @AppStorage("lf.blur") private var blurEnabled: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("سرعة الحركة")
                            Spacer()
                            Text("\(Int(speed * 100))٪")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $speed, in: 0...1)
                        Text("أسرع = المجلد يفتح ويسكر بخفة")
                            .font(.footnote).foregroundColor(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("قوة المطّة")
                            Spacer()
                            Text("\(Int(bounce * 100))٪")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $bounce, in: 0...1)
                        Text("مطّة أقوى = المجلد يتمدد ويرتد مثل السائل")
                            .font(.footnote).foregroundColor(.secondary)
                    }
                } header: {
                    Text("حركة المجلدات السائلة")
                }

                Section("المظهر") {
                    Toggle("ضبابية الخلفية عند الفتح", isOn: $blurEnabled)
                }

                Section {
                    Button("استعادة الإعدادات الافتراضية") {
                        speed = 0.6; bounce = 0.55; blurEnabled = true
                    }
                }
            }
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("تم") { dismiss() }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
