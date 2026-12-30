import '../../../../core/network/api_client.dart';
import '../../domain/entities/booking.dart';

class BookingRemoteDataSource {
  final ApiClient _api;
  final List<Booking> _cache = [];
  BookingRemoteDataSource(this._api);

  Future<List<Booking>> getBookings() async {
    try {
      final data = await _api.get('/bookings');
      return (data as List).map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      return List.unmodifiable(_cache);
    }
  }

  Future<Booking> createBooking(Booking booking) async {
    try {
      final data = await _api.post('/bookings', booking.toJson());
      return Booking.fromJson(data as Map<String, dynamic>);
    } on ApiException {
      _cache.add(booking);
      return booking;
    }
  }
}
