class RoomModel {
  final int id;
  final int hotelId;
  final String roomNumber;
  final double pricePerNight;
  final int capacity;
  final String status;
  final String roomTypeName;

  RoomModel({
    required this.id,
    required this.hotelId,
    required this.roomNumber,
    required this.pricePerNight,
    required this.capacity,
    required this.status,
    required this.roomTypeName,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'],
      hotelId: json['hotel_id'],
      roomNumber: json['room_number'],
      // We parse as double just in case Laravel returns an integer or string
      pricePerNight: double.parse(json['price_per_night'].toString()),
      capacity: json['capacity'],
      status: json['status'],
      // We use the nested relation we eager-loaded in Laravel!
      roomTypeName: json['room_type']['name'] ?? 'Standard',
    );
  }
}
