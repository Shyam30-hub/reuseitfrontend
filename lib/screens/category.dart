import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  List<dynamic> _categories = [];
  List<dynamic> _subcategories = [];
  bool _loadingCategories = true;
  bool _loadingSubcategories = false;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  // Fetch all categories
  Future<void> _fetchCategories() async {
    try {
      var url = Uri.parse('http://localhost:5000/api/category/categories');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print('Categories API response: $data'); // Debug
        setState(() {
          _categories = data['categories'] ?? (data is List ? data : []);
          _loadingCategories = false;
        });
      } else {
        setState(() => _loadingCategories = false);
        print('Error fetching categories: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _loadingCategories = false);
      print('Error fetching categories: $e');
    }
  }

  // Fetch subcategories by category id
  Future<void> _fetchSubcategories(int categoryId) async {
    setState(() {
      _loadingSubcategories = true;
      _subcategories = [];
    });

    try {
      var url = Uri.parse(
          'http://localhost:5000/api/category/$categoryId/subcategories');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print('Subcategories API response: $data'); // Debug

        setState(() {
          // Handles both array or wrapped object
          _subcategories =
              data is List ? data : data['subcategories'] ?? [];
          _loadingSubcategories = false;
        });
      } else {
        setState(() => _loadingSubcategories = false);
        print('Error fetching subcategories: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _loadingSubcategories = false);
      print('Error fetching subcategories: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text('Categories', style: GoogleFonts.poppins()),
      ),
      body: Row(
        children: [
          // Left side: Categories
          Container(
            width: 160,
            color: Colors.green[50],
            child: _loadingCategories
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final id = category['id'];
                      final name = category['name'] ?? 'No Name';
                      final isSelected = _selectedCategoryId == id;

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCategoryId = id;
                          });
                          _fetchSubcategories(id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 12),
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.green
                                : Colors.green[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            name,
                            style: GoogleFonts.poppins(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Right side: Subcategories
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: _loadingSubcategories
                  ? const Center(child: CircularProgressIndicator())
                  : _subcategories.isEmpty
                      ? const Center(
                          child: Text('Select a category to see subcategories'),
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 3,
                          ),
                          itemCount: _subcategories.length,
                          itemBuilder: (context, index) {
                            final sub = _subcategories[index];
                            final subName = sub['name'] ?? 'No Name';
                            print('Subcategory item: $sub'); // Debug

                            return Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.green[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                subName,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
