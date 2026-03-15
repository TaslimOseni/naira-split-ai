class BillItem {
  final String id;
  String name;
  double price;
  List<String> assignedPersonIds;

  BillItem({
    required this.id,
    required this.name,
    required this.price,
    required this.assignedPersonIds,
  });

  BillItem copyWith({
    String? name,
    double? price,
    List<String>? assignedPersonIds,
  }) {
    return BillItem(
      id: this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      assignedPersonIds: assignedPersonIds ?? this.assignedPersonIds,
    );
  }
}
