import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/screens/order_detail_screen.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            icon: const Icon(Icons.done_all, color: Color(0xFFD4AF37)),
            onPressed: () async {
              if (user == null) return;
              final snap = await _firestore.collection('notifications').where('userId', isEqualTo: user!.uid).where('isRead', isEqualTo: false).get();
              if (snap.docs.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No unread notifications')));
                return;
              }

              final batch = _firestore.batch();
              for (var d in snap.docs) {
                batch.update(d.reference, {'isRead': true});
              }
              await batch.commit();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications marked read')));
            },
          ),
        ],
      ),
    body: user == null
      ? const Center(child: Text('Please log in to view notifications'))
      : StreamBuilder<QuerySnapshot>(
              // Use equality-only query to avoid requiring a composite index.
              // We'll sort the results client-side by createdAt. If you prefer
              // server-side sorting, create the composite index using the URL
              // shown in the Firestore error message.
              stream: _firestore.collection('notifications').where('userId', isEqualTo: user!.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  final err = snapshot.error.toString();
                  // If Firestore complains about a missing index, surface the
                  // index creation URL so the developer can click it in logs.
                  final match = RegExp(r'https:\/\/[^\s]+').firstMatch(err);
                  final indexUrl = match?.group(0);

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          if (indexUrl != null) ...[
                            const Text('This query requires a Firestore index. Open the link below to create it:'),
                            const SizedBox(height: 8),
                            SelectableText(indexUrl, style: const TextStyle(color: Colors.blue)),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.copy),
                              label: const Text('Copy Index URL'),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: indexUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Index URL copied to clipboard')),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No notifications yet'));
                }

                // Copy list and sort on client by createdAt (newest first)
                final docs = snapshot.data!.docs.toList();
                docs.sort((a, b) {
                  final ta = a.data() is Map ? (a.data() as Map)['createdAt'] as Timestamp? : null;
                  final tb = b.data() is Map ? (b.data() as Map)['createdAt'] as Timestamp? : null;
                  final da = ta?.toDate();
                  final db = tb?.toDate();
                  if (da == null && db == null) return 0;
                  if (da == null) return 1;
                  if (db == null) return -1;
                  return db.compareTo(da);
                });


                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final timestamp = data['createdAt'] as Timestamp?;
                    final date = timestamp?.toDate();
                    final formattedDate = date != null ? DateFormat('MMM d, y • h:mm a').format(date) : '';
                    final wasUnread = data['isRead'] == false;

                    // Responsive card height (slightly taller on larger displays)
                    final screenWidth = MediaQuery.of(context).size.width;
                    final cardVerticalPadding = screenWidth > 600 ? 18.0 : 14.0;

                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: wasUnread ? 6 : 2,
                      color: wasUnread ? Colors.white : const Color(0xFFF8F4F0),
                      margin: EdgeInsets.zero,
                      shadowColor: Colors.black.withOpacity(0.25),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          try {
                            // Mark this notification as read (single doc update)
                            await doc.reference.update({'isRead': true});
                            if (!mounted) return;

                            // Prefer the new payload schema: targetType + targetId
                            final String? targetType = (data['targetType'] as String?)?.toLowerCase();
                            final String? targetId = data['targetId'] as String?;

                            if (targetType != null && targetId != null && targetId.isNotEmpty) {
                              if (targetType == 'product') {
                                final prodSnap = await _firestore.collection('products').doc(targetId).get();
                                if (!mounted) return;
                                if (prodSnap.exists) {
                                  final productData = prodSnap.data() as Map<String, dynamic>;
                                  Navigator.of(context).push(MaterialPageRoute(builder: (c) => ProductDetailScreen(productData: productData, productId: targetId)));
                                  return;
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product not found')));
                                  return;
                                }
                              }

                              if (targetType == 'order') {
                                Navigator.of(context).push(MaterialPageRoute(builder: (c) => OrderDetailScreen(orderId: targetId)));
                                return;
                              }

                              if (targetType == 'chat') {
                                Navigator.of(context).push(MaterialPageRoute(builder: (c) => ChatScreen(chatRoomId: targetId, userName: data['title'] as String?)));
                                return;
                              }
                            }

                            // Backwards-compatibility: fall back to legacy fields
                            if (data.containsKey('productId') && (data['productId'] as String).isNotEmpty) {
                              final productId = data['productId'] as String;
                              final prodSnap = await _firestore.collection('products').doc(productId).get();
                              if (!mounted) return;
                              if (prodSnap.exists) {
                                final productData = prodSnap.data() as Map<String, dynamic>;
                                Navigator.of(context).push(MaterialPageRoute(builder: (c) => ProductDetailScreen(productData: productData, productId: productId)));
                                return;
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product not found')));
                                return;
                              }
                            }

                            if (data.containsKey('orderId') && (data['orderId'] as String).isNotEmpty) {
                              final orderId = data['orderId'] as String;
                              Navigator.of(context).push(MaterialPageRoute(builder: (c) => OrderDetailScreen(orderId: orderId)));
                              return;
                            }

                            if (data.containsKey('chatRoomId') && (data['chatRoomId'] as String).isNotEmpty) {
                              final chatRoomId = data['chatRoomId'] as String;
                              Navigator.of(context).push(MaterialPageRoute(builder: (c) => ChatScreen(chatRoomId: chatRoomId, userName: data['title'] as String?)));
                              return;
                            }

                            if (data.containsKey('route') && (data['route'] as String).isNotEmpty) {
                              final routeName = data['route'] as String;
                              Navigator.of(context).pushNamed(routeName);
                              return;
                            }

                            // Fallback: simple details dialog
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(data['title'] as String? ?? 'Notification'),
                                content: Text(data['body'] as String? ?? ''),
                                actions: [
                                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
                                ],
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Navigation error: $e')));
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: cardVerticalPadding),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Icon + unread badge
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: const Color(0xFFD4AF37),
                                    child: const Icon(Icons.notifications, color: Colors.white, size: 20),
                                  ),
                                  if (wasUnread)
                                    Positioned(
                                      right: -2,
                                      top: -2,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.redAccent,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(width: 14),

                              // Title and body
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['title'] as String? ?? 'No title',
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize: 16,
                                        fontWeight: wasUnread ? FontWeight.w700 : FontWeight.w600,
                                        color: const Color(0xFF0B0B0B),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      data['body'] as String? ?? '',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.grey[800],
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 12),

                              // Timestamp
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formattedDate,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (wasUnread && MediaQuery.of(context).size.width > 520) ...[
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD4AF37),
                                        foregroundColor: Colors.black,
                                        elevation: 2,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      onPressed: () async {
                                        try {
                                          await doc.reference.update({'isRead': true});
                                          setState(() {});
                                        } catch (e) {
                                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to mark read: $e')));
                                        }
                                      },
                                      child: Text('Mark', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}