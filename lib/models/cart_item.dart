import 'product_model.dart';

// Satu baris di keranjang: produknya + berapa banyak
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  // harga satuan x jumlah
  double get subtotal => product.price * quantity;
}
