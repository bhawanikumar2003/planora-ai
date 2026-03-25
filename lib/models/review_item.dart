class ReviewItem {
  const ReviewItem({
    required this.userName,
    required this.rating,
    required this.comment,
  });

  final String userName;
  final int rating;
  final String comment;

  factory ReviewItem.fromMap(Map<String, dynamic> map) {
    return ReviewItem(
      userName: (map['userName'] ?? '').toString(),
      rating: (map['rating'] as num).toInt(),
      comment: (map['comment'] ?? '').toString(),
    );
  }
}
