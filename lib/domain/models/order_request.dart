class OrderRequest {
  const OrderRequest({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.sellerName,
    required this.buyerName,
    required this.buyerPhone,
    required this.deliveryAddress,
    required this.price,
    required this.createdAt,
    this.status = OrderRequestStatus.waiting,
  });

  final String id;
  final String listingId;
  final String listingTitle;
  final String sellerName;
  final String buyerName;
  final String buyerPhone;
  final String deliveryAddress;
  final String price;
  final DateTime createdAt;
  final OrderRequestStatus status;

  OrderRequest copyWith({OrderRequestStatus? status}) {
    return OrderRequest(
      id: id,
      listingId: listingId,
      listingTitle: listingTitle,
      sellerName: sellerName,
      buyerName: buyerName,
      buyerPhone: buyerPhone,
      deliveryAddress: deliveryAddress,
      price: price,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  factory OrderRequest.fromJson(Map<String, dynamic> json) {
    return OrderRequest(
      id: _requiredString(json, 'id'),
      listingId: _requiredString(json, 'listingId'),
      listingTitle: _requiredString(json, 'listingTitle'),
      sellerName: _requiredString(json, 'sellerName'),
      buyerName: _requiredString(json, 'buyerName'),
      buyerPhone: _requiredString(json, 'buyerPhone'),
      deliveryAddress: _requiredString(json, 'deliveryAddress'),
      price: _requiredString(json, 'price'),
      createdAt: DateTime.parse(_requiredString(json, 'createdAt')),
      status: OrderRequestStatus.values.byName(_requiredString(json, 'status')),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'listingId': listingId,
    'listingTitle': listingTitle,
    'sellerName': sellerName,
    'buyerName': buyerName,
    'buyerPhone': buyerPhone,
    'deliveryAddress': deliveryAddress,
    'price': price,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };
}

enum OrderRequestStatus { waiting, cancelled }

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}
