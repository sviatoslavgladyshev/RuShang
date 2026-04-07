class OfferModel {
  final String id;
  final String image;
  final String? title;
  final int? discountPercent;
  final String? style; // 'style1', 'style2', 'style3', 'style4'
  final bool isActive;
  final int order;

  OfferModel({
    required this.id,
    required this.image,
    this.title,
    this.discountPercent,
    this.style,
    this.isActive = true,
    this.order = 0,
  });

  factory OfferModel.fromMap(Map<String, dynamic> map, String id) {
    return OfferModel(
      id: id,
      image: map['image'] as String,
      title: map['title'] as String?,
      discountPercent: map['discountPercent'] as int?,
      style: map['style'] as String?,
      isActive: map['isActive'] as bool? ?? true,
      order: map['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'title': title,
      'discountPercent': discountPercent,
      'style': style,
      'isActive': isActive,
      'order': order,
    };
  }
}

