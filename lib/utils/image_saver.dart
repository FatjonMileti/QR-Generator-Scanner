import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

Future<bool> _saveImageToProfileFolder(
  Uint8List imageBytes,
  String fileName,
) async {
  try {
    final channel = const MethodChannel('com.example.qr_code_app/gallery');
    final result = await channel.invokeMethod('saveToProfileFolder', {
      'imageBytes': imageBytes,
      'fileName': fileName,
    });
    return result == true;
  } catch (e) {
    return false;
  }
}

Future<void> saveQrImage(
  RenderRepaintBoundary boundary,
  BuildContext context,
) async {
  try {
    final ui.Image image = await boundary.toImage(pixelRatio: 3);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) {
      throw Exception('Unable to create PNG bytes');
    }

    // Request storage permission before accessing external storage
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;

      if (androidInfo.version.sdkInt >= 33) {
        var photoStatus = await Permission.photos.status;
        if (photoStatus.isDenied) {
          photoStatus = await Permission.photos.request();
        }
        if (!photoStatus.isGranted) {
          if (!context.mounted) return;
          if (photoStatus.isPermanentlyDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Storage permission permanently denied. Please enable in settings.',
                ),
                action: SnackBarAction(
                  label: 'Open Settings',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied')),
          );
          return;
        }
      } else {
        var status = await Permission.storage.status;
        if (status.isDenied) {
          status = await Permission.storage.request();
        }
        if (!status.isGranted) {
          if (!context.mounted) return;
          if (status.isPermanentlyDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Storage permission permanently denied. Please enable in settings.',
                ),
                action: SnackBarAction(
                  label: 'Open Settings',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied')),
          );
          return;
        }
      }
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'qr_code_$timestamp.png';

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 29) {
        final result = await _saveImageToProfileFolder(
          byteData.buffer.asUint8List(),
          fileName,
        );
        if (!result) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Failed to save image')));
          return;
        }
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to Profile folder')),
        );
        return;
      } else {
        final directory = await getExternalStorageDirectory();
        final profileDir = Directory('${directory!.path}/../Profile/QR Codes');
        if (!await profileDir.exists()) {
          await profileDir.create(recursive: true);
        }
        final file = File('${profileDir.path}/$fileName');
        await file.writeAsBytes(byteData.buffer.asUint8List());
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to Profile/QR Codes folder')),
        );
        return;
      }
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final picturesDir = Directory('${directory.path}/Pictures');
      if (!await picturesDir.exists()) {
        await picturesDir.create(recursive: true);
      }
      final file = File('${picturesDir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Saved to Pictures folder')));
      return;
    }
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not save image: $error')));
  }
}
