import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'data/suggestions.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cortex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF01007F)),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  static const Color brandGreen = Color(0xFF01007F);
  static const Color brandYellow = Color(0xFFFBBD23);

  // List to store multiple items
  List<Map<String, dynamic>> items = [];
  
  // Current form controllers
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  double get _currentAmount => 
    (double.tryParse(_quantityController.text) ?? 0) * 
    (double.tryParse(_rateController.text) ?? 0);

  double get _totalAmount => items.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));
  int get _totalItems => items.length;
  int get _completedItems => items.where((item) => (item['completed'] ?? false) == true).length;
  double get _totalQuantity => items.fold(0.0, (sum, item) => sum + ((item['quantity'] ?? 0.0) as double));

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(() => setState(() {}));
    _rateController.addListener(() => setState(() {}));
    _loadItemsFromStorage();
  }

  void _addItem() {
    final String name = _itemNameController.text.trim();
    final String unit = _unitController.text.trim();
    final String qtyText = _quantityController.text.trim();
    final String rateText = _rateController.text.trim();

    final List<String> missing = [];
    if (name.isEmpty) missing.add('Item Name');
    if (unit.isEmpty) missing.add('Unit');
    if (qtyText.isEmpty) missing.add('Quantity');
    if (rateText.isEmpty) missing.add('Rate');

    final double qty = double.tryParse(qtyText) ?? 0;
    final double rate = double.tryParse(rateText) ?? 0;

    if (missing.isNotEmpty) {
      _showError('Please fill: ${missing.join(', ')}');
      return;
    }
    if (qty <= 0 || rate <= 0) {
      _showError('Quantity and Rate must be greater than 0');
      return;
    }

    setState(() {
      items.add({
        'itemName': name,
        'unit': unit,
        'quantity': qty,
        'rate': rate,
        'amount': qty * rate,
        'completed': false,
      });

      // Clear form
      _itemNameController.clear();
      _unitController.clear();
      _quantityController.text = '';
      _rateController.text = '';
    });
    _saveItemsToStorage();
  }

  void _clearAll() {
    setState(() {
      items.clear();
      _itemNameController.clear();
      _unitController.clear();
      _quantityController.text = '';
      _rateController.text = '';
    });
    _saveItemsToStorage();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _unitController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF01007F), Color(0xFF1A1AD1)],
                ),
              ),
            ),
          ),
          // Top wave
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _TopWaveClipper(),
              child: Container(
                height: 180,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -80,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: brandYellow.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Bottom wave
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _BottomWaveClipper(),
              child: Container(
                height: 160,
                color: brandYellow.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: brandYellow.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 80,
                          child: ClipOval(
                            child: Image.asset(
                              'assets/logo.png',
                              fit: BoxFit.cover,
                              width: 1000,
                              height: 1000,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(Icons.apartment, color: brandGreen,
                                      size: 34),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Construction BOQ',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFBFBFB),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Bill of Quantities Entry System',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFFFDFDFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card header
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: const BoxDecoration(
                            color: brandGreen,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.calculate_outlined,
                                  color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                'BOQ Entry Form',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _addItem,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: brandGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Row'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _clearAll,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                        color: brandYellow, width: 2),
                                    foregroundColor: const Color(0xFF5B5B5B),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    backgroundColor: brandYellow.withOpacity(
                                        0.15),
                                  ),
                                  child: const Text(
                                    'Clear All',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF8A6D00)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Form fields
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Item Name
                              const Text(
                                'Item Name',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _AutocompleteField(
                                controller: _itemNameController,
                                hintText: 'Enter item name',
                                suggestions: kItemSuggestions,
                                borderColor: brandGreen,
                              ),
                              const SizedBox(height: 16),
                              // Unit
                              const Text(
                                'Unit',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _AutocompleteField(
                                controller: _unitController,
                                hintText: 'e.g., kg, m², pcs',
                                suggestions: kUnitSuggestions,
                                borderColor: brandGreen,
                              ),
                              const SizedBox(height: 16),
                              // Quantity and Rate row
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment
                                          .start,
                                      children: [
                                        const Text(
                                          'Quantity',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF374151),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: _quantityController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            hintText: '0',
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: Color(0xFFD1D5DB)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: Color(0xFFD1D5DB)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: brandGreen, width: 2),
                                            ),
                                            contentPadding: const EdgeInsets
                                                .symmetric(
                                                horizontal: 12, vertical: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment
                                          .start,
                                      children: [
                                        const Text(
                                          'Rate (PKR)',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF374151),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: _rateController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            hintText: '0.00',
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: Color(0xFFD1D5DB)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: Color(0xFFD1D5DB)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                              borderSide: const BorderSide(
                                                  color: brandGreen, width: 2),
                                            ),
                                            contentPadding: const EdgeInsets
                                                .symmetric(
                                                horizontal: 12, vertical: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Amount display
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: brandGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: brandGreen.withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment
                                      .spaceBetween,
                                  children: [
                                    const Text(
                                      'Amount',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF374151),
                                      ),
                                    ),
                                    Text(
                                      'Rs ${_currentAmount.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: brandGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                  // Added items list
                  if (items.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Items header removed as requested
                          const SizedBox.shrink(),
                          const SizedBox(height: 16),
                          // Items list
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: items
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                int index = entry.key;
                                Map<String, dynamic> item = entry.value;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.grey[200]!),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment
                                        .start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['itemName'],
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF374151),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                items.removeAt(index);
                                              });
                                              _saveItemsToStorage();
                                            },
                                            icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Qty: ${item['quantity']} ${item['unit']}',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'Rate: Rs ${item['rate']
                                                .toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF6B7280),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          const Text(
                                            'Amount:',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                          Text(
                                            'Rs ${item['amount']
                                                .toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: brandGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton.icon(
                                          onPressed: () =>
                                              _showEditDialog(index),
                                          style: TextButton.styleFrom(
                                            foregroundColor: brandGreen,
                                          ),
                                          icon: const Icon(Icons.edit_outlined),
                                          label: const Text('Edit'),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Total amount
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: brandYellow,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Amount',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs ${_totalAmount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Stats cards
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Expanded(child: _StatCard(title: 'Total Items',
                                    value: '$_totalItems',
                                    color: brandGreen)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Expanded(child: _StatCard(
                                    title: 'Total Quantity',
                                    value: _totalQuantity.toStringAsFixed(2),
                                    color: brandGreen)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(int index) {
    final Map<String, dynamic> item = Map<String, dynamic>.from(items[index]);
    final TextEditingController nameCtrl = TextEditingController(text: item['itemName'] ?? '');
    final TextEditingController unitCtrl = TextEditingController(text: item['unit'] ?? '');
    final TextEditingController qtyCtrl = TextEditingController(text: (item['quantity'] ?? 0).toString());
    final TextEditingController rateCtrl = TextEditingController(text: (item['rate'] ?? 0).toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(labelText: 'Unit'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Rate (PKR)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: brandGreen, foregroundColor: Colors.white),
              onPressed: () {
                final String name = nameCtrl.text.trim();
                final String unit = unitCtrl.text.trim();
                final String qtyText = qtyCtrl.text.trim();
                final String rateText = rateCtrl.text.trim();

                if (name.isEmpty || unit.isEmpty || qtyText.isEmpty || rateText.isEmpty) {
                  _showError('Please fill all fields');
                  return;
                }
                final double newQty = double.tryParse(qtyText) ?? 0;
                final double newRate = double.tryParse(rateText) ?? 0;
                if (newQty <= 0 || newRate <= 0) {
                  _showError('Quantity and Rate must be greater than 0');
                  return;
                }

                setState(() {
                  items[index] = {
                    'itemName': name,
                    'unit': unit,
                    'quantity': newQty,
                    'rate': newRate,
                    'amount': newQty * newRate,
                  };
                });
                _saveItemsToStorage();
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showItemSuggestions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return _SuggestionList(
          title: 'Select Item',
          suggestions: kItemSuggestions,
          onSelected: (val) {
            setState(() {
              _itemNameController.text = val;
            });
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _showUnitSuggestions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return _SuggestionList(
          title: 'Select Unit',
          suggestions: kUnitSuggestions,
          onSelected: (val) {
            setState(() {
              _unitController.text = val;
            });
            Navigator.pop(context);
          },
        );
      },
    );
  }

  // Storage helpers
  Future<File> _getItemsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/items.json');
  }

  Future<void> _loadItemsFromStorage() async {
    try {
      final file = await _getItemsFile();
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        final List<dynamic> list = json.decode(jsonStr) as List<dynamic>;
        setState(() {
          items = list.cast<Map>().map<Map<String, dynamic>>((e) => {
            'itemName': e['itemName'],
            'unit': e['unit'],
            'quantity': (e['quantity'] as num?)?.toDouble() ?? 0.0,
            'rate': (e['rate'] as num?)?.toDouble() ?? 0.0,
            'amount': (e['amount'] as num?)?.toDouble() ?? 0.0,
            'completed': (e['completed'] as bool?) ?? false,
          }).toList();
        });
      }
    } catch (_) {
      // ignore load errors
    }
  }

  Future<void> _saveItemsToStorage() async {
    try {
      final file = await _getItemsFile();
      final jsonStr = json.encode(items);
      await file.writeAsString(jsonStr);
    } catch (_) {
      // ignore save errors
    }
  }

  // Removed permission flow: saving to internal app storage does not require runtime permission
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  final String title;
  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  const _SuggestionList({required this.title, required this.suggestions, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: suggestions.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final String s = suggestions[index];
                  return ListTile(
                    title: Text(s),
                    onTap: () => onSelected(s),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutocompleteField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final List<String> suggestions;
  final Color borderColor;

  const _AutocompleteField({
    required this.controller,
    required this.hintText,
    required this.suggestions,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) return const Iterable<String>.empty();
        return suggestions.where((s) => s.toLowerCase().contains(query));
      },
      onSelected: (String selection) {
        controller.text = selection;
      },
      fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
        // Keep external controller in sync
        textEditingController.text = controller.text;
        textEditingController.selection = controller.selection;
        textEditingController.addListener(() {
          controller
            ..text = textEditingController.text
            ..selection = textEditingController.selection;
        });
        return TextField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onSubmitted: (val) => onFieldSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240, minWidth: 280),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final s = list[index];
                  return ListTile(
                    title: Text(s),
                    onTap: () => onSelected(s),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.lineTo(0, size.height * 0.6);
    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.75,
      size.width * 0.5, size.height * 0.55,
    );
    path.quadraticBezierTo(
      size.width * 0.8, size.height * 0.35,
      size.width, size.height * 0.5,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.2,
      size.width * 0.55, size.height * 0.45,
    );
    path.quadraticBezierTo(
      size.width * 0.85, size.height * 0.7,
      size.width, size.height * 0.5,
    );
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
