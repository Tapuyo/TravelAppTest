import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';
import '../models/booking_stop.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> createBooking(Booking booking, List<BookingStop> stops) async {
    try {
      // Insert booking and return the inserted row to get the generated ID
      final bookingResponse = await _client
          .from('bookings')
          .insert(booking.toMap())
          .select()
          .single();

      final String bookingId = bookingResponse['id'];

      // Insert stops if any
      if (stops.isNotEmpty) {
        final stopsData = stops.map((stop) {
          final map = stop.toMap();
          map['booking_id'] = bookingId;
          return map;
        }).toList();

        await _client.from('booking_stops').insert(stopsData);
      }
    } catch (e) {
      throw Exception('Failed to create booking: $e');
    }
  }
}
