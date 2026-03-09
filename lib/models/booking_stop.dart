class BookingStop {
  final String? id;
  final String bookingId;
  final int stopOrder;
  final String location;
  final double lat;
  final double lng;

  BookingStop({
    this.id,
    required this.bookingId,
    required this.stopOrder,
    required this.location,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'booking_id': bookingId,
      'stop_order': stopOrder,
      'location': location,
      'lat': lat,
      'lng': lng,
    };
  }

  factory BookingStop.fromMap(Map<String, dynamic> map) {
    return BookingStop(
      id: map['id'],
      bookingId: map['booking_id'] ?? '',
      stopOrder: map['stop_order']?.toInt() ?? 0,
      location: map['location'] ?? '',
      lat: map['lat']?.toDouble() ?? 0.0,
      lng: map['lng']?.toDouble() ?? 0.0,
    );
  }
}
