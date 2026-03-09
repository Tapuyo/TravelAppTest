import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../models/booking.dart';
import '../models/booking_stop.dart';
import '../services/supabase_service.dart';
import '../widgets/segmented_toggle.dart';
import '../widgets/location_type_toggle.dart';
import '../widgets/location_autocomplete.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  final SupabaseService _supabaseService = SupabaseService();

  String _tripType = 'One-way';

  // Pickup Dates
  DateTime? _pickupDate;
  TimeOfDay? _pickupTime;

  // Pickup Location
  String _pickupType = 'Location';
  String _pickupLocationName = '';
  double _pickupLat = 0.0;
  double _pickupLng = 0.0;
  final TextEditingController _pickupController = TextEditingController();

  // Dropoff Location
  String _dropoffType = 'Location';
  String _dropoffLocationName = '';
  double _dropoffLat = 0.0;
  double _dropoffLng = 0.0;
  final TextEditingController _dropoffController = TextEditingController();

  // Stops
  List<Map<String, dynamic>> _stops = [];

  bool _isLoading = false;

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _fixedLocations = [
    {'name': 'JFK Airport, New York, NY', 'lat': 40.6413, 'lng': -73.7781},
    {
      'name': 'LaGuardia Airport, New York, NY',
      'lat': 40.7769,
      'lng': -73.8740,
    },
    {
      'name': 'Newark Liberty Intl Airport, NJ',
      'lat': 40.6895,
      'lng': -74.1745,
    },
    {'name': 'Times Square, New York, NY', 'lat': 40.7580, 'lng': -73.9855},
    {'name': 'Central Park, New York, NY', 'lat': 40.7812, 'lng': -73.9665},
    {'name': 'Empire State Building, NY', 'lat': 40.7484, 'lng': -73.9857},
  ];

  void _addStop() {
    setState(() {
      _stops.add({
        'controller': TextEditingController(),
        'location': '',
        'lat': 0.0,
        'lng': 0.0,
      });
    });
  }

  void _removeStop(int index) {
    setState(() {
      _stops[index]['controller'].dispose();
      _stops.removeAt(index);
    });
  }

  void _submit() async {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      if (_pickupDate == null || _pickupTime == null) {
        _showError('Please select both pickup date and time.');
        return;
      }
      if (_pickupLocationName.isEmpty || _dropoffLocationName.isEmpty) {
        _showError('Please enter both pickup and drop-off locations.');
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final formData = _formKey.currentState!.value;

        final pickupDateTime = DateTime(
          _pickupDate!.year,
          _pickupDate!.month,
          _pickupDate!.day,
          _pickupTime!.hour,
          _pickupTime!.minute,
        );

        final booking = Booking(
          tripType: _tripType.toLowerCase().replaceAll('-', '_'),
          pickupDatetime: pickupDateTime,
          pickupType: _pickupType.toLowerCase(),
          pickupLocation: _pickupLocationName,
          pickupLat: _pickupLat,
          pickupLng: _pickupLng,
          dropoffType: _dropoffType.toLowerCase(),
          dropoffLocation: _dropoffLocationName,
          dropoffLat: _dropoffLat,
          dropoffLng: _dropoffLng,
          passengerCount: int.tryParse(formData['passenger_count'] ?? '1') ?? 1,
          contactPhone: formData['contact_phone'] ?? '',
          contactFirstName: formData['contact_first_name'] ?? '',
          contactLastName: formData['contact_last_name'] ?? '',
          contactEmail: formData['contact_email'] ?? '',
        );

        final List<BookingStop> stops = [];
        for (int i = 0; i < _stops.length; i++) {
          final stop = _stops[i];
          if (stop['location'].toString().isNotEmpty) {
            stops.add(
              BookingStop(
                bookingId: '', // Will be set in service
                stopOrder: i + 1,
                location: stop['location'],
                lat: stop['lat'],
                lng: stop['lng'],
              ),
            );
          }
        }

        await _supabaseService.createBooking(booking, stops);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          _resetForm();
        }
      } catch (e) {
        _showError(e.toString());
      } finally {
        if (mounted)
          setState(() {
            _isLoading = false;
          });
      }
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _pickupController.clear();
    _dropoffController.clear();
    setState(() {
      _pickupDate = null;
      _pickupTime = null;
      _pickupLocationName = '';
      _dropoffLocationName = '';
      for (var stop in _stops) {
        stop['controller'].dispose();
      }
      _stops.clear();
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.speed, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            const Text(
              'Travel App',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: FormBuilder(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Let's get you on your way!",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SegmentedToggle(
                      options: const ['One-way', 'Hourly'],
                      selectedOption: _tripType,
                      onChanged: (val) => setState(() => _tripType = val),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Pickup',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (date != null)
                                setState(() => _pickupDate = date);
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.calendar_today,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                              ),
                              child: Text(
                                _pickupDate == null
                                    ? 'Select Date'
                                    : DateFormat(
                                        'MM/dd/yyyy',
                                      ).format(_pickupDate!),
                                style: TextStyle(
                                  color: _pickupDate == null
                                      ? AppTheme.hintColor
                                      : AppTheme.textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null)
                                setState(() => _pickupTime = time);
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.access_time,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                              ),
                              child: Text(
                                _pickupTime == null
                                    ? 'Select Time'
                                    : _pickupTime!.format(context),
                                style: TextStyle(
                                  color: _pickupTime == null
                                      ? AppTheme.hintColor
                                      : AppTheme.textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LocationTypeToggle(
                      selectedType: _pickupType,
                      onChanged: (val) => setState(() => _pickupType = val),
                    ),
                    const SizedBox(height: 8),
                    LocationAutocomplete(
                      controller: _pickupController,
                      labelText: 'Location',
                      locations: _fixedLocations,
                      onSelected: (name, lat, lng) {
                        _pickupLocationName = name;
                        _pickupLat = lat;
                        _pickupLng = lng;
                      },
                    ),
                    const SizedBox(height: 16),
                    ..._stops.asMap().entries.map((entry) {
                      int idx = entry.key;
                      var stop = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: LocationAutocomplete(
                                controller: stop['controller'],
                                labelText: 'Stop ${idx + 1}',
                                locations: _fixedLocations,
                                onSelected: (name, lat, lng) {
                                  setState(() {
                                    _stops[idx]['location'] = name;
                                    _stops[idx]['lat'] = lat;
                                    _stops[idx]['lng'] = lng;
                                  });
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _removeStop(idx),
                            ),
                          ],
                        ),
                      );
                    }),
                    GestureDetector(
                      onTap: _addStop,
                      child: const Text(
                        '+ Add a stop',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Drop off',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LocationTypeToggle(
                      selectedType: _dropoffType,
                      onChanged: (val) => setState(() => _dropoffType = val),
                    ),
                    const SizedBox(height: 8),
                    LocationAutocomplete(
                      controller: _dropoffController,
                      labelText: 'Location',
                      locations: _fixedLocations,
                      onSelected: (name, lat, lng) {
                        _dropoffLocationName = name;
                        _dropoffLat = lat;
                        _dropoffLng = lng;
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Contact Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FormBuilderTextField(
                      name: 'contact_phone',
                      decoration: const InputDecoration(
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Text('🇺🇸', style: TextStyle(fontSize: 20)),
                        ),
                        hintText: '+1',
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty)
                          return 'Phone number required';
                        return null;
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        "We don't have that phone number on file. Please provide additional contact information.",
                        style: TextStyle(
                          color: AppTheme.hintColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: FormBuilderTextField(
                            name: 'contact_first_name',
                            decoration: const InputDecoration(
                              labelText: 'First name',
                              prefixIcon: Icon(
                                Icons.person,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            validator: (val) =>
                                val == null || val.isEmpty ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FormBuilderTextField(
                            name: 'contact_last_name',
                            decoration: const InputDecoration(
                              labelText: 'Last name',
                              prefixIcon: Icon(
                                Icons.person,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            validator: (val) =>
                                val == null || val.isEmpty ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FormBuilderTextField(
                      name: 'contact_email',
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(
                          Icons.alternate_email,
                          color: AppTheme.primaryColor,
                        ),
                        hintText: 'name@example.com',
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Email required';
                        if (!val.contains('@')) return 'Invalid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'How many passengers are expected for the trip?',
                      style: TextStyle(color: AppTheme.hintColor, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 150,
                      child: FormBuilderTextField(
                        name: 'passenger_count',
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '# Passengers',
                          hintText: '#',
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Continue'),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }
}
