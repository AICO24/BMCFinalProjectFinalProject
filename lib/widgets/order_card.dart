import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate = timestamp != null ? DateFormat('MMM d, y • h:mm a').format(timestamp.toDate()) : 'Date not available';

    final status = (orderData['status'] ?? 'Pending').toString();
    final total = (orderData['totalPrice'] as num?)?.toDouble() ?? 0.0;

    Color statusColor;
    switch (status.toLowerCase()) {
      case 'delivered':
        statusColor = Colors.green;
        break;
      case 'shipped':
        statusColor = Colors.orange;
        break;
      case 'pending':
      default:
        statusColor = Colors.deepPurple;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Order summary column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Items: ${orderData['itemCount']}', style: GoogleFonts.poppins(color: Colors.grey[700])),
                  const SizedBox(height: 8),
                  Text('₱${total.toStringAsFixed(2)}', style: GoogleFonts.playfairDisplay(fontSize: 16, color: const Color(0xFFD4AF37), fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            // Status and date
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status, style: GoogleFonts.poppins(color: statusColor, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 8),
                Text(formattedDate, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}