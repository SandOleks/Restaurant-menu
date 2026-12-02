class ItemModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final String image;

  const ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.image = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'image': image,
  };

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String? ?? '',
    );
  }
}