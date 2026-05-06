import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../utils/image_saver.dart';

class QrGeneratorTab extends StatefulWidget {
  const QrGeneratorTab({super.key});

  @override
  State<QrGeneratorTab> createState() => _QrGeneratorTabState();
}

class _QrGeneratorTabState extends State<QrGeneratorTab> {
  final TextEditingController _textController = TextEditingController();
  final GlobalKey _qrImageKey = GlobalKey();
  String _qrData = 'https://flutter.dev';
  bool _isSaving = false;

  Future<void> _saveQrImage() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final boundary =
          _qrImageKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('QR image is not ready yet');
      }

      await saveQrImage(boundary, context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save image: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Text for QR code',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      final value = _textController.text.trim();
                      if (value.isEmpty) return;
                      setState(() {
                        _qrData = value;
                      });
                    },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate QR'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _saveQrImage,
                    icon: const Icon(Icons.download),
                    label: Text(_isSaving ? 'Saving...' : 'Save Image'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: RepaintBoundary(
                  key: _qrImageKey,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: _qrData,
                      size: 260,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            SelectableText(
              'Current data: $_qrData',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
