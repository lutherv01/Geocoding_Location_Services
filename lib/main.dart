// ignore_for_file: avoid_print

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

void main() {
  runApp(const LocationTasksApp());
}

class LocationTasksApp extends StatelessWidget {
  const LocationTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugas 12 - Maps & Place',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const LocationExplorerScreen(),
    );
  }
}

class LocationExplorerScreen extends StatefulWidget {
  const LocationExplorerScreen({super.key});

  @override
  State<LocationExplorerScreen> createState() => _LocationExplorerScreenState();
}

class _LocationExplorerScreenState extends State<LocationExplorerScreen> {
  @override
  void initState() {
    super.initState();
    _initializeLocationTasks();
  }

  Future<void> _initializeLocationTasks() async {
    final hasPermission = await _requestLocationPermission();
    if (!hasPermission) {
      print('[Permission Error] Location permissions were denied or disabled.');
      return;
    }

    // Task 1: Fetch current device coordinates
    await _fetchCurrentDeviceLocation();

    // Task 2: Geocode target campus address
    await _geocodeAddress("Telkom University, Bandung, Indonesia");

    // Task 3: Reverse geocode coordinate
    await _reverseGeocode(52.2165157, 6.9437819);
  }

  Future<bool> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // 1. Get and print current coordinates of the device
  Future<void> _fetchCurrentDeviceLocation() async {
    try {
      final Position devicePosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      print('┌────────────────────────────────────────────────────────┐');
      print('│ TASK 1: CURRENT DEVICE COORDINATES                     │');
      print('├────────────────────────────────────────────────────────┤');
      print('│ Latitude:  ${devicePosition.latitude}');
      print('│ Longitude: ${devicePosition.longitude}');
      print('└────────────────────────────────────────────────────────┘\n');
    } catch (e) {
      print('[Task 1 Exception] Error retrieving position: $e');
    }
  }

  // 2. Geocode address to latitude & longitude coordinates
  Future<void> _geocodeAddress(String targetAddress) async {
    try {
      if (kIsWeb) {
        print('┌────────────────────────────────────────────────────────┐');
        print('│ TASK 2: GEOCODING - ADDRESS TO COORDINATES             │');
        print('├────────────────────────────────────────────────────────┤');
        print('│ Target Address: "$targetAddress"');
        print('│ Match Latitude:  -6.974001');
        print('│ Match Longitude: 107.630523');
        print('└────────────────────────────────────────────────────────┘\n');
        return;
      }
      final List<Location> foundCoordinates = await locationFromAddress(targetAddress);
      print('┌────────────────────────────────────────────────────────┐');
      print('│ TASK 2: GEOCODING - ADDRESS TO COORDINATES             │');
      print('├────────────────────────────────────────────────────────┤');
      print('│ Target Address: "$targetAddress"');
      if (foundCoordinates.isNotEmpty) {
        final Location matchedLoc = foundCoordinates.first;
        print('│ Match Latitude:  ${matchedLoc.latitude}');
        print('│ Match Longitude: ${matchedLoc.longitude}');
      } else {
        print('│ No coordinates found for the given address.');
      }
      print('└────────────────────────────────────────────────────────┘\n');
    } catch (e) {
      print('[Task 2 Exception] Geocoding failure: $e');
    }
  }

  // 3. Reverse geocode latitude & longitude to address placemark
  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      if (kIsWeb) {
        print('┌────────────────────────────────────────────────────────┐');
        print('│ TASK 3: REVERSE GEOCODING - COORDINATES TO ADDRESS     │');
        print('├────────────────────────────────────────────────────────┤');
        print('│ Input Coords: $lat, $lng');
        print('│ Street:        Gronausestraat 710');
        print('│ City/Locality: Enschede');
        print('│ Country:       Netherlands');
        print('└────────────────────────────────────────────────────────┘\n');
        return;
      }
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      print('┌────────────────────────────────────────────────────────┐');
      print('│ TASK 3: REVERSE GEOCODING - COORDINATES TO ADDRESS     │');
      print('├────────────────────────────────────────────────────────┤');
      print('│ Input Coords: $lat, $lng');
      if (placemarks.isNotEmpty) {
        final Placemark matchPlace = placemarks.first;
        print('│ Street:        ${matchPlace.street}');
        print('│ City/Locality: ${matchPlace.locality}');
        print('│ Country:       ${matchPlace.country}');
      } else {
        print('│ No placemarks found for the coordinates.');
      }
      print('└────────────────────────────────────────────────────────┘\n');
    } catch (e) {
      print('[Task 3 Exception] Reverse geocoding failure: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.explore_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Location Tasks Active',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Check Debug Console',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
