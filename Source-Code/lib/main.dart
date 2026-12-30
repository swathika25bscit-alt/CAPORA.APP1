import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/alerts/data/datasources/alert_remote_datasource.dart';
import 'features/alerts/presentation/providers/alert_provider.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/login.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/booking/data/datasources/booking_remote_datasource.dart';
import 'features/booking/data/repositories/booking_repository_impl.dart';
import 'features/booking/domain/usecases/create_booking.dart';
import 'features/booking/domain/usecases/get_bookings.dart';
import 'features/booking/presentation/providers/booking_provider.dart';
import 'features/resources/data/datasources/resource_remote_datasource.dart';
import 'features/resources/presentation/providers/resource_provider.dart';
import 'features/shelter/data/datasources/shelter_remote_datasource.dart';
import 'features/shelter/data/repositories/shelter_repository_impl.dart';
import 'features/shelter/domain/usecases/add_shelter.dart';
import 'features/shelter/domain/usecases/get_shelters.dart';
import 'features/shelter/presentation/pages/home_shell.dart';
import 'features/shelter/presentation/providers/shelter_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedUrl = prefs.getString('capora_api_url') ?? AppConstants.defaultApiUrl;
  final api = ApiClient(baseUrl: savedUrl);

  final shelterDs = ShelterRemoteDataSource(api);
  final shelterRepo = ShelterRepositoryImpl(shelterDs);
  final bookingRepo = BookingRepositoryImpl(BookingRemoteDataSource(api));
  final authRepo = AuthRepositoryImpl(AuthLocalDataSource(), api);
  final resourceDs = ResourceRemoteDataSource(api);
  final alertDs = AlertRemoteDataSource(api);

  final authProvider = AuthProvider(Login(authRepo), Logout(authRepo), authRepo);
  await authProvider.restore();

  runApp(CaporaApp(
    api: api,
    authProvider: authProvider,
    shelterProvider: ShelterProvider(GetShelters(shelterRepo), AddShelter(shelterRepo), shelterDs),
    bookingProvider: BookingProvider(GetBookings(bookingRepo), CreateBooking(bookingRepo)),
    resourceProvider: ResourceProvider(resourceDs),
    alertProvider: AlertProvider(alertDs),
  ));
}

class CaporaApp extends StatelessWidget {
  final ApiClient api;
  final AuthProvider authProvider;
  final ShelterProvider shelterProvider;
  final BookingProvider bookingProvider;
  final ResourceProvider resourceProvider;
  final AlertProvider alertProvider;

  const CaporaApp({
    super.key,
    required this.api,
    required this.authProvider,
    required this.shelterProvider,
    required this.bookingProvider,
    required this.resourceProvider,
    required this.alertProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: shelterProvider),
        ChangeNotifierProvider.value(value: bookingProvider),
        ChangeNotifierProvider.value(value: resourceProvider),
        ChangeNotifierProvider.value(value: alertProvider),
      ],
      child: MaterialApp(
        title: 'CAPORA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) => auth.isLoggedIn ? HomeShell(api: api) : const LoginPage(),
        ),
      ),
    );
  }
}
