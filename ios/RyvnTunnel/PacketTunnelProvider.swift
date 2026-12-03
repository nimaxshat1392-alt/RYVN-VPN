import NetworkExtension
import SwiftyXrayKit

class PacketTunnelProvider: NEPacketTunnelProvider {

    private var bridge: XrayBridge?

    override func startTunnel(options: [String: NSObject]?,
                             completionHandler: @escaping (Error?) -> Void) {
        guard let config = readConfigFromAppGroup() else {
            completionHandler(NSError(domain: "RYVN", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Config not found"]))
            return
        }
        setTunnelNetworkSettings(makeNetworkSettings()) { [weak self] error in
            guard let self = self, error == nil else {
                completionHandler(error)
                return
            }
            do {
                try self.startXray(config: config)
                completionHandler(nil)
            } catch {
                completionHandler(error)
            }
        }
    }

    private func startXray(config: String) throws {
        let bridge = XrayBridge(packetFlow: packetFlow)
        try bridge.start(
            config: .json(config),
            dataDir: FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.com.ryvn.vpn"
            )!,
            finalConfigPath: nil,
            preset: .mobile
        )
        self.bridge = bridge
    }

    private func makeNetworkSettings() -> NEPacketTunnelNetworkSettings {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "10.0.0.1")
        settings.mtu = 1500
        let ipv4 = NEIPv4Settings(addresses: ["10.0.0.2"], subnetMasks: ["255.255.255.0"])
        ipv4.includedRoutes = [.default()]
        settings.ipv4Settings = ipv4
        settings.dnsSettings = NEDNSSettings(servers: ["1.1.1.1", "8.8.8.8"])
        return settings
    }

    private func readConfigFromAppGroup() -> String? {
        guard let url = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.com.ryvn.vpn")?
            .appendingPathComponent("xray_config.json") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    override func stopTunnel(with reason: NEProviderStopReason,
                             completionHandler: @escaping () -> Void) {
        bridge?.stop()
        bridge = nil
        completionHandler()
    }
}
