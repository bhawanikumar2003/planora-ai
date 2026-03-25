enum BookingStatus { pending, confirmed, completed, cancelled }

class BookingItem {
  const BookingItem({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.organizerId,
    required this.organizerName,
    required this.serviceTitle,
    required this.eventType,
    required this.eventDate,
    required this.eventAddress,
    required this.advancePaid,
    required this.fullBudget,
    required this.notes,
    required this.createdAt,
    required this.status,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String organizerId;
  final String organizerName;
  final String serviceTitle;
  final String eventType;
  final DateTime eventDate;
  final String eventAddress;
  final double advancePaid;
  final double fullBudget;
  final String notes;
  final DateTime createdAt;
  final BookingStatus status;

  BookingItem copyWith({BookingStatus? status}) {
    return BookingItem(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      organizerId: organizerId,
      organizerName: organizerName,
      serviceTitle: serviceTitle,
      eventType: eventType,
      eventDate: eventDate,
      eventAddress: eventAddress,
      advancePaid: advancePaid,
      fullBudget: fullBudget,
      notes: notes,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  factory BookingItem.fromMap(Map<String, dynamic> map) {
    return BookingItem(
      id: (map['id'] ?? map['_id']).toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      userPhone: (map['userPhone'] ?? '').toString(),
      organizerId: (map['organizerId'] ?? '').toString(),
      organizerName: (map['organizerName'] ?? '').toString(),
      serviceTitle: (map['serviceTitle'] ?? '').toString(),
      eventType: (map['eventType'] ?? '').toString(),
      eventDate: DateTime.parse(
        (map['eventDate'] as String?) ?? map['eventDate'].toString(),
      ),
      eventAddress: (map['eventAddress'] ?? '').toString(),
      advancePaid: ((map['advancePaid'] ?? 0) as num).toDouble(),
      fullBudget: ((map['fullBudget'] ?? map['totalPrice'] ?? 0) as num)
          .toDouble(),
      notes: (map['notes'] ?? '').toString(),
      createdAt: DateTime.parse(
        (map['createdAt'] as String?) ?? map['createdAt'].toString(),
      ),
      status: BookingStatus.values.firstWhere(
        (item) =>
            item.name == (map['status'] ?? map['bookingStatus'] ?? 'pending'),
      ),
    );
  }
}
