class BookingHistoryModel {
  final int id;
  final String hotelName;
  final String checkInDate;
  final String checkOutDate;
  final String status;
  final double totalAmount;

  BookingHistoryModel({
    required this.id,
    required this.hotelName,
    required this.checkInDate,
    required this.checkOutDate,
    required this.status,
    required this.totalAmount,
  });

  factory BookingHistoryModel.fromJson(Map<String, dynamic> json) {
    return BookingHistoryModel(
      id: json['id'],
      // Laravel eager-loads the hotel relationship, so we grab the name from it!
      hotelName: json['hotel']['name'] ?? 'Unknown Hotel',
      checkInDate: json['check_in_date'],
      checkOutDate: json['check_out_date'],
      status: json['status'],
      totalAmount: double.parse(json['total_amount'].toString()),
    );
  }
}
