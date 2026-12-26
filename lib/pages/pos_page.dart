import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';
import 'scanner_page.dart';

class POSPage extends StatefulWidget {
  const POSPage({super.key});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  final List<CartItem> cart = [];
  final currency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // total = jumlah semua subtotal, bukan lagi jumlah harga per baris
  double get totalTransaction =>
      cart.fold<double>(0, (sum, item) => sum + item.subtotal);

  Future<void> _openScanner() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );
    if (code != null && mounted) _processCode(code);
  }

  void _processCode(String code) {
    final product = storeProducts.where((p) => p.code == code).firstOrNull;

    if (product == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Produk Tidak Dikenal'),
          content: Text("Kode barang '$code' tidak ada di database."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    // cek dulu apakah produk ini sudah ada di keranjang
    final index = cart.indexWhere((item) => item.product.code == product.code);
    setState(() {
      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(product: product));
      }
    });

    _showMessage('Berhasil menambah: ${product.name}');
  }

  Future<void> _payNow() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Text(
            'Total belanja ${currency.format(totalTransaction)}. Proses pembayaran?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );

    // klik di luar dialog menghasilkan null, jadi dianggap batal
    if (confirmed == true && mounted) {
      setState(cart.clear);
      _showMessage('Transaksi Berhasil!');
    }
  }

  void _removeItem(CartItem item) {
    final name = item.product.name;
    setState(() => cart.removeWhere((c) => c.product.code == item.product.code));
    _showMessage('$name dihapus dari keranjang');
  }

  void _showMessage(String text) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar(); // supaya pesan lama tidak menumpuk
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KasirKita'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan keranjang',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(cart.clear),
          ),
        ],
      ),
      body: Column(
        children: [
          // Total harga
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: colors.primary,
            child: Column(
              children: [
                Text('Total Transaksi',
                    style: TextStyle(color: colors.onPrimary)),
                Text(
                  currency.format(totalTransaction),
                  style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // Daftar keranjang
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('Keranjang kosong. Scan produk!'))
                : ListView.builder(
                    // ruang bawah supaya baris terakhir tidak ketutup FAB
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Dismissible(
                        // kode produk unik per baris, jadi aman dipakai sebagai key
                        key: ValueKey(item.product.code),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _removeItem(item),
                        child: ListTile(
                          leading: const Icon(Icons.shopping_bag),
                          title: Text('${item.quantity}x ${item.product.name}'),
                          subtitle: Text(item.product.code),
                          trailing: Text(currency.format(item.subtotal)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // FAB otomatis diletakkan di atas bottomNavigationBar, jadi tidak bertabrakan
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: cart.isEmpty ? null : _payNow,
              child: const Text('Bayar Sekarang',
                  style: TextStyle(fontSize: 18)),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan Produk'),
      ),
    );
  }
}
