class PartnerModel {
  final String id;
  String name;
  double sharePct;
  final bool isMe;

  PartnerModel({
    required this.id,
    required this.name,
    required this.sharePct,
    this.isMe = false,
  });

  PartnerModel copyWith({
    String? id,
    String? name,
    double? sharePct,
    bool? isMe,
  }) {
    return PartnerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sharePct: sharePct ?? this.sharePct,
      isMe: isMe ?? this.isMe,
    );
  }
}
