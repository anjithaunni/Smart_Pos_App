 import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product_model.dart';
import '../models/bill_model.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final Box _productsBox = Hive.box('productsBox');
  final Box _billsBox = Hive.box('billsBox');
  final Map<String, CartItem> _cart = {};

  double get _subtotal =>
      _cart.values.fold(0.0, (sum, item) => sum + item.total);

  double get _gst => _subtotal * 0.05; // 5% GST
  double get _grandTotal => _subtotal + _gst;

  void _addToCart(Product product) {
    if (product.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Out of stock!')),
      );
      return;
    }

    setState(() {
      if (_cart.containsKey(product.id)) {
        if (_cart[product.id]!.quantity < product.stock) {
          _cart[product.id]!.quantity++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Only ${product.stock} left in stock')),
          );
        }
      } else {
        _cart[product.id] = CartItem(
          productId: product.id,
          name: product.name,
          price: product.price,
        );
      }
    });
  }

  void _completeSale() {
    if (_cart.isEmpty) return;

    // 1. Deduct stock from productsBox
    for (final cartItem in _cart.values) {
      final raw = _productsBox.get(cartItem.productId);
      if (raw != null) {
        final product = Product.fromMap(Map<dynamic, dynamic>.from(raw));
        final updatedProduct = Product(
          id: product.id,
          name: product.name,
          price: product.price,
          stock: (product.stock - cartItem.quantity).clamp(0, 999999),
        );
        _productsBox.put(product.id, updatedProduct.toMap());
      }
    }

    // 2. Save Bill to billsBox
    final billId = 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final bill = Bill(
      id: billId,
      date: DateTime.now().toString().substring(0, 16),
      items: _cart.values.toList(),
      subtotal: _subtotal,
      gst: _gst,
      grandTotal: _grandTotal,
    );
    _billsBox.put(billId, bill.toMap());

    // 3. Clear cart & confirm
    setState(() => _cart.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bill $billId saved! Stock updated.'),
        backgroundColor: Colors.teal,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final products = _productsBox.values
        .map((e) => Product.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Create New Bill')),
      body: Column(
        children: [
          // Top: Tap items to add to bill
          Padding(
            padding: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Tap item to add:',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return GestureDetector(
                  onTap: () => _addToCart(p),
                  child: Card(
                    color: p.stock > 0 ? Colors.teal.shade50 : Colors.grey.shade200,
 child: Container(
                      width: 130,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('₹${p.price.toStringAsFixed(0)}'),
                          Text('Stock: ${p.stock}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: p.stock > 0 ? Colors.teal : Colors.red)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),

          // Middle: Current Cart Items
          Expanded(
            child: _cart.isEmpty
                ? const Center(child: Text('Cart is empty. Tap items above.'))
                : ListView(
                    children: _cart.values.map((item) {
                      return ListTile(
                        title: Text(item.name),
                        subtitle: Text('₹${item.price} x ${item.quantity}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                setState(() {
                                  if (item.quantity > 1) {
                                    item.quantity--;
                                  } else {
                                    _cart.remove(item.productId);
                                  }
                                });
                              },
                            ),
                            Text('${item.quantity}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                final raw = _productsBox.get(item.productId);
                                final prod = Product.fromMap(
                                    Map<dynamic, dynamic>.from(raw));
                                _addToCart(prod);
                              },
                            ),
                            Text('₹${item.total.toStringAsFixed(0)}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          // Bottom: Totals & Complete Sale Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal:'),
                    Text('₹${_subtotal.toStringAsFixed(2)}'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
 const Text('GST (5%):'),
                    Text('₹${_gst.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('₹${_grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _cart.isEmpty ? null : _completeSale,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Complete Sale & Update Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}