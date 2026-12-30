import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _ds;
  BookingRepositoryImpl(this._ds);
  @override
  Future<List<Booking>> getBookings() => _ds.getBookings();
  @override
  Future<Booking> createBooking(Booking booking) => _ds.createBooking(booking);
}
