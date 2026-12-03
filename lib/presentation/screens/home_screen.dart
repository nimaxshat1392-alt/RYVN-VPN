import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/connect_button.dart';
import '../widgets/traffic_indicator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RYVN'),
        centerTitle: true,
      ),
      body: Consumer<VpnProvider>(
        builder: (context, vpn, _) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // اگر در حال اتصال خودکار بود، پیشرفت را نشان بده
              if (vpn.isAutoConnecting) ...[
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: CircularProgressIndicator(
                          value: vpn.autoConnectPercent / 100,
                          strokeWidth: 6,
                          color: Colors.teal,
                          backgroundColor: Colors.teal.withValues(alpha: 0.2),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${vpn.autoConnectPercent}%',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  vpn.autoConnectStage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ] 
              // در غیر این صورت دکمه معمولی را نشان بده
              else ...[
                ConnectButton(
                  isConnected: vpn.isConnected,
                  isBusy: vpn.isBusy,
                  onTap: () {
                    if (vpn.isConnected || vpn.isBusy) {
                      vpn.disconnect();
                    } else {
                      // اجرای فرآیند اتصال خودکار
                      vpn.startAutoConnect();
                    }
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  vpn.isConnected ? 'متصل' : 'قطع',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: vpn.isConnected ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],

              const Spacer(),
              
              // نمایش مصرف ترافیک (در صورت نیاز به کدهای بیشتر در بخش‌های بعدی)
              const TrafficIndicator(
                uploadBytes: 0,
                downloadBytes: 0,
                duration: Duration.zero,
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}
