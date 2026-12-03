import Foundation
import NetworkExtension
import SwiftyXrayKit

extension XrayBridge {
    convenience init(packetFlow: NEPacketTunnelFlow) {
        self.init(packetFlow: packetFlow)
    }
}
