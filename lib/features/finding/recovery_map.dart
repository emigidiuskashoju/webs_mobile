import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RecoveryMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double? accuracy;

  const RecoveryMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    final point = LatLng(
      latitude,
      longitude,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 16,
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName:
                'com.webs.webs_mobile',
          ),

          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 60,
                height: 60,
                child: const Icon(
                  Icons.location_pin,
                  size: 50,
                ),
              ),
            ],
          ),

          RichAttributionWidget(
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
              ),
            ],
          ),
        ],
      ),
    );
  }
}