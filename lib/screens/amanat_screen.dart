import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/constants.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'center_details_screen.dart';

const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// شاشة 14: Amanat Centers - خريطة OpenStreetMap + GPS + قائمة مرتبة بالأقرب
class AmanatScreen extends StatefulWidget {
  const AmanatScreen({super.key});
  @override
  State<AmanatScreen> createState() => _AmanatScreenState();
}

class _AmanatScreenState extends State<AmanatScreen> {
  final _map = MapController();
  LatLng? _me;
  final _dist = const Distance();

  /// GPS: بنطلب الإذن وبعدين نجيب الموقع الحالي
  Future<void> _locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw 'Location service (GPS) is turned off';
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) throw 'Location permission was denied';
      final pos = await Geolocator.getCurrentPosition();
      final me = LatLng(pos.latitude, pos.longitude);
      setState(() => _me = me);
      _map.move(me, 12);
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = [...amanatCenters];
    if (_me != null) list.sort((a, b) => _dist(_me!, a.pos).compareTo(_dist(_me!, b.pos)));
    return Scaffold(
      appBar: AppBar(title: const Text('Amanat Centers')),
      body: Column(children: [
        SizedBox(
          height: 300,
          child: Stack(children: [
            FlutterMap(
              mapController: _map,
              options: const MapOptions(initialCenter: LatLng(30.05, 31.25), initialZoom: 9.5),
              children: [
                TileLayer(urlTemplate: tileUrl, userAgentPackageName: 'com.findinegypt.find_in_egypt'),
                MarkerLayer(markers: [
                  for (final c in amanatCenters)
                    Marker(point: c.pos, width: 44, height: 50, child: GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CenterDetailsScreen(center: c))),
                      child: const Icon(Icons.location_on, color: AppColors.red, size: 44))),
                  if (_me != null) Marker(point: _me!, width: 26, height: 26, child: Container(decoration: BoxDecoration(color: AppColors.sky, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: softShadow(.3)))),
                ]),
                const RichAttributionWidget(attributions: [TextSourceAttribution('© OpenStreetMap contributors')]),
              ],
            ),
            Positioned(
              right: 12, top: 12,
              child: FloatingActionButton.small(heroTag: 'loc', backgroundColor: Colors.white, onPressed: _locate, child: const Icon(Icons.my_location, color: AppColors.navy)),
            ),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            if (_me == null) const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Tap the location button to sort centers by distance', style: TextStyle(color: AppColors.grey, fontSize: 12))),
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CenterDetailsScreen(center: c))),
                  child: Row(children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.account_balance_rounded, color: AppColors.navy)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(c.address, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                    ])),
                    if (_me != null) Pill('${_dist.as(LengthUnit.Kilometer, _me!, c.pos).toStringAsFixed(1)} km', AppColors.green),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
