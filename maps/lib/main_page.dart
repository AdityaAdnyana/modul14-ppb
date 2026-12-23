import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:maps/location.dart';

class MainPage extends StatefulWidget {
  final List<CusLocation> savedLocation;

  const MainPage({super.key, required this.savedLocation});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final MapController mapController = MapController();
  LatLng center = const LatLng(-7.313404003597617, 112.72757800487472);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 16,
              onTap: onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.aditya.maps',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.blue,
                      size: 40,
                    ),
                  ),
                ],
              ),
              MarkerLayer(
                markers: widget.savedLocation.map((loc) {
                  return Marker(
                    point: LatLng(loc.lat, loc.lng),
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Text(
                _isLoading
                    ? 'Mengambil alamat...'
                    : 'Tap di map untuk menambahkan lokasi',
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        onPressed: _moveToCurrentLocation,
        child: const Icon(Icons.location_on),
      ),
    );
  }

  Future<void> _moveToCurrentLocation() async {
    try {
      final LatLng myLoc = await getMyLocation();
      if (!mounted) return;
      setState(() {
        center = myLoc;
      });
      mapController.move(center, 16);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil lokasi saat ini')),
      );
    }
  }

  Future<LatLng> getMyLocation() async {
    final bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isLocationEnabled) {
      throw Exception('Layanan GPS belum aktif');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen');
    }

    final Position pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return LatLng(pos.latitude, pos.longitude);
  }

  Future<void> onMapTap(TapPosition tapPosition, LatLng point) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      center = point;
    });
    mapController.move(center, 16);

    String alamat = 'Alamat tidak ditemukan';
    try {
      final List<Placemark> placemarks = await Geocoding()
          .placemarkFromCoordinates(point.latitude, point.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts =
            [
                  place.street,
                  place.subLocality,
                  place.locality,
                  place.administrativeArea,
                  place.country,
                ]
                .where((part) => part != null && part.trim().isNotEmpty)
                .cast<String>();

        if (parts.isNotEmpty) {
          alamat = parts.join(', ');
        }
      }

      final CusLocation loc = CusLocation(
        alamat: alamat,
        lat: point.latitude,
        lng: point.longitude,
      );
      if (!mounted) return;
      Navigator.pop(context, loc);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal mengambil alamat')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
