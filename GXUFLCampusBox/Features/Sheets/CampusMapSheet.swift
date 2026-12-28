import SwiftUI

struct CampusMapSheet: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(eyebrow: "CAMPUS · 空港校区", title: "校园地图")

                Text("离线保存的高清地图，出门前也可以先看一眼。")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)

                Image("CampusMap")
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                    )
                    .accessibilityLabel("广外空港校区离线地图")

                InfoChip(symbol: "iphone.gen3", text: "原图已内置在 App 内，无需联网")
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
    }
}
