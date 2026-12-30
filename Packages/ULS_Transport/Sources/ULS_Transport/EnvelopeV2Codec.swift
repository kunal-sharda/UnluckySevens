import Foundation

public func encode(_ envelope: EnvelopeV2) throws -> String {
    guard envelope.v == EnvelopeV2.currentVersion else {
        throw TransportError.unsupportedVersion(envelope.v)
    }

    return base64URLEncode(try compactEnvelopeData(from: envelope))
}

public func decode(_ string: String) throws -> EnvelopeV2 {
    let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else {
        throw TransportError.emptyPayload
    }

    guard let data = base64URLDecode(trimmed) else {
        throw TransportError.invalidBase64URL
    }

    let envelope = try decodeEnvelope(from: data)

    guard envelope.kind == envelope.body.kind else {
        throw TransportError.invalidJSON
    }

    return envelope
}

public func encodedStringLength(of envelope: EnvelopeV2) throws -> Int {
    try encode(envelope).count
}

public func encodedByteCount(of envelope: EnvelopeV2) throws -> Int {
    try encode(envelope).utf8.count
}

private enum CompactEnvelopeKindCode: UInt8 {
    case state = 0x53 // S
    case stateCompressed = 0x73 // s

    init(kind: EnvelopeV2.Kind, compressed: Bool) {
        switch (kind, compressed) {
        case (.state, false):
            self = .state
        case (.state, true):
            self = .stateCompressed
        }
    }

    var kind: EnvelopeV2.Kind {
        switch self {
        case .state, .stateCompressed:
            return .state
        }
    }

    var compressed: Bool {
        switch self {
        case .stateCompressed:
            return true
        case .state:
            return false
        }
    }
}

private func compactEnvelopeData(from envelope: EnvelopeV2) throws -> Data {
    let payload: String
    switch envelope.body {
    case let .state(payloadValue):
        payload = payloadValue
    }

    guard let payloadData = payload.data(using: .utf8) else {
        throw TransportError.invalidJSON
    }

    let compressedPayloadData = bestCompressedPayload(from: payloadData)
    let useCompressedPayload = compressedPayloadData.count < payloadData.count
    let framedPayload = useCompressedPayload ? compressedPayloadData : payloadData

    var data = Data()
    data.append(UInt8(envelope.v))
    data.append(CompactEnvelopeKindCode(kind: envelope.kind, compressed: useCompressedPayload).rawValue)
    data.append(framedPayload)
    return data
}

private func decodeEnvelope(from data: Data) throws -> EnvelopeV2 {
    guard data.count >= 2 else {
        throw TransportError.invalidJSON
    }

    let version = Int(data[data.startIndex])
    guard version == EnvelopeV2.currentVersion else {
        throw TransportError.unsupportedVersion(version)
    }
    guard let kindCode = CompactEnvelopeKindCode(rawValue: data[data.startIndex + 1]) else {
        throw TransportError.invalidJSON
    }

    let framedPayloadData = data.dropFirst(2)
    let payloadData: Data
    if kindCode.compressed {
        payloadData = try decompressPayload(Data(framedPayloadData))
    } else {
        payloadData = Data(framedPayloadData)
    }

    guard let payload = String(data: payloadData, encoding: .utf8) else {
        throw TransportError.invalidJSON
    }

    let kind = kindCode.kind
    let body: EnvelopeV2.Body
    switch kind {
    case .state:
        body = .state(payload: payload)
    }

    return EnvelopeV2(v: version, kind: kind, body: body)
}

private func bestCompressedPayload(from data: Data) -> Data {
    guard data.count >= 256 else {
        return data
    }

    guard #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *) else {
        return data
    }

    let algorithms: [NSData.CompressionAlgorithm] = [.lzma, .lzfse, .zlib]

    return algorithms.reduce(data) { best, algorithm in
        guard
            let compressed = try? (data as NSData).compressed(using: algorithm) as Data,
            compressed.count < best.count
        else {
            return best
        }
        return compressed
    }
}

private func decompressPayload(_ data: Data) throws -> Data {
    guard #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *) else {
        throw TransportError.invalidJSON
    }

    let algorithms: [NSData.CompressionAlgorithm] = [.lzma, .lzfse, .zlib]

    for algorithm in algorithms {
        if let decompressed = try? (data as NSData).decompressed(using: algorithm) as Data {
            return decompressed
        }
    }

    throw TransportError.invalidJSON
}
