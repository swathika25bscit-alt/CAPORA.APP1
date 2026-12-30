import 'package:flutter/foundation.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/get_bookings.dart';
import '../../domain/usecases/create_booking.dart';

class BookingProvider extends ChangeNotifier {
  final GetBookings _getBookings;
  final CreateBooking _createBooking;
  BookingProvider(this._getBookings, this._createBooking);

  List<Booking> _bookings = [];
  List<Booking> get bookings => _bookings;
  bool _loading = false;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _bookings = await _getBookings();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Booking?> create(Booking booking) async {
    try {
      final created = await _createBooking(booking);
      _bookings = [created, ..._bookings];
      notifyListeners();
      return created;
    } catch (_) {
      return null;
    }
  }
}
