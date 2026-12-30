import SwiftUI
import ULS_CoreGame

/// Read-only reference; costs come from Core independently of current build eligibility.
struct GameBuildCostReferenceView: View {
    let playerColor: Color
    let pieces: [GameBuildShelfItem]
    let devReason: String?
    let onClose: () -> Void
    @State private var contentHeight: CGFloat?

    var body: some View {
        ScrollViewReader { proxy in
            compactReference {
                proxy.scrollTo(GameAwardsDeckReferenceView.anchor, anchor: .top)
            }
        }
    }

    private func piece(_ kind: GameBuildShelfItem.Kind) -> GameTabletopPiecePropView.Kind {
        switch kind { case .buildRoad: .road; case .buildSettlement: .settlement; case .buildCity: .city }
    }

    // A reference stays useful when the current phase offers no build actions.
    private static let compactReferenceRows: [(kind: GameBuildShelfItem.Kind, title: String, cost: ResourceHandV1)] = [
        (.buildRoad, "Road", CoreBuildCostsV1.road),
        (.buildSettlement, "Settlement", CoreBuildCostsV1.settlement),
        (.buildCity, "City", CoreBuildCostsV1.city)
    ]

    private func compactReference(onExpand: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text("Build Costs").font(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "chevron.down").frame(width: 44, height: 44)
                }
                .accessibilityLabel("Put away Build Costs")
                .accessibilityIdentifier("uls.purchase.close")
            }
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(Self.compactReferenceRows, id: \.kind) { item in
                        let pieceState = pieces.first { $0.kind == item.kind }
                        HStack(spacing: 10) {
                            GameTabletopPiecePropView(kind: piece(item.kind), color: playerColor, isSelected: false)
                                .frame(width: 30, height: 28).accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title).font(.subheadline.weight(.semibold))
                                    .accessibilityValue(pieceState?.unavailableReason ?? "")
                                Text(item.kind == .buildRoad ? "0 VP" : item.kind == .buildSettlement ? "1 VP" : "2 VP total")
                                    .font(.caption)
                                if item.kind == .buildCity { Text("Replaces a settlement").font(.caption2) }
                            }
                            Spacer(minLength: 4)
                            GameBuildCostRow(cost: item.cost)
                        }.frame(minHeight: 52)
                        if let note = pieceState?.planningNote {
                            Text(note)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(GameTheme.felt)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 40)
                                .padding(.bottom, 4)
                                .accessibilityHidden(true) // Already spoken with the piece name.
                        }
                        Divider()
                    }
                    HStack(spacing: 10) {
                        GameTabletopPortraitCardView(face: .developmentBack, size: CGSize(width: 22, height: 28))
                            .frame(width: 30).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Dev Card").font(.subheadline.weight(.semibold))
                                .accessibilityValue(devReason ?? "")
                            Text("Action or hidden VP").font(.caption2)
                        }
                        Spacer(minLength: 4)
                        GameBuildCostRow(cost: CoreBuildCostsV1.developmentCard)
                    }.frame(minHeight: 52)
                    GameAwardsDeckReferenceView(playerColor: playerColor, onExpand: onExpand)
                        .id(GameAwardsDeckReferenceView.anchor)
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            }
            .frame(maxHeight: contentHeight)
            .scrollBounceBehavior(.basedOnSize)
            .accessibilityIdentifier("uls.buildCosts.scroll")
        }
        .padding(14)
        .frame(maxWidth: 370)
        .foregroundStyle(GameTheme.felt)
        .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onClose)
        .accessibilityIdentifier("uls.buildCosts.reference")
    }

}
