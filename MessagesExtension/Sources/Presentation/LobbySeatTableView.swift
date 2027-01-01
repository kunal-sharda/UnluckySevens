import SwiftUI

/// Shared Messages view. The host always sits at the bottom, regardless of viewer.
struct LobbySeatTableView: View {
    let model: LobbyScreenModel

    var body: some View {
        let host = model.participants.first(where: \.isHost)
        let guests = model.participants.filter { !$0.isHost }
        ZStack {
            seat(host, width: 164).position(x: 180, y: 234)
            seat(guests.first, width: 150).position(x: 180, y: 26)
            seat(guests.dropFirst().first, width: 90).position(x: 52, y: 94)
            seat(guests.dropFirst(2).first, width: 90).position(x: 308, y: 94)
        }
    }

    private func seat(_ player: LobbyParticipantSummary?, width: CGFloat) -> some View {
        HStack(spacing: 5) {
            if let player {
                if player.isHost {
                    Image(systemName: "crown.fill").font(.subheadline).foregroundStyle(GamePhysicalTurnPalette.nameTileFill)
                }
                TranscriptPlayerName(name: player.displayName, names: model.participants.map(\.displayName))
            } else {
                Image(systemName: "plus").font(.title3.weight(.medium))
            }
        }
        .foregroundStyle(GameTheme.ink)
        .padding(.horizontal, 9)
        .frame(minWidth: 36, maxWidth: player == nil ? 36 : width, minHeight: 34)
        .background(GamePhysicalTurnPalette.primaryText, in: RoundedRectangle(cornerRadius: 8))
        .compositingGroup()
        .shadow(color: .black.opacity(0.3), radius: 2, y: 2)
    }
}
