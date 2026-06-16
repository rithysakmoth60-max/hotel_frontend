class ApiConstants {
  // 🌟 🔑 រក្សាទុក Base URL តាមទម្រង់ Wamp ដើមរបស់ប្រូ
  static const String baseUrl = 'http://127.0.0.1/hotel_backend/public/api';

  // --- 🔐 ផ្នែក Authentication Endpoints ---
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String profile =
      '$baseUrl/user'; // 👈 ត្រូវគ្នានឹង Route::get('/user') ក្នុង Laravel

  // --- 🏨 ផ្នែក Customer Core Endpoints ---
  static const String hotels = '$baseUrl/hotels';
  static const String searchHotels = '$baseUrl/hotels/search';
  static const String bookings = '$baseUrl/bookings';

  // --- ⚙️ ផ្នែក Admin Management Routing Modules ---
  static const String adminDashboard =
      '$baseUrl/admin/dashboard-stats'; // 👈 កែឱ្យត្រូវនឹង Controller ថ្មី
  static const String adminManageHotels =
      '$baseUrl/admin/manage-hotels'; // 👈 កែឱ្យត្រូវនឹង Resource Route
  static const String adminManageRooms =
      '$baseUrl/admin/manage-rooms'; // 👈 កែឱ្យត្រូវនឹង Resource Route
  static const String adminAllBookings =
      '$baseUrl/admin/bookings/all'; // 👈 កែឱ្យត្រូវនឹង Controller ថ្មី
  static const String adminCustomers = '$baseUrl/admin/customers';
}
