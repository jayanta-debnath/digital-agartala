import 'dart:async';
import 'dart:convert';

import 'package:common/common.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:synchronized/synchronized.dart';

class AddInventoryPage extends StatefulWidget {
  final String title;
  final String barcode;

  const AddInventoryPage({
    super.key,
    required this.title,
    required this.barcode,
  });

  @override
  // ignore: library_private_types_in_public_api
  _AddInventoryPageState createState() => _AddInventoryPageState();
}

class _AddInventoryPageState extends State<AddInventoryPage> {
  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;
  String _foodType = "";
  String? _imageUrl;
  GenerativeModel? _aimodel;
  dynamic _onlineData;

  // lists
  final List<String> _categories = [];
  final List<String> _subCategories = [];

  // controllers, listeners and focus nodes
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _measureController = TextEditingController();
  final TextEditingController _measureUnitController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: "1");

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes

    // listeners

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    // access control

    await _lock.synchronized(() async {
      // your code here

      // fetch the item data online
      try {
        final response = await http.get(
          Uri.parse(
            'https://world.openfoodfacts.org/api/v0/product/${widget.barcode}.json',
          ),
        );

        _onlineData = jsonDecode(response.body);

        if (_onlineData['status'] == 1) {
          _imageUrl = _onlineData['product']['image_small_url'];
          _brandController.text = _onlineData['product']['brands'];
          _productNameController.text = _onlineData['product']['product_name'];
          _setFoodType(); // sets veg, non-veg or egg
          _setMeasure(); // and unit
        }
      } catch (e) {
        Toaster().error("Error fetching item data online: $e");
        _onlineData = null;
      }

      // read database and populate data
      String dbdate = DateFormat("yyyy-MM-dd").format(DateTime.now());
      String dbpath = "${Const().dbroot}/Deepotsava/AddInventoryPage/$dbdate";

      // refresh all child widgets

      // listen for database events
    });

    // add data from gen AI
    _aimodel = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3-flash-preview',
    );
    await _setCategoryAI();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _setCategoryAI() async {
    if (_onlineData == null) return;
    if (_aimodel == null) return;

    String brand = _onlineData['product']['brands'];
    String product = _onlineData['product']['product_name'];

    String categoriesStr = _onlineData['product']['categories'];
    List<String> categoriesList = categoriesStr.split(",");

    List<String> categoriesHierarchy =
        _onlineData['product']['categories_hierarchy'].map(
          (data) => data.toString(),
        );
    if (categoriesHierarchy.isNotEmpty) {
      categoriesList.addAll(categoriesHierarchy);
    }

    List<String> categoriesTags = _onlineData['product']['categories_tags'].map(
      (data) => data.toString(),
    );
    if (categoriesTags.isNotEmpty) {
      categoriesList.addAll(categoriesTags);
    }

    final prompt = [
      Content.text("""
I have a product $product from brand $brand.
I want to decide a category and a sub-category for this product from the list ${Const().inventoryCategories}.

The list $categoriesList can be used as a guidance. You can use your knowledge base as additional guidance.

Give me the closest matching category and sub-category for the product. 
"""),
    ];

    // To generate text output, call generateContent with the text input
    final response = await _aimodel!.generateContent(prompt);
    print(response.text);
  }

  void _setFoodType() {
    List list = _onlineData['product']['ingredients_analysis_tags'];
    if (list.contains("en:vegetarian")) {
      _foodType = "veg";
      return;
    }

    list = _onlineData['product']['labels_hierarchy'];
    if (list.contains("en:vegetarian")) {
      _foodType = "veg";
      return;
    }

    list = _onlineData['product']['labels_tags'];
    if (list.contains("en:vegetarian")) {
      _foodType = "veg";
      return;
    }
  }

  void _setMeasure() {
    bool hasMeasure = false;
    bool hasMeasureUnit = false;

    if (_onlineData['product']['product_quantity'] != null &&
        _onlineData['product']['product_quantity'] != 0) {
      _measureController.text = _onlineData['product']['product_quantity']
          .toString();
      hasMeasure = true;
    }

    if (_onlineData['product']['product_quantity_unit'] != null &&
        _onlineData['product']['product_quantity_unit'] != 0) {
      _measureUnitController.text =
          _onlineData['product']['product_quantity_unit'].toString();
      hasMeasureUnit = true;
    }

    if (hasMeasure && hasMeasureUnit) {
      return;
    }

    if (_onlineData['product']['quantity'] != null &&
        _onlineData['product']['quantity'] != 0) {
      final (measure, unit) = _splitQuantity(
        _onlineData['product']['quantity'].toString(),
      );
      _measureController.text = measure;
      _measureUnitController.text = unit;
      return;
    }
  }

  (String, String) _splitQuantity(String qty) {
    final match = RegExp(
      r'^\s*([+-]?\d+(?:[.,]\d+)?)\s*(.*)\s*$',
    ).firstMatch(qty);

    if (match == null) {
      return (qty.trim(), "");
    }

    return (match.group(1) ?? "", match.group(2)?.trim() ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ResponsiveScaffold(
          // title
          title: widget.title,

          // toolbar icons
          toolbarActions: [
            // ResponsiveToolbarAction(
            //   icon: const Icon(Icons.playlist_add),
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => Placeholder()),
            //     );
            //   },
            // ),
          ],

          // body
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Column(
                  children: [
                    // leave some space at top
                    SizedBox(height: 10),

                    // image
                    Container(
                      width: Const().minScreenWidth * 0.8,
                      height: Const().minScreenWidth * 0.8,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _imageUrl != null && _imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _imageUrl!,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Center(
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 56,
                                        color: Colors.grey,
                                      ),
                                    ),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 56,
                                color: Colors.grey,
                              ),
                            ),
                    ),

                    // brand
                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: TextFormField(
                        controller: _brandController,
                        decoration: const InputDecoration(labelText: 'Brand'),
                      ),
                    ),

                    // product name
                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: TextFormField(
                        controller: _productNameController,
                        decoration: const InputDecoration(
                          labelText: 'Product name',
                        ),
                      ),
                    ),

                    // Category
                    // SizedBox(height: 15),
                    // SizedBox(
                    //   width: Const().minScreenWidth,
                    //   child: DropdownButton(
                    //     isExpanded: true,
                    //     hint: Text("Category"),
                    //     items: _categories
                    //         .map(
                    //           (item) => DropdownMenuItem(
                    //             value: item,
                    //             child: Text(item),
                    //           ),
                    //         )
                    //         .toList(),
                    //     onChanged: (value) {},
                    //   ),
                    // ),

                    // Sub-category
                    // SizedBox(height: 15),
                    // SizedBox(
                    //   width: Const().minScreenWidth,
                    //   child: DropdownButton(
                    //     isExpanded: true,
                    //     hint: Text("Sub-category"),
                    //     items: _subCategories
                    //         .map(
                    //           (item) => DropdownMenuItem(
                    //             value: item,
                    //             child: Text(item),
                    //           ),
                    //         )
                    //         .toList(),
                    //     onChanged: (value) {},
                    //   ),
                    // ),

                    // food type
                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: RadioRow(
                        items: Const().foodTypes,
                        selectedIndex: Const().foodTypes.indexOf(_foodType),
                        onChanged: (value) {
                          _foodType = value;
                        },
                      ),
                    ),

                    // Measure
                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: Row(
                        children: [
                          Flexible(
                            flex: 6,
                            child: TextFormField(
                              controller: _measureController,
                              decoration: const InputDecoration(
                                labelText: 'Measure',
                              ),
                            ),
                          ),

                          SizedBox(width: 10),
                          Flexible(
                            flex: 4,
                            child: TextFormField(
                              controller: _measureUnitController,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: Row(
                        children: [
                          // Price
                          Flexible(
                            child: TextFormField(
                              controller: _priceController,
                              decoration: InputDecoration(
                                labelText: 'Price',
                                prefixText: "${Const().rupeeSymbol} ",
                              ),
                            ),
                          ),

                          // discount
                          SizedBox(width: 10),
                          Flexible(
                            child: TextFormField(
                              controller: _discountController,
                              decoration: InputDecoration(
                                labelText: 'Discount',
                                suffixText: " %",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Quantity
                    SizedBox(height: 15),
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: Row(
                        children: [
                          Flexible(
                            flex: 1,
                            child: IconButton(
                              onPressed: () {},
                              icon: const Icon(Icons.remove),
                            ),
                          ),

                          Flexible(
                            flex: 8,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 8.0,
                                right: 8,
                              ),
                              child: TextFormField(
                                controller: _qtyController,
                                decoration: const InputDecoration(
                                  labelText: 'Quantity',
                                ),
                              ),
                            ),
                          ),

                          Flexible(
                            flex: 1,
                            child: IconButton(
                              onPressed: () {},
                              icon: const Icon(Icons.add),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Add button
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Item item = Item(
                          timestamp: DateTime.now(),
                          imageUrl: _imageUrl ?? "",
                          availableStock: int.parse(_qtyController.text),
                          brand: _brandController.text,
                          foodType: _foodType,
                          measure: double.parse(_measureController.text),
                          measureUnit: _measureUnitController.text,
                          productName: _productNameController.text,
                          price: _priceController.text.isEmpty
                              ? 0
                              : double.parse(_priceController.text),
                          discountPercent: _discountController.text.isEmpty
                              ? 0
                              : int.parse(_discountController.text),
                        );

                        FB().setJson(
                          path: "${Const().dbroot}/Inventory/Others/Others",
                          json: item.toJson(),
                        );
                      },
                      child: Text("Add"),
                    ),

                    // leave some space at bottom
                    SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ),

        // circular progress indicator
        if (_isLoading) LoadingOverlay(),
      ],
    );
  }
}
