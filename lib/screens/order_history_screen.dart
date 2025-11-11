import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/widgets/order_card.dart';
import 'package:ecommerce_app/screens/order_detail_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. Get the current user
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      // 3. Check if the user is logged in
      body: user == null
          ? const Center(
              child: Text('Please log in to see your orders.'),
            )
          // 4. If logged in, show the StreamBuilder
      : StreamBuilder<QuerySnapshot>(

        // 5. --- THIS IS THE CRITICAL NEW QUERY ---
        // Note: Firestore requires a composite index when you combine
        // an equality filter on one field (userId) with an explicit
        // orderBy on another field (createdAt). If you see a runtime
        // error that says "query requires an index", create the
        // composite index in the Firebase Console for collection
        // 'orders' with fields: [ userId (ASC), createdAt (DESC) ]
        //
        // You can also add the index to the local project by creating
        // a 'firestore.indexes.json' file and deploying via:
        //   firebase deploy --only firestore:indexes
        // (This repository already references 'firestore.indexes.json' in firebase.json.)
        stream: FirebaseFirestore.instance
          .collection('orders')
          // 6. Filter the 'orders' collection
          .where('userId', isEqualTo: user.uid)
          // 7. Sort by date, newest first
          .orderBy('createdAt', descending: true)
          .snapshots(),
              
              builder: (context, snapshot) {
                // 8. Handle loading state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                // 9. Handle error state
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                // 10. Handle no data (no orders)
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('You have not placed any orders yet.'),
                  );
                }

                // 11. We have data! Get the list of order documents
                final orderDocs = snapshot.data!.docs;

                // 12. Use ListView.builder to show the list
                return ListView.builder(
                  itemCount: orderDocs.length,
                  itemBuilder: (context, index) {
                    // 13. Get the data for a single order
                    final orderData = orderDocs[index].data() as Map<String, dynamic>;
                    final orderId = orderDocs[index].id;
                    
                    // 14. Return our custom OrderCard widget wrapped in GestureDetector
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OrderDetailScreen(orderId: orderId),
                          ),
                        );
                      },
                      child: OrderCard(orderData: orderData),
                    );
                  },
                );
              },
            ),
    );
  }
}