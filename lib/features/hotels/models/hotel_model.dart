class HotelModel {
  final int id;
  final String name;
  final String description;
  final String city;
  final String
  address; // 🌟 ជួសជុល៖ ដាក់ជា final String ឱ្យមានរបៀបរៀបរយតាមច្បាប់ Null-Safety
  final int starRating;
  final String? imageUrl; // 🌟 ថែមសម្រាប់ទទួល Link រូបភាពពី Database មកបង្ហាញ
  final List<dynamic>
  facilities; // 🌟 ថែមដើម្បីស្កែនយក Array គ្រឿងសម្រួល (WiFi, Pool...) ពី Laravel

  HotelModel({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.address, // 🌟 ជួសជុល៖ ដាក់បញ្ចូលទៅក្នុង Constructor ឱ្យបានត្រឹមត្រូវ
    required this.starRating,
    this.imageUrl,
    required this.facilities, // 🌟 ដាក់បញ្ចូលទៅក្នុង Constructor
  });

  // This magic function converts Laravel's JSON into a Dart Object cleanly
  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown Hotel',
      description: json['description'] ?? '',
      city: json['city'] ?? 'Phnom Penh',
      address:
          json['address'] ??
          'Cambodia', // 🌟 🔑 ជួសជុល៖ ទាញយកទិន្នន័យ Address ពី JSON មកប្រើប្រាស់
      // 🌟 🔑 ឆែកចាប់យកទាំង 'star_rating' របស់ Laravel និង 'starRating' ការពារកុំឱ្យ Error ទម្រង់អក្សរ
      starRating: json['star_rating'] ?? json['starRating'] ?? 5,
      imageUrl: json['image_url'] ?? json['imageUrl'],
      facilities:
          json['facilities'] ??
          [], // 🌟 🔑 ចាប់យកបញ្ជី Facilities មកទុកឱ្យ App គូរ Icon
    );
  }

  // មុខងារបំប្លែងត្រឡប់ទៅជា JSON វិញ (ករណីប្រូចង់យកទៅប្រើប្រាស់បន្តថ្ងៃក្រោយ)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'city': city,
      'address': address,
      'star_rating': starRating,
      'image_url': imageUrl,
      'facilities': facilities,
    };
  }
}
