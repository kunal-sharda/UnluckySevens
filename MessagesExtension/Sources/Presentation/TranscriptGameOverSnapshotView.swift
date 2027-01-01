import SwiftUI

struct TranscriptGameOverSnapshotView: View {
    let visual: TranscriptGameOverVisual
    let boardImage: UIImage

    private let ink = Color(red: 0.065, green: 0.175, blue: 0.165)
    private let paper = Color(red: 1, green: 0.958, blue: 0.825)
    private let brass = Color(red: 0.975, green: 0.73, blue: 0.28)
    private let sea = Color(red: 0.38, green: 0.80, blue: 0.76)
    private let darkGold = Color(red: 0.30, green: 0.16, blue: 0.035)
    private var metal: Color { visual.isDraw ? sea : brass }
    private var names: [String] { visual.scores.map(\.displayName) }

    var body: some View {
        let canvas = TranscriptBubbleImageRenderer.imageSize
        scorebook
            .frame(width: canvas.width, height: canvas.height)
            .clipped()
            .environment(\.colorScheme, .dark)
            .environment(\.dynamicTypeSize, .large)
    }

    private var scorebook: some View {
        ZStack {
            RadialGradient(colors: [Color(red: 0.12, green: 0.34, blue: 0.28), ink],
                           center: .leading, startRadius: 5, endRadius: 370)
            HStack(spacing: 8) {
                ledgerBoard
                    .frame(width: 136, height: 192)
                ledger
                    .frame(width: 194, height: 196)
            }
            .padding(.top, 20)
        }
    }

    private var ledgerBoard: some View {
        ZStack {
            CocktailTableShape(cornerCut: 0.15).fill(Color.black.opacity(0.4)).offset(y: 5)
            CocktailTableShape(cornerCut: 0.15).fill(GamePhysicalTurnPalette.nameTileFill)
            CocktailTableShape(cornerCut: 0.15).stroke(brass.opacity(0.65), lineWidth: 1).padding(4)
            Image(uiImage: boardImage)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(CocktailTableShape(cornerCut: 0.12))
            if visual.isDraw || !visual.winnerIDs.isEmpty {
                ZStack {
                    Circle().fill(ink)
                    Circle().strokeBorder(metal, lineWidth: 2)
                    Image(systemName: visual.isDraw ? "equal" : "crown.fill")
                        .font(.system(size: 20, weight: .bold)).foregroundStyle(metal)
                }
                .frame(width: 42, height: 42)
                .offset(y: -(68 + 21 + 6))
            }
        }
        .frame(width: 136, height: 136)
        .shadow(color: .black.opacity(0.26), radius: 4, y: 3)
    }

    private var ledger: some View {
        VStack(spacing: 0) {
            Text(visual.isDraw ? "AGREED DRAW" : "FINAL SCORES")
                .font(.system(size: 13, weight: .bold)).tracking(1.35)
                .frame(height: 33)
            Rectangle().fill(ink.opacity(0.4)).frame(height: 1)
            ForEach(visual.standings) { seat in
                ledgerLine(seat)
            }
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(paper, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(ink.opacity(0.21), lineWidth: 1).padding(4))
        .shadow(color: .black.opacity(0.25), radius: 4, y: 4)
    }

    private func ledgerLine(_ seat: TranscriptGameOverScore) -> some View {
        let won = visual.winnerIDs.contains(seat.id)
        return HStack(spacing: 6) {
            if won {
                Image(systemName: "crown.fill").foregroundStyle(darkGold).frame(width: 21)
            } else {
                avatar(seat)
            }
            TranscriptPlayerName(name: seat.displayName, names: names)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(String(seat.points))
                .font(.system(size: 19, weight: .bold).monospacedDigit())
                .fixedSize()
        }
        .padding(.horizontal, 7)
        .frame(maxHeight: .infinity)
        .background(won ? brass.opacity(0.55) : .clear)
        .overlay(alignment: .bottom) {
            if seat.id != visual.standings.last?.id {
                Rectangle().fill(ink.opacity(0.16)).frame(height: 1)
            }
        }
    }

    private func avatar(_ score: TranscriptGameOverScore) -> some View {
        GamePlayerAvatarView(score.displayName,
            tint: GameScreenModelBuilder.playerTint(for: score.id, roster: visual.renderModel.playerOrder),
            size: 21)
    }
}
