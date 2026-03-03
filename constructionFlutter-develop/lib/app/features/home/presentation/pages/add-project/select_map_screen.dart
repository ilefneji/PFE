import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../config/app_raduis.dart';
import '../../../../../config/app_text_styles.dart';

class SelectMapScreen extends StatefulWidget {
  const SelectMapScreen({super.key});

  @override
  _SelectMapScreenState createState() => _SelectMapScreenState();
}

class _SelectMapScreenState extends State<SelectMapScreen> {
  late MapController mapController;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    initializeMapController();
    mapController.listenerMapLongTapping.addListener(() async {
      if (mapController.listenerMapLongTapping.value != null) {
        final tappedPoint = mapController.listenerMapLongTapping.value!;

        // Get location details from coordinates
        final List<Placemark> placemarks = await placemarkFromCoordinates(
          tappedPoint.latitude!,
          tappedPoint.longitude!,
        );
        final String locationName = placemarks.isNotEmpty ? placemarks[0].name ?? "Unknown location" : "Unknown location";

        // Return name, latitude, and longitude as a map
        Navigator.pop(context, {
          'name': locationName,
          'latitude': tappedPoint.latitude!,
          'longitude': tappedPoint.longitude!,
        });
      }
    });
  }

  Future<void> initializeMapController() async {
    mapController = MapController.withUserPosition(
      trackUserLocation: const UserTrackingOption(
        enableTracking: true,
      ),
    );
    setState(() {
      isLoading = false;
    });
    final status = await Permission.location.status;

    status.isGranted ?  await _addMarker(): null;
  }

  Future<void> _addMarker() async {

    final Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final GeoPoint userLocation = GeoPoint(
      latitude: position.latitude,
      longitude: position.longitude,
    );

    await mapController.changeLocation(userLocation);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : Stack(
      fit: StackFit.expand,
      children: [
        OSMFlutter(
          controller: mapController,
          osmOption: OSMOption(
            userTrackingOption: const UserTrackingOption(
              enableTracking: true,
            ),
            zoomOption: const ZoomOption(
              initZoom: 16,
              minZoomLevel: 5,
              stepZoom: 2.0,
            ),
            userLocationMarker: UserLocationMaker(
              personMarker: const MarkerIcon(
                icon: Icon(
                  Icons.location_history_rounded,
                  color: Colors.red,
                  size: 48,
                ),
              ),
              directionArrowMarker: const MarkerIcon(
                icon: Icon(
                  Icons.double_arrow,
                  size: 48,
                ),
              ),
            ),
            roadConfiguration: const RoadOption(
              roadColor: Colors.yellowAccent,
            ),
            markerOption: MarkerOption(
              defaultMarker: const MarkerIcon(
                icon: Icon(
                  Icons.person_pin_circle,
                  color: Colors.blue,
                  size: 56,
                ),
              ),
            ),
          ),
          onGeoPointClicked: (gp) {
            print(gp);
          },
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Text("Appuyez longuement sur l'emplacement de votre projet pour le sélectionner",
                style: AppTextStyles.detailProjectStyle.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                )),
          ),
        ),
      ],
    ),
  );

  @override
  void dispose() {
    // Dispose MapController
    mapController.dispose();
    super.dispose();
  }
}
