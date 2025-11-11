import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/screens/notifications_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedCategoryIndex = 0;
  final PageController _carouselController = PageController(viewportFraction: 0.85);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _pendingSearch = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    _carouselController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
  final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'] ?? 'user';
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching user role: $e');
    }
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : const Color(0xFF0B0B0B),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        selected: isSelected,
        onSelected: (bool selected) {
          setState(() {
            if (!selected) {
              // If user unselects a chip, revert to 'All'
              _selectedCategoryIndex = 0;
              return;
            }

            if (label == 'All') {
              _selectedCategoryIndex = 0;
            } else if (label == 'Necklaces') {
              _selectedCategoryIndex = 1;
            } else if (label == 'Rings') {
              _selectedCategoryIndex = 2;
            } else if (label == 'Earrings') {
              _selectedCategoryIndex = 3;
            } else if (label == 'Watches') {
              _selectedCategoryIndex = 4;
            } else if (label == 'Bracelets') {
              _selectedCategoryIndex = 5;
            }
          });
        },
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFD4AF37),
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? const Color(0xFFD4AF37) : Colors.grey.shade300,
          width: 1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  String _categoryForIndex(int index) {
    switch (index) {
      case 1:
        return 'Necklaces';
      case 2:
        return 'Rings';
      case 3:
        return 'Earrings';
      case 4:
        return 'Watches';
      case 5:
        return 'Bracelets';
      default:
        return 'All';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      drawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top row of compact icon buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Consumer<CartProvider>(
                      builder: (context, cart, child) => IconButton(
                        tooltip: 'Cart',
                        icon: Stack(
                          children: [
                            const Icon(Icons.shopping_cart_outlined, color: Color(0xFFD4AF37), size: 28),
                            if (cart.itemCount > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
                                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: Text(cart.itemCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                                ),
                              ),
                          ],
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CartScreen()));
                        },
                      ),
                    ),

                    IconButton(
                      tooltip: 'Orders',
                      icon: const Icon(Icons.receipt_long, color: Color(0xFFD4AF37), size: 28),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderHistoryScreen()));
                      },
                    ),

                    IconButton(
                      tooltip: 'Notifications',
                      icon: const Icon(Icons.notifications_none, color: Color(0xFFD4AF37), size: 28),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                      },
                    ),

                    if (_userRole == 'admin')
                      IconButton(
                        tooltip: 'Admin',
                        icon: const Icon(Icons.admin_panel_settings, color: Color(0xFFD4AF37), size: 28),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminPanelScreen()));
                        },
                      ),

                    IconButton(
                      tooltip: 'Profile',
                      icon: const Icon(Icons.person_outline, color: Color(0xFFD4AF37), size: 28),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ProfileScreen()));
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(),
                // Additional drawer content if desired (links, settings, logout)
                const SizedBox(height: 8),
                // Keep the rest of the drawer flexible
                Expanded(child: Container()),
              ],
            ),
          ),
        ),
      ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AppBar(
          backgroundColor: const Color(0xFFFDFCFB),
          elevation: 2,
          centerTitle: false,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF0B0B0B)),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          title: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.transparent,
              backgroundImage: const AssetImage('assets/images/logo_app.png'),
            ),
          ),
          actions: [],
        ),
      ),
      floatingActionButton: _userRole == 'user'
          ? StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('chats').doc(_currentUser?.uid).snapshots(),
              builder: (context, snapshot) {
                int unreadCount = 0;
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  if (data != null) unreadCount = data['unreadByUserCount'] ?? 0;
                }

                return FloatingActionButton.extended(
                  icon: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      const Icon(Icons.support_agent),
                      if (unreadCount > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                          ),
                        ),
                    ],
                  ),
                  label: const Text('Contact Admin'),
                  onPressed: () {
                    if (_currentUser == null) return;
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ChatScreen(chatRoomId: _currentUser.uid)));
                  },
                );
              },
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No products found'));

          final products = snapshot.data!.docs;

          // Apply client-side filtering (search + category). We fetch all products
          // from Firestore and filter in-memory so the UI updates live as the
          // user types or toggles categories. Assumption: each product document
          // has a 'name' and a 'category' field (both strings).
          List<QueryDocumentSnapshot> filteredProducts = products.where((doc) {
            final data = doc.data() as Map<String, dynamic>?;
            if (data == null) return false;

            // Category filter
            if (_selectedCategoryIndex != 0) {
              final selectedCategory = _categoryForIndex(_selectedCategoryIndex);
              final prodCategory = (data['category'] ?? '').toString().toLowerCase();
              if (prodCategory != selectedCategory.toLowerCase()) return false;
            }

            // Search filter (live, case-insensitive on name and description)
            if (_searchQuery.isNotEmpty) {
              final name = (data['name'] ?? '').toString().toLowerCase();
              final desc = (data['description'] ?? '').toString().toLowerCase();
              final q = _searchQuery.toLowerCase();
              return name.contains(q) || desc.contains(q);
            }

            return true;
          }).toList();

          if (filteredProducts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchQuery.isNotEmpty)
                      Text(
                        'No products found matching "${_searchQuery}"',
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700]),
                        textAlign: TextAlign.center,
                      )
                    else
                      Text(
                        'No products found in ${_categoryForIndex(_selectedCategoryIndex)}',
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700]),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 16),
                    if (_searchQuery.isNotEmpty)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Clear Search'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                      )
                    else if (_selectedCategoryIndex != 0)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('View All Products'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedCategoryIndex = 0;
                          });
                        },
                      ),
                  ],
                ),
              ),
            );
          }

          return LayoutBuilder(builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;

            return CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: 12),
                  child: SafeArea(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search luxury pieces...',
                          hintStyle: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                          prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 1)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                        ),
                        textInputAction: TextInputAction.search,
                        onChanged: (value) {
                          // Debounce live search so typing remains smooth. We keep
                          // a pending value updated immediately but only apply it
                          // to `_searchQuery` after the user pauses typing (300ms).
                          _pendingSearch = value;
                          _searchDebounce?.cancel();
                          _searchDebounce = Timer(const Duration(milliseconds: 300), () {
                            setState(() {
                              _searchQuery = _pendingSearch;
                            });
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: ListView(padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04), scrollDirection: Axis.horizontal, children: [
                    _buildCategoryChip('All', _selectedCategoryIndex == 0),
                    _buildCategoryChip('Necklaces', _selectedCategoryIndex == 1),
                    _buildCategoryChip('Rings', _selectedCategoryIndex == 2),
                    _buildCategoryChip('Earrings', _selectedCategoryIndex == 3),
                    _buildCategoryChip('Watches', _selectedCategoryIndex == 4),
                    _buildCategoryChip('Bracelets', _selectedCategoryIndex == 5),
                  ]),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: screenWidth * 0.6,
                  child: PageView.builder(
                    controller: _carouselController,
                    itemCount: filteredProducts.length >= 3 ? 3 : filteredProducts.length,
                    itemBuilder: (context, index) {
                      final productData = filteredProducts[index].data() as Map<String, dynamic>;
                      final productId = filteredProducts[index].id;
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProductDetailScreen(productData: productData, productId: productId))),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), image: DecorationImage(image: NetworkImage(productData['imageUrl']), fit: BoxFit.cover)),
                          child: Container(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.7)])),
                            padding: const EdgeInsets.all(16),
                            child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(productData['name'], style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text('\$${productData['price']}', style: GoogleFonts.poppins(color: const Color(0xFFD4AF37), fontSize: 18, fontWeight: FontWeight.w500)),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text('Latest Collections', style: GoogleFonts.playfairDisplay(color: const Color(0xFF0B0B0B), fontSize: 24, fontWeight: FontWeight.bold))),
              ),

              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: screenWidth > 600 ? 3 : 2, crossAxisSpacing: screenWidth * 0.03, mainAxisSpacing: screenWidth * 0.03, childAspectRatio: 0.75),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final productDoc = filteredProducts[index];
                      final productData = productDoc.data() as Map<String, dynamic>;
                      return ProductCard(
                        productName: productData['name'] as String? ?? 'No name',
                        price: (productData['price'] as num?)?.toDouble() ?? 0.0,
                        imageUrl: productData['imageUrl'] as String? ?? '',
                        productId: productDoc.id,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProductDetailScreen(productData: productData, productId: productDoc.id))),
                      );
                    },
                    childCount: filteredProducts.length,
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.bottom + 80)),
            ]);
          });
        },
      ),
    );
  }
}