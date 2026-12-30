import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

typedef SessionCoordinates = ({double latitude, double longitude});

final sessionLocationServiceProvider = Provider<SessionLocationService>(
  (ref) => AndroidSessionLocationService(),
);

abstract interface class SessionLocationService {
  Future<SessionCoordinates> currentLocation();
}

class SessionLocationFailure implements Exception {
  const SessionLocationFailure(this.message);

  final String message;
}

class AndroidSessionLocationService implements SessionLocationService {
  @override
  Future<SessionCoordinates> currentLocation() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw const SessionLocationFailure(
        'Device location is available on Android. '
        'Enter the meeting place manually.',
      );
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const SessionLocationFailure(
        'Location services are off. Turn them on or enter the meeting '
        'place manually.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    switch (permission) {
      case LocationPermission.deniedForever:
        throw const SessionLocationFailure(
          'Location access is blocked. Enable it in app settings or '
          'enter the meeting place manually.',
        );
      case LocationPermission.denied:
        throw const SessionLocationFailure(
          'Location permission was denied. '
          'Enter the meeting place manually.',
        );
      case LocationPermission.unableToDetermine:
        throw const SessionLocationFailure(
          'Could not check location permission. '
          'Enter the meeting place manually.',
        );
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return (latitude: position.latitude, longitude: position.longitude);
    } on TimeoutException {
      throw const SessionLocationFailure(
        'Location took too long. Try again or enter the meeting '
        'place manually.',
      );
    }
  }
}
