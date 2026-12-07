// lib/core/utils/device.dart
// GPS: single fix, medium accuracy, 10 s timeout, last-known fallback (SPEC §10).
// Photos: compressed by the picker (≤1024 px, JPEG q=70 ≈ ≤150 KB).
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';

class GpsFix {
  final double lat, lng;
  final bool mocked;
  final double accuracy;
  final bool lastKnown;
  const GpsFix(this.lat, this.lng, {this.mocked = false, this.accuracy = 0, this.lastKnown = false});
}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
  @override
  String toString() => message;
}

Future<GpsFix?> getLocation({bool requestPermission = true}) async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw LocationException('خدمة الموقع (GPS) متوقفة. يرجى تفعيلها من إعدادات الهاتف.');
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied && requestPermission) perm = await Geolocator.requestPermission();
  if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
    throw LocationException('يجب السماح للتطبيق بالوصول إلى الموقع لتسجيل الحضور.');
  }
  Position? p;
  var lastKnown = false;
  try {
    p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
    );
  } catch (_) {
    p = await Geolocator.getLastKnownPosition();
    lastKnown = true;
  }
  if (p == null) return null;
  return GpsFix(p.latitude, p.longitude, mocked: p.isMocked, accuracy: p.accuracy, lastKnown: lastKnown);
}

final _picker = ImagePicker();

Future<String?> pickPhoto(BuildContext context, {bool cameraOnly = false}) async {
  ImageSource? source = cameraOnly ? ImageSource.camera : null;
  source ??= await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const CircleAvatar(backgroundColor: AppTheme.primary, child: Icon(Icons.camera_alt, color: Colors.white)),
          title: const Text('التقاط بالكاميرا'),
          onTap: () => Navigator.pop(ctx, ImageSource.camera),
        ),
        ListTile(
          leading: const CircleAvatar(backgroundColor: AppTheme.accent, child: Icon(Icons.photo_library, color: Colors.white)),
          title: const Text('اختيار من المعرض'),
          onTap: () => Navigator.pop(ctx, ImageSource.gallery),
        ),
      ]),
    ),
  );
  if (source == null) return null;
  final x = await _picker.pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 70,
    preferredCameraDevice: cameraOnly ? CameraDevice.front : CameraDevice.rear,
  );
  return x?.path;
}
