import Foundation
import Messages
import UIKit

enum TranscriptSessionPolicy: Equatable {
    case new
    case newState(gameId: String)
    case state(gameId: String)

    var label: String {
        switch self {
        case .new:
            return "new"
        case let .newState(gameId):
            return "newState(\(gameId))"
        case let .state(gameId):
            return "state(\(gameId))"
        }
    }
}

enum TranscriptPayloadSource: Equatable {
    case url
    case local
    case localCache

    var label: String {
        switch self {
        case .url:
            return "URL"
        case .local:
            return "local"
        case .localCache:
            return "local cache"
        }
    }
}

enum TranscriptSelectionTrigger: String {
    case viewDidLoad
    case didSelect
    case didReceive
    case selectionPoll
    case reload

    var label: String {
        rawValue
    }
}

struct TranscriptDecodedPayload: Equatable {
    let payload: String
    let source: TranscriptPayloadSource
}

struct TranscriptBuiltMessage {
    let message: MSMessage
    let urlString: String
    let payloadLength: Int
    let summaryText: String
    let layoutCaption: String
    let sessionPolicy: TranscriptSessionPolicy
}

struct TranscriptSelectionSnapshot: Equatable {
    let messagePresence: String
    let urlPresence: String
    let urlString: String
    let payloadQueryPresence: String
    let payloadLength: String
    let summaryText: String
    let layoutCaption: String
    let sessionPresence: String
    let decodeSource: String
}

enum TranscriptTransportError: LocalizedError {
    case invalidURL

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Could not build iMessage payload URL."
        }
    }
}

enum TranscriptTransportSupport {
    static func buildMessage(
        encodedEnvelope: String,
        caption: String,
        summaryLabel: String,
        subcaption: String? = nil,
        accessibilityLabel: String? = nil,
        image: UIImage? = nil,
        session: MSSession,
        sessionPolicy: TranscriptSessionPolicy
    ) throws -> TranscriptBuiltMessage {
        var components = URLComponents()
        // MSMessage.url requires http/https; custom schemes are stripped on the wire.
        components.scheme = "https"
        components.host = AppWebLinks.messageHost
        components.path = AppWebLinks.messagePath
        components.queryItems = [URLQueryItem(name: "payload", value: encodedEnvelope)]

        guard let url = components.url else {
            throw TranscriptTransportError.invalidURL
        }

        let message = MSMessage(session: session)
        message.url = url

        let layout = MSMessageTemplateLayout()
        layout.caption = caption
        layout.subcaption = subcaption
        layout.image = image
        message.layout = layout

        message.summaryText = summaryLabel
        message.accessibilityLabel = accessibilityLabel ?? "\(caption). \(summaryLabel)"

        return TranscriptBuiltMessage(
            message: message,
            urlString: url.absoluteString,
            payloadLength: encodedEnvelope.count,
            summaryText: message.summaryText ?? "-",
            layoutCaption: caption,
            sessionPolicy: sessionPolicy
        )
    }

    static func decodePayload(
        from url: URL?
    ) -> TranscriptDecodedPayload? {
        if let urlPayload = payloadQueryValue(from: url), !urlPayload.isEmpty {
            return TranscriptDecodedPayload(payload: urlPayload, source: .url)
        }

        return nil
    }

    static func selectionSnapshot(for message: MSMessage?) -> TranscriptSelectionSnapshot {
        guard let message else {
            return TranscriptSelectionSnapshot(
                messagePresence: "missing",
                urlPresence: "missing",
                urlString: "-",
                payloadQueryPresence: "missing",
                payloadLength: "-",
                summaryText: "-",
                layoutCaption: "-",
                sessionPresence: "missing",
                decodeSource: "-"
            )
        }

        let urlString = message.url?.absoluteString ?? "-"
        let payloadQuery = payloadQueryValue(from: message.url)
        let decodedPayload = decodePayload(from: message.url)
        let layoutCaption = (message.layout as? MSMessageTemplateLayout)?.caption ?? "-"
        let sessionStatus = String(describing: message.session) == "nil" ? "missing" : "present"

        return TranscriptSelectionSnapshot(
            messagePresence: "present",
            urlPresence: message.url == nil ? "missing" : "present",
            urlString: urlString,
            payloadQueryPresence: payloadQuery == nil ? "missing" : "present",
            payloadLength: decodedPayload.map { String($0.payload.count) } ?? "-",
            summaryText: message.summaryText ?? "-",
            layoutCaption: layoutCaption,
            sessionPresence: sessionStatus,
            decodeSource: decodedPayload?.source.label ?? "-"
        )
    }

    static func hostBoundaryDiagnostic(
        trigger: TranscriptSelectionTrigger,
        message: MSMessage?,
        localParticipantIdentifier: String?
    ) -> String {
        let snapshot = selectionSnapshot(for: message)
        return [
            "trigger=\(trigger.label)",
            "participant=\(localParticipantIdentifier == nil ? "missing" : "known")",
            "message=\(snapshot.messagePresence)",
            "url=\(snapshot.urlPresence)",
            "payload=\(snapshot.payloadQueryPresence)",
            "payloadLength=\(snapshot.payloadLength)",
            "session=\(snapshot.sessionPresence)",
            "source=\(snapshot.decodeSource)",
        ].joined(separator: ";")
    }

    private static func payloadQueryValue(from url: URL?) -> String? {
        guard
            let url,
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            components.scheme?.lowercased() == "https",
            components.host?.lowercased() == AppWebLinks.messageHost,
            components.path == AppWebLinks.messagePath
        else {
            return nil
        }

        return components.queryItems?
            .first(where: { $0.name == "payload" })?
            .value
    }

}
