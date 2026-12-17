import Foundation

enum QuillPathForge {
    @inline(never)
    static func backendURLString() -> String {
        QuillBitLoom.unveilBytes(QuillBitLoom.joinBytes([
            QuillShardCoast.backendShard0,
            QuillShardRoute.backendShard1,
            QuillShardLab.backendShard2,
            QuillShardPolicy.backendShard3
        ]))
    }

    @inline(never)
    static func privacyURLString() -> String {
        QuillBitLoom.unveilBits(
            QuillShardCoast.privacyBitsA + QuillShardSignal.privacyBitsB,
            bitCount: QuillShardCoast.privacyBitCount
        )
    }

    @inline(never)
    static func userAgentToken() -> String {
        QuillBitLoom.stitch([
            QuillBitLoom.unveilBytes(QuillShardLab.uaBytesA),
            QuillBitLoom.unveilBytes(QuillShardLab.uaBytesB)
        ])
    }

    @inline(never)
    static func vaultBrowseKey() -> String {
        QuillBitLoom.unveilBits(
            QuillShardVault.browseBitsA + QuillShardVault.browseBitsB,
            bitCount: QuillShardVault.browseBitCount
        )
    }

    @inline(never)
    static func vaultFirstLaunchKey() -> String {
        QuillBitLoom.unveilBits(
            QuillShardVault.firstBitsA + QuillShardVault.firstBitsB,
            bitCount: QuillShardVault.firstBitCount
        )
    }

    @inline(never)
    static func routePathQueueLabel() -> String {
        QuillBitLoom.stitch([
            QuillBitLoom.unveilBytes(QuillShardWire.pathBytesA),
            QuillBitLoom.unveilBytes(QuillShardWire.pathBytesB)
        ])
    }

    @inline(never)
    static func networkPipeQueueLabel() -> String {
        QuillBitLoom.stitch([
            QuillBitLoom.unveilBytes(QuillShardWire.pipeBytesA),
            QuillBitLoom.unveilBytes(QuillShardWire.pipeBytesB)
        ])
    }

    @inline(never)
    static func apiConfigPath() -> String {
        QuillBitLoom.unveilBytes(
            QuillBitLoom.joinBytes([QuillShardLab.apiConfigBytesA, QuillShardLab.apiConfigBytesB])
        )
    }

    @inline(never)
    static func phpSuffix() -> String {
        QuillBitLoom.unveilBits(
            QuillShardRoute.phpBitsA + QuillShardRoute.phpBitsB,
            bitCount: QuillShardRoute.phpBitCount
        )
    }
}
