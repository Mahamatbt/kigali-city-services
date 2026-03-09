import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/firestore_service.dart';
import 'package:kigali_city_services/features/directory/listing_detail_screen.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Approximate center of Kigali
  final LatLng _kigaliCenter = const LatLng(-1.9441, 30.0619);
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(allListingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Map', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: listingsAsync.when(
        data: (listings) {
          Set<Marker> markers = listings.map((listing) {
            return Marker(
              markerId: MarkerId(listing.id),
              position: LatLng(listing.latitude, listing.longitude),
              infoWindow: InfoWindow(
                title: listing.name,
                snippet: listing.category,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ListingDetailScreen(listing: listing),
                  ));
                },
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                _getHueForCategory(listing.category),
              ),
            );
          }).toSet();

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _kigaliCenter,
              zoom: 13,
            ),
            markers: markers,
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading map data: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mapController?.animateCamera(CameraUpdate.newLatLngZoom(_kigaliCenter, 13));
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.my_location, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  double _getHueForCategory(String category) {
    switch (category) {
      case 'Hospital': return BitmapDescriptor.hueRed;
      case 'Police Station': return BitmapDescriptor.hueBlue;
      case 'Library': return BitmapDescriptor.hueCyan;
      case 'Restaurant': return BitmapDescriptor.hueOrange;
      case 'Café': return BitmapDescriptor.hueYellow;
      case 'Park': return BitmapDescriptor.hueGreen;
      case 'Tourist Attraction': return BitmapDescriptor.hueViolet;
      default: return BitmapDescriptor.hueMagenta;
    }
  }
}
