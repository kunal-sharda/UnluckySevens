#if DEBUG
import SwiftUI

struct GameReferenceAwardPreview: View {
    let title: String
    let detail: String
    @Binding var expanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { expanded.toggle() } label: {
                HStack {
                    Text(title).font(.subheadline.bold())
                    Text("2 VP").font(.caption)
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down").font(.caption)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("uls.reference.award." + title)
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            if expanded { Text(detail).font(.footnote).fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("uls.reference.award.detail") }
        }
    }
}
#endif
