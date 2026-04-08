import 'package:pencarian_kampus/screens/Store/EditStoreScreen.dart';
import 'package:pencarian_kampus/widgets/ReviewSection.dart';
import 'package:pencarian_kampus/widgets/ProductGrid.dart';
import 'package:pencarian_kampus/widgets/StoreBiodata.dart';
import 'package:pencarian_kampus/widgets/StoreHeader.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pencarian_kampus/models/StoreModel.dart';
import 'package:pencarian_kampus/AddProductScreen.dart';

class StoreDetailScreen extends StatefulWidget {
  final StoreModel store;

  const StoreDetailScreen({super.key, required this.store});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<String> selectedProductIds = [];
  bool isDeleting = false;

  late StoreModel _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchUpdatedStore() async {
    final doc = await FirebaseFirestore.instance
        .collection('stores')
        .doc(_store.id)
        .get();

    if (doc.exists && doc.data() != null && mounted) {
      setState(() {
        _store = StoreModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = FirebaseAuth.instance.currentUser?.uid == _store.owner;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Detail Kampus',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: Colors.white,
            shadows: [
              Shadow(
                offset: Offset(2.0, 2.0),
                blurRadius: 3.0,
                color: Colors.black45,
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: isOwner
                ? IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditStoreScreen(store: _store),
                        ),
                      );

                      if (result == true) {
                        await fetchUpdatedStore();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Data kampus diperbarui'),
                            ),
                          );
                        }
                      }
                    },
                  )
                : const Icon(Icons.school, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          StoreHeader(store: _store),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari fasilitas kampus...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  Container(
                    color: Colors.grey[200],
                    child: const TabBar(
                      labelColor: Colors.green,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.green,
                      tabs: [
                        Tab(text: 'Fasilitas'),
                        Tab(text: 'Ulasan'),
                        Tab(text: 'Info Kampus'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ProductGrid(
                          storeId: _store.id,
                          isOwner: isOwner,
                          searchQuery: _searchController.text,
                          selectedProductIds: selectedProductIds,
                          onToggleSelection: (id) {
                            setState(() {
                              selectedProductIds.contains(id)
                                  ? selectedProductIds.remove(id)
                                  : selectedProductIds.add(id);
                            });
                          },
                        ),
                        ReviewSection(storeId: _store.id),
                        StoreBiodata(storeId: _store.id),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(
                      storeId: _store.id,
                      ownerId: _store.owner,
                    ),
                  ),
                );
              },
              child: const Icon(Icons.add),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }

  Future<void> _deleteSelectedProducts() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Fasilitas"),
        content: Text(
          "Yakin ingin menghapus ${selectedProductIds.length} fasilitas?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => isDeleting = true);
      for (final id in selectedProductIds) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(id)
            .delete();
      }

      setState(() {
        selectedProductIds.clear();
        isDeleting = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fasilitas berhasil dihapus.")));
    }
  }
}
