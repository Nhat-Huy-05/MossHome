/// Đánh giá của khách hàng từ trường `reviews` của DummyJSON.
class ProductReview {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
    this.reviewerEmail = '',
  });

  final int rating;
  final String comment;
  final String date;
  final String reviewerName;
  final String reviewerEmail;

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      rating: (json['rating'] as num?)?.round() ?? 5,
      comment: json['comment'] as String? ?? '',
      date: json['date'] as String? ?? '',
      reviewerName: json['reviewerName'] as String? ?? 'Khách hàng',
      reviewerEmail: json['reviewerEmail'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'date': date,
    'reviewerName': reviewerName,
    'reviewerEmail': reviewerEmail,
  };
}

/// Model sản phẩm Nhà cửa & Đời sống mapping đầy đủ từ DummyJSON API.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    this.category = '',
    this.brand = '',
    this.stock = 0,
    this.warrantyInformation = '',
    this.shippingInformation = '',
    this.availabilityStatus = '',
    this.returnPolicy = '',
    this.reviews = const [],
  });

  final int id;
  final String title;
  final String description;
  final String thumbnail;
  final List<String> images;
  final double price;
  final double discountPercentage;
  final double rating;
  final String category;
  final String brand;
  final int stock;
  final String warrantyInformation;
  final String shippingInformation;
  final String availabilityStatus;
  final String returnPolicy;
  final List<ProductReview> reviews;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'];
    return Product(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : const [],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      warrantyInformation: json['warrantyInformation'] as String? ?? '',
      shippingInformation: json['shippingInformation'] as String? ?? '',
      availabilityStatus: json['availabilityStatus'] as String? ?? '',
      returnPolicy: json['returnPolicy'] as String? ?? '',
      reviews: rawReviews is List
          ? rawReviews
                .whereType<Map<String, dynamic>>()
                .map(ProductReview.fromJson)
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'thumbnail': thumbnail,
    'images': images,
    'price': price,
    'discountPercentage': discountPercentage,
    'rating': rating,
    'category': category,
    'brand': brand,
    'stock': stock,
    'warrantyInformation': warrantyInformation,
    'shippingInformation': shippingInformation,
    'availabilityStatus': availabilityStatus,
    'returnPolicy': returnPolicy,
    'reviews': reviews.map((r) => r.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Tỷ giá quy đổi USD -> VNĐ dùng để hiển thị giá từ DummyJSON.
const int usdToVndRate = 25000;

/// Quy đổi giá USD từ DummyJSON sang tiền Việt (làm tròn đến hàng nghìn, vd: 200.000 ₫).
String formatPrice(num usd) {
  final vnd = ((usd * usdToVndRate) / 1000).round() * 1000;
  final digits = vnd.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return vnd < 0 ? '-$buffer ₫' : '$buffer ₫';
}

/// Danh mục chủ đề Nhà cửa & Đời sống (Home & Living) trên DummyJSON.
const Map<String, String> homeCategoryLabels = {
  'Tất cả': 'Tất cả',
  'furniture': 'Nội thất',
  'home-decoration': 'Trang trí',
  'kitchen-accessories': 'Gia dụng bếp',
};

const List<String> categories = [
  'Tất cả',
  'furniture',
  'home-decoration',
  'kitchen-accessories',
];

String categoryLabel(String slug) => homeCategoryLabels[slug] ?? slug;

/// Dữ liệu dự phòng khi thiết bị mất mạng.
const List<Product> sampleProducts = [
  Product(
    id: 11,
    title: 'Annibale Colombo Bed',
    price: 1899.99,
    category: 'furniture',
    brand: 'Annibale Colombo',
    stock: 88,
    warrantyInformation: '1 year warranty',
    shippingInformation: 'Ships in 1 month',
    availabilityStatus: 'In Stock',
    description:
        'The Annibale Colombo Bed is a luxurious and elegant bed frame, crafted with high-quality materials for a comfortable and stylish bedroom.',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/1.webp',
    ],
    discountPercentage: 8.57,
    rating: 4.77,
    reviews: [
      ProductReview(
        rating: 4,
        comment: 'Highly impressed!',
        date: '2025-04-30T09:41:02.053Z',
        reviewerName: 'Vivian Carter',
      ),
    ],
  ),
  Product(
    id: 43,
    title: 'Decoration Swing',
    price: 59.99,
    category: 'home-decoration',
    stock: 47,
    warrantyInformation: '1 week warranty',
    shippingInformation: 'Ships in 1 week',
    availabilityStatus: 'In Stock',
    description:
        'The Decoration Swing is a charming addition to your home decor. Crafted with intricate details, it adds a touch of elegance to any room.',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/1.webp',
    ],
    discountPercentage: 10.41,
    rating: 3.16,
  ),
  Product(
    id: 48,
    title: 'Bamboo Spatula',
    price: 7.99,
    category: 'kitchen-accessories',
    stock: 37,
    warrantyInformation: '1 month warranty',
    shippingInformation: 'Ships in 1-2 business days',
    availabilityStatus: 'In Stock',
    description:
        'The Bamboo Spatula is a versatile kitchen tool made from eco-friendly bamboo. Ideal for flipping, stirring, and serving various dishes.',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/kitchen-accessories/bamboo-spatula/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/kitchen-accessories/bamboo-spatula/1.webp',
    ],
    discountPercentage: 2.84,
    rating: 3.27,
  ),
];
