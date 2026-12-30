import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class GetBookings {
  final BookingRepository _repo;
  GetBookings(this._repo);
  Future<List<Booking>> call() => _repo.getBookings();
}
