import 'review_item.dart';

class ServicePackage {
  const ServicePackage({
    required this.id,
    required this.title,
    required this.fullPrice,
    required this.advancePrice,
    required this.description,
    required this.inclusions,
  });

  final String id;
  final String title;
  final double fullPrice;
  final double advancePrice;
  final String description;
  final List<String> inclusions;

  factory ServicePackage.fromMap(Map<String, dynamic> map) {
    return ServicePackage(
      id: (map['id'] ?? map['_id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      fullPrice: (map['fullPrice'] as num).toDouble(),
      advancePrice: (map['advancePrice'] as num).toDouble(),
      description: (map['description'] ?? '').toString(),
      inclusions: (map['inclusions'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class OrganizerProfile {
  const OrganizerProfile({
    required this.id,
    required this.ownerUserId,
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.state,
    required this.district,
    required this.address,
    required this.categories,
    required this.about,
    required this.services,
    required this.facilities,
    required this.gallery,
    required this.profileImage,
    required this.rating,
    required this.completedEvents,
    required this.isVerified,
    required this.uniqueCode,
    this.reviews = const [],
  });

  final String id;
  final String ownerUserId;
  final String businessName;
  final String ownerName;
  final String phone;
  final String email;
  final String state;
  final String district;
  final String address;
  final List<String> categories;
  final String about;
  final List<ServicePackage> services;
  final List<String> facilities;
  final List<String> gallery;
  final String profileImage;
  final double rating;
  final int completedEvents;
  final bool isVerified;
  final String uniqueCode;
  final List<ReviewItem> reviews;

  OrganizerProfile copyWith({
    String? businessName,
    String? ownerName,
    String? phone,
    String? email,
    String? state,
    String? district,
    String? address,
    List<String>? categories,
    String? about,
    List<ServicePackage>? services,
    List<String>? facilities,
    List<String>? gallery,
    String? profileImage,
    double? rating,
    int? completedEvents,
    bool? isVerified,
    List<ReviewItem>? reviews,
  }) {
    return OrganizerProfile(
      id: id,
      ownerUserId: ownerUserId,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      state: state ?? this.state,
      district: district ?? this.district,
      address: address ?? this.address,
      categories: categories ?? this.categories,
      about: about ?? this.about,
      services: services ?? this.services,
      facilities: facilities ?? this.facilities,
      gallery: gallery ?? this.gallery,
      profileImage: profileImage ?? this.profileImage,
      rating: rating ?? this.rating,
      completedEvents: completedEvents ?? this.completedEvents,
      isVerified: isVerified ?? this.isVerified,
      uniqueCode: uniqueCode,
      reviews: reviews ?? this.reviews,
    );
  }

  factory OrganizerProfile.fromMap(Map<String, dynamic> map) {
    return OrganizerProfile(
      id: (map['id'] ?? map['_id']).toString(),
      ownerUserId: (map['ownerUserId'] ?? '').toString(),
      businessName: (map['businessName'] ?? '').toString(),
      ownerName: (map['ownerName'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      district: (map['district'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      categories: (map['categories'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      about: (map['about'] ?? '').toString(),
      services: (map['services'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                ServicePackage.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      facilities: (map['facilities'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      gallery: (map['gallery'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      profileImage: (map['profileImage'] ?? '').toString(),
      rating: ((map['rating'] ?? 0) as num).toDouble(),
      completedEvents: ((map['completedEvents'] ?? 0) as num).toInt(),
      isVerified: (map['isVerified'] ?? false) as bool,
      uniqueCode: (map['uniqueCode'] ?? '').toString(),
      reviews: (map['reviews'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                ReviewItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}
