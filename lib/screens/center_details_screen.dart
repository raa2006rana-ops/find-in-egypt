import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/constants.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'amanat_screen.dart';

/// شاشة 15: Center Details - بيانات المركز + خريطة + فتح في Google Maps + اتصال
class CenterDetailsScreen extends StatelessWidget {
  final AmanatCenter center;
  const CenterDetailsScreen({super.key, required this.center});

  Future<void> _open(String url) async => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Center Details')),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 220,
              child: FlutterMap(
                options: MapOptions(initialCenter: center.pos, initialZoom: 14, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                children: [
                  TileLayer(urlTemplate: tileUrl, userAgentPackageName: 'com.findinegypt.find_in_egypt'),
                  MarkerLayer(markers: [Marker(point: center.pos, width: 50, height: 56, child: const Icon(Icons.location_on, color: AppColors.red, size: 50))]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(center.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              _r(Icons.place_outlined, center.address),
              _r(Icons.phone_outlined, center.phone),
              _r(Icons.access_time_rounded, center.hours),
            ]),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: 'Open in Maps', icon: Icons.map_outlined,
            onTap: () => _open('https://www.google.com/maps/search/?api=1&query=${center.pos.latitude},${center.pos.longitude}'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _open('tel:${center.phone.replaceAll(' ', '')}'),
            icon: const Icon(Icons.call_outlined), label: const Text('Call'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          ),
          const SizedBox(height: 10),
          const Text('Note: center data is sample data for demo purposes.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, fontSize: 11)),
        ]),
      );

  Widget _r(IconData i, String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [Icon(i, color: AppColors.sky, size: 20), const SizedBox(width: 12), Expanded(child: Text(t))]));
}
