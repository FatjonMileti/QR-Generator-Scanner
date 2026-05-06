import 'package:flutter/material.dart';

import 'qr_generator_tab.dart';
import 'qr_scanner_tab.dart';

class QrHomePage extends StatelessWidget {
  const QrHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QR Generator & Scanner'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.qr_code), text: 'Generate'),
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scan'),
            ],
          ),
        ),
        body: const TabBarView(children: [QrGeneratorTab(), QrScannerTab()]),
      ),
    );
  }
}
