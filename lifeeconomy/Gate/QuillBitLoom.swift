import Foundation

enum QuillBitLoom {
    static let xorMask: UInt8 = 0x5A

    @inline(never)
    static func unveilBytes(_ bytes: [UInt8]) -> String {
        String(bytes: bytes.map { $0 ^ xorMask }, encoding: .utf8) ?? ""
    }

    @inline(never)
    static func unveilBits(_ words: [UInt16], bitCount: Int) -> String {
        var bytes: [UInt8] = []
        var buffer: UInt32 = 0
        var filled = 0
        var remaining = bitCount
        for word in words {
            buffer = (buffer << 16) | UInt32(word)
            filled += 16
            while filled >= 8, remaining >= 8 {
                filled -= 8
                remaining -= 8
                let byte = UInt8((buffer >> filled) & 0xFF)
                bytes.append(byte ^ xorMask)
            }
        }
        return String(bytes: bytes, encoding: .utf8) ?? ""
    }

    @inline(never)
    static func stitch(_ parts: [String]) -> String {
        parts.joined()
    }

    @inline(never)
    static func joinBytes(_ chunks: [[UInt8]]) -> [UInt8] {
        chunks.flatMap { $0 }
    }
}
