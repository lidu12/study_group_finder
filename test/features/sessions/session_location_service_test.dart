import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:study_group_finder/features/sessions/data/session_location_service.dart';

void main() {
  late GeolocatorPlatform previousPlatform;
  late _FakeGeolocator location;
  final service = AndroidSessionLocationService();

  setUp(() {
    previousPlatform = GeolocatorPlatform.instance;
    location = _FakeGeolocator();
    GeolocatorPlatform.instance = location;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    GeolocatorPlatform.instance = previousPlatform;
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'attaches coordinates when permission is granted from the prompt',
    () async {
      location.permission = LocationPermission.denied;
      location.requestedPermission = LocationPermission.whileInUse;

      expect(await service.currentLocation(), (
        latitude: 9.03,
        longitude: 38.76,
      ));
      expect(location.permissionRequests, 1);
      expect(location.positionRequests, 1);
    },
  );

  test('uses existing permission without showing a prompt again', () async {
    location.permission = LocationPermission.always;

    expect(await service.currentLocation(), (latitude: 9.03, longitude: 38.76));
    expect(location.permissionRequests, 0);
  });

  test('offers manual entry when device location is turned off', () async {
    location.enabled = false;

    await expectLater(
      service.currentLocation(),
      _locationFailure('services are off'),
    );
    expect(location.permissionRequests, 0);
    expect(location.positionRequests, 0);
  });

  test('offers manual entry when the user declines the prompt', () async {
    location.permission = LocationPermission.denied;
    location.requestedPermission = LocationPermission.denied;

    await expectLater(
      service.currentLocation(),
      _locationFailure('permission was denied'),
    );
    expect(location.permissionRequests, 1);
    expect(location.positionRequests, 0);
  });

  test('directs the user to settings when permission is blocked', () async {
    location.permission = LocationPermission.deniedForever;

    await expectLater(
      service.currentLocation(),
      _locationFailure('Enable it in app settings'),
    );
    expect(location.permissionRequests, 0);
    expect(location.positionRequests, 0);
  });

  test('explains when Android cannot determine permission', () async {
    location.permission = LocationPermission.unableToDetermine;

    await expectLater(
      service.currentLocation(),
      _locationFailure('Could not check location permission'),
    );
    expect(location.permissionRequests, 0);
    expect(location.positionRequests, 0);
  });

  test('offers manual entry when fetching coordinates times out', () async {
    location.positionError = TimeoutException('Timed out');

    await expectLater(
      service.currentLocation(),
      _locationFailure('Location took too long'),
    );
    expect(location.positionRequests, 1);
  });
}

Matcher _locationFailure(String messagePart) => throwsA(
  isA<SessionLocationFailure>().having(
    (failure) => failure.message,
    'message',
    allOf(contains(messagePart), contains('meeting place manually')),
  ),
);

class _FakeGeolocator extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requestedPermission = LocationPermission.whileInUse;
  Object? positionError;
  int permissionRequests = 0;
  int positionRequests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    positionRequests++;
    if (positionError case final error?) throw error;
    return Position(
      latitude: 9.03,
      longitude: 38.76,
      timestamp: DateTime.utc(2026),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}
