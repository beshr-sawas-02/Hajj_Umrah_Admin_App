abstract class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String main = '/main';

  // Sub-screens
  static const String dashboard = '/dashboard';
  static const String bookings = '/bookings';
  static const String bookingDetails = '/bookings/details';

  static const String passports = '/passports';
  static const String passportsPending = '/passports/pending';
  static const String passportVerify = '/passports/verify';

  static const String familyProof = '/family-proof';
  static const String familyProofVerify = '/family-proof/verify';

  static const String embassy = '/embassy';
  static const String embassyDetails = '/embassy/details';

  static const String packages = '/packages';
  static const String packageForm = '/packages/form';
  static const String packageDetails = '/packages/details';

  static const String hotels = '/hotels';
  static const String hotelForm = '/hotels/form';
  static const String hotelDetails = '/hotels/details';

  static const String users = '/users';
  static const String userDetails = '/users/details';

  static const String admins = '/admins';
  static const String adminForm = '/admins/form';
}