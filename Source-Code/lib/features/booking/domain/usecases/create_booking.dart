import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class CreateBooking {
  final BookingRepository _repo;
  CreateBooking(this._repo);
  Future<Booking> call(Booking booking) => _repo.createBooking(booking);
}
