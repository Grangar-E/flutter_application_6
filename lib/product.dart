class Product {
  final String title, category, description, image;
  final num price, rating;

  Product.fromJson(Map<String, dynamic> json)
    : title = json['title'],
      category = json['category'],
      description = json['description'],
      image = json['thumbnail'],
      price = json['price'],
      rating = json['rating'];

  String get priceText {
    return '\$${price.toStringAsFixed(2)}';
  }
}
