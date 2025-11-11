import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/payment_screen.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _kGold = Color(0xFFD4AF37);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}
class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart', style: GoogleFonts.playfairDisplay(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: cart.items.isEmpty
                  ? Center(
                      key: const ValueKey('empty'),
                      child: Text('Your cart is empty.', style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700])),
                    )
                  : ListView.separated(
                      key: const ValueKey('list'),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemCount: cart.items.length,
                      itemBuilder: (context, index) {
                        final cartItem = cart.items[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Colors.grey[200],
                                  child: Text(cartItem.name.isNotEmpty ? cartItem.name[0] : '?', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cartItem.name, style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 6),
                                      Text('₱${cartItem.price.toStringAsFixed(2)}', style: GoogleFonts.poppins(color: _kGold, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),

                                // Quantity controls
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                                      onPressed: () => cart.decreaseQuantity(cartItem.id),
                                    ),
                                    Text('${cartItem.quantity}', style: GoogleFonts.poppins(fontSize: 16)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: _kGold),
                                      onPressed: () => cart.addItem(cartItem.id, cartItem.name, cartItem.price),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('₱${(cartItem.price * cartItem.quantity).toStringAsFixed(2)}', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                          onPressed: () => cart.removeItem(cartItem.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),

          // Summary Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: GoogleFonts.poppins(fontSize: 16)),
                        Text('₱${cart.subtotal.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('VAT (12%)', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
                        Text('₱${cart.vat.toStringAsFixed(2)}', style: GoogleFonts.poppins(color: Colors.grey[800])),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700)),
                        Text('₱${cart.totalPriceWithVat.toStringAsFixed(2)}', style: GoogleFonts.playfairDisplay(fontSize: 20, color: _kGold, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: _kGold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: cart.items.isEmpty
                  ? null
                  : () {
                      // Navigate to payment screen; PaymentScreen will call
                      // placeOrder() after successful payment processing.
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const PaymentScreen()));
                    },
              child: Text('Proceed to Payment', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
          
  }
}