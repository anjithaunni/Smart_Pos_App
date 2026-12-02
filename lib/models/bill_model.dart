class CartItem {
  final String productId;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'price': price,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<dynamic, dynamic> map) => CartItem(
        productId: map['productId'] ?? '',
        name: map['name'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quantity: map['quantity'] ?? 1,
      );
}

class Bill {
  final String id;
  final String date;
  final List<CartItem> items;
  final double subtotal;
  final double gst;
  final double grandTotal;

  Bill({
    required this.id,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.gst,
    required this.grandTotal,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'gst': gst,
        'grandTotal': grandTotal,
      };

  factory Bill.fromMap(Map<dynamic, dynamic> map) => Bill(
        id: map['id'] ?? '',
        date: map['date'] ?? '',
        items: (map['items'] as List? ?? [])
            .map((e) => CartItem.fromMap(Map<dynamic, dynamic>.from(e)))
            .toList(),
        subtotal: (map['subtotal'] ?? 0).toDouble(),
        gst: (map['gst'] ?? 0).toDouble(),
        grandTotal: (map['grandTotal'] ?? 0).toDouble(),
      );
}