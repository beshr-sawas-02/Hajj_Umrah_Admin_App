class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String adminLogin = '/auth/admin/login';
  static const String userLogin = '/auth/login';
  static const String register = '/auth/register';

  // Admin Dashboard
  static const String dashboard = '/admins/dashboard';
  static const String statsComparison = '/admins/stats/comparison';
  static const String usersGrowth = '/admins/stats/users-growth';
  static const String bookingsGrowth = '/admins/stats/bookings-growth';
  static const String inbox = '/admins/inbox';

  // Admins
  static const String admins = '/admins';
  static String adminById(int id) => '/admins/$id';
  static String adminToggleActive(int id) => '/admins/$id/toggle-active';

  // Users
  static const String users = '/users';
  static const String userProfile = '/users/profile';
  static String userById(int id) => '/users/$id';
  static String userToggleActive(int id) => '/users/$id/toggle-active';

  // Bookings
  static const String bookings = '/bookings';
  static String bookingById(int id) => '/bookings/$id';
  static String bookingStatus(int id) => '/bookings/$id/status';

  // Passports
  static const String passports = '/passports';
  static const String passportsPending = '/passports/pending';
  static const String passportsStats = '/passports/stats';
  static String passportById(int id) => '/passports/$id';
  static String passportVerify(int id) => '/passports/$id/verify';
  static String passportImage(int id) => '/passports/$id/images';
  static String passportsByBooking(int bookingId) =>
      '/passports/booking/$bookingId';

  // Family Proof
  static const String familyProof = '/family-proof';
  static const String familyProofPending = '/family-proof/pending';
  static const String familyProofStats = '/family-proof/stats';
  static String familyProofById(int id) => '/family-proof/$id';
  static String familyProofVerify(int id) => '/family-proof/$id/verify';
  static String familyProofByBooking(int bookingId) =>
      '/family-proof/booking/$bookingId';
  static String familyProofLink(int docId, int participantId) =>
      '/family-proof/$docId/link/$participantId';

  // Embassy
  static const String embassy = '/embassy';
  static const String embassyStats = '/embassy/stats';
  static const String embassyUploadExcel = '/embassy/upload-excel';
  static String embassyById(int id) => '/embassy/$id';
  static String embassyByBooking(int bookingId) =>
      '/embassy/booking/$bookingId';
  static String embassyResultUpdate(int resultId) =>
      '/embassy/results/$resultId';

  // ✨ جديد: Payments
  static String paymentsByBooking(int bookingId) =>
      '/payments/bookings/$bookingId';

  // Packages
  static const String packages = '/packages';
  static String packageById(int id) => '/packages/$id';
  static String packageHotel(int packageId, int hotelId) =>
      '/packages/$packageId/hotels/$hotelId';

  // Hotels
  static const String hotels = '/hotels';
  static String hotelById(int id) => '/hotels/$id';
  static String hotelImage(int id) => '/hotels/$id/images';
  static String hotelImageById(int hotelId, int imageId) =>
      '/hotels/$hotelId/images/$imageId';
}