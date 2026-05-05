import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerPage extends StatefulWidget {
  @override
  _LocationPickerPageState createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng? _selectedLatLng;
  String _address = 'Loading address...';
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    await Geolocator.requestPermission();
    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      _selectedLatLng = LatLng(pos.latitude, pos.longitude);
    });
    _updateAddress(_selectedLatLng!);
  }

  Future<void> _updateAddress(LatLng position) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _address =
              "${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}"
                  .replaceAll(RegExp(r'null,?\s*'), '')
                  .trim();
        });
      }
    } catch (e) {
      setState(() {
        _address = "Unable to get address";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        // appBar: AppBar(title: Text("Pick Location")),
        body: _selectedLatLng == null
            ? Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _selectedLatLng!,
                      zoom: 16,
                    ),
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },

                    // ✅ Tap to move pin
                    onTap: (LatLng tappedPosition) {
                      setState(() {
                        _selectedLatLng = tappedPosition;
                      });
                      _updateAddress(tappedPosition);
                      _mapController?.animateCamera(
                          CameraUpdate.newLatLng(tappedPosition));
                    },

                    // ✅ Draggable pin
                    markers: {
                      Marker(
                        markerId: MarkerId("selected"),
                        position: _selectedLatLng!,
                        draggable: true,
                        onDragEnd: (newPosition) {
                          setState(() {
                            _selectedLatLng = newPosition;
                          });
                          _updateAddress(newPosition);
                        },
                      ),
                    },
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Card(
                      color: Colors.white,
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          _address,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          final lat =
                              _selectedLatLng!.latitude.toStringAsFixed(6);
                          final lng =
                              _selectedLatLng!.longitude.toStringAsFixed(6);
                          final full = "$_address ($lat, $lng)";
                          Navigator.pop(context, full);
                        },
                        child: Text("Select this location"),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
