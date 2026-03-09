class Booking {
  final String? id;
  final String tripType;
  final DateTime pickupDatetime;
  
  final String pickupType;
  final String pickupLocation;
  final double pickupLat;
  final double pickupLng;
  
  final String dropoffType;
  final String dropoffLocation;
  final double dropoffLat;
  final double dropoffLng;
  
  final int passengerCount;
  
  final String contactPhone;
  final String contactFirstName;
  final String contactLastName;
  final String contactEmail;
  
  final DateTime? createdAt;

  Booking({
    this.id,
    required this.tripType,
    required this.pickupDatetime,
    required this.pickupType,
    required this.pickupLocation,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffType,
    required this.dropoffLocation,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.passengerCount,
    required this.contactPhone,
    required this.contactFirstName,
    required this.contactLastName,
    required this.contactEmail,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'trip_type': tripType,
      'pickup_datetime': pickupDatetime.toIso8601String(),
      'pickup_type': pickupType,
      'pickup_location': pickupLocation,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dropoff_type': dropoffType,
      'dropoff_location': dropoffLocation,
      'dropoff_lat': dropoffLat,
      'dropoff_lng': dropoffLng,
      'passenger_count': passengerCount,
      'contact_phone': contactPhone,
      'contact_first_name': contactFirstName,
      'contact_last_name': contactLastName,
      'contact_email': contactEmail,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      tripType: map['trip_type'] ?? '',
      pickupDatetime: DateTime.parse(map['pickup_datetime']),
      pickupType: map['pickup_type'] ?? '',
      pickupLocation: map['pickup_location'] ?? '',
      pickupLat: map['pickup_lat']?.toDouble() ?? 0.0,
      pickupLng: map['pickup_lng']?.toDouble() ?? 0.0,
      dropoffType: map['dropoff_type'] ?? '',
      dropoffLocation: map['dropoff_location'] ?? '',
      dropoffLat: map['dropoff_lat']?.toDouble() ?? 0.0,
      dropoffLng: map['dropoff_lng']?.toDouble() ?? 0.0,
      passengerCount: map['passenger_count']?.toInt() ?? 0,
      contactPhone: map['contact_phone'] ?? '',
      contactFirstName: map['contact_first_name'] ?? '',
      contactLastName: map['contact_last_name'] ?? '',
      contactEmail: map['contact_email'] ?? '',
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
    );
  }
}
