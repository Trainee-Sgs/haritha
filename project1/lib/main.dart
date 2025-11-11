import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'utils.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _weather;
  bool _loading = true;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _getWeatherByLocation();
  }

  Future<void> _getWeatherByLocation() async {
    setState(() => _loading = true);

    // Request location permission
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission denied')),
      );
      setState(() => _loading = false);
      return;
    }

    try {
      // Get current position
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      _latitude = position.latitude;
      _longitude = position.longitude;

      // Fetch weather using lat/lon
      final url = Uri.parse(
          '$baseUrl?lat=$_latitude&lon=$_longitude&appid=$apiKey&units=metric');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          _weather = jsonDecode(response.body);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch weather')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD), // light blue background
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2196F3), // professional blue color
      ),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : _weather != null
                ? Card(
                    elevation: 8,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.all(20),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              _weather!['name'],
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ListTile(
                            leading: const Icon(Icons.thermostat, color: Colors.blue),
                            title: const Text('Temperature'),
                            trailing: Text('${_weather!['main']['temp']} °C'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.cloud, color: Colors.grey),
                            title: const Text('Description'),
                            trailing: Text(_weather!['weather'][0]['description']),
                          ),
                          ListTile(
                            leading: const Icon(Icons.water_drop, color: Colors.lightBlue),
                            title: const Text('Humidity'),
                            trailing: Text('${_weather!['main']['humidity']} %'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.air, color: Colors.teal),
                            title: const Text('Wind Speed'),
                            trailing: Text('${_weather!['wind']['speed']} m/s'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.location_on, color: Colors.redAccent),
                            title: const Text('Coordinates'),
                            subtitle: Text(
                                'Lat: ${_latitude?.toStringAsFixed(4)}, Lon: ${_longitude?.toStringAsFixed(4)}'),
                          ),
                        ],
                      ),
                    ),
                  )
                : const Text('Unable to fetch weather'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2196F3),
        onPressed: _getWeatherByLocation,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
