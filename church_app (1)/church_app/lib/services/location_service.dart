// lib/services/location_service.dart
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../core/constants.dart';

class LocationResult {
  final LatLng position;
  final String? displayName;

  const LocationResult({required this.position, this.displayName});
}

class LocationService {
  // ── Permissão e posição atual ─────────────────────────────────────────────

  static Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static Future<LatLng?> getCurrentPosition() async {
    final hasPermission = await checkAndRequestPermission();
    if (!hasPermission) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      return null;
    }
  }

  // ── Pesquisa de endereço via Nominatim (OpenStreetMap) ───────────────────

  static Future<List<LocationResult>> searchAddress(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(AppConstants.nominatimSearchUrl).replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': '5',
          'accept-language': 'pt-BR',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': '${AppConstants.appName}/${AppConstants.appVersion}'
              ' (${AppConstants.packageName})',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return [];

      final List<dynamic> results = jsonDecode(response.body);
      return results.map((r) {
        final lat = double.tryParse(r['lat']?.toString() ?? '') ?? 0;
        final lon = double.tryParse(r['lon']?.toString() ?? '') ?? 0;
        return LocationResult(
          position: LatLng(lat, lon),
          displayName: r['display_name']?.toString(),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ── Geocodificação reversa (lat/lng → endereço) ───────────────────────────

  static Future<String?> reverseGeocode(LatLng position) async {
    try {
      final uri = Uri.parse(
              'https://nominatim.openstreetmap.org/reverse')
          .replace(queryParameters: {
        'lat': position.latitude.toString(),
        'lon': position.longitude.toString(),
        'format': 'json',
        'accept-language': 'pt-BR',
      });

      final response = await http.get(uri, headers: {
        'User-Agent': '${AppConstants.appName}/${AppConstants.appVersion}'
            ' (${AppConstants.packageName})',
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      return data['display_name']?.toString();
    } catch (e) {
      return null;
    }
  }
}
