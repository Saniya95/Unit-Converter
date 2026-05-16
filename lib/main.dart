import 'package:flutter/material.dart';

class UnitConverterMath {
  static const Map<String, Map<String, double>> _factorsToBaseByCategory = {
    'Length': {'m': 1.0, 'km': 1000.0, 'cm': 0.01},
    'Weight': {'kg': 1.0, 'g': 0.001, 'lb': 0.45359237},
    'Speed': {'m/s': 1.0, 'km/h': 1000.0 / 3600.0},
  };

  static double convert({
    required String category,
    required double value,
    required String fromUnit,
    required String toUnit,
  }) {
    if (fromUnit == toUnit) {
      return value;
    }

    if (category == 'Temperature') {
      return _convertTemperature(value, fromUnit, toUnit);
    }

    final factorsToBase = _factorsToBaseByCategory[category];
    if (factorsToBase == null) {
      throw ArgumentError('Unsupported category: $category');
    }

    final fromFactor = factorsToBase[fromUnit];
    final toFactor = factorsToBase[toUnit];

    if (fromFactor == null || toFactor == null) {
      throw ArgumentError(
        'Unsupported conversion in $category: $fromUnit -> $toUnit',
      );
    }

    final baseValue = value * fromFactor;
    return baseValue / toFactor;
  }

  static double _convertTemperature(double value, String from, String to) {
    if (from == 'Celsius' && to == 'Fahrenheit') {
      return (value * 9.0 / 5.0) + 32.0;
    }
    if (from == 'Fahrenheit' && to == 'Celsius') {
      return (value - 32.0) * 5.0 / 9.0;
    }
    throw ArgumentError('Unsupported temperature conversion: $from -> $to');
  }
}

void main() {
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3E73FF)),
        useMaterial3: true,
      ),
      home: const UnitConverterPage(),
    );
  }
}

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});

  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class ConversionHistoryItem {
  const ConversionHistoryItem({
    required this.category,
    required this.inputValue,
    required this.fromUnit,
    required this.outputValue,
    required this.toUnit,
    required this.createdAt,
  });

  final String category;
  final String inputValue;
  final String fromUnit;
  final String outputValue;
  final String toUnit;
  final DateTime createdAt;
}

class _UnitConverterPageState extends State<UnitConverterPage> {
  final TextEditingController _valueController = TextEditingController();

  final Map<String, List<String>> _unitsByCategory = {
    'Length': ['m', 'km', 'cm'],
    'Weight': ['kg', 'g', 'lb'],
    'Temperature': ['Celsius', 'Fahrenheit'],
    'Speed': ['km/h', 'm/s'],
  };

  late String _selectedCategory;
  late String _fromUnit;
  late String _toUnit;
  String _resultText = '0';
  final List<ConversionHistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _selectedCategory = _unitsByCategory.keys.first;
    _fromUnit = _unitsByCategory[_selectedCategory]!.first;
    _toUnit = _unitsByCategory[_selectedCategory]!.last;
    _valueController.addListener(_updateResult);
    _updateResult();
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(String? category) {
    if (category == null || category == _selectedCategory) {
      return;
    }

    final units = _unitsByCategory[category]!;
    setState(() {
      _selectedCategory = category;
      _fromUnit = units.first;
      _toUnit = units.length > 1 ? units[1] : units.first;
    });
    _updateResult();
  }

  void _onFromUnitChanged(String? unit) {
    if (unit == null) {
      return;
    }
    setState(() {
      _fromUnit = unit;
    });
    _updateResult();
  }

  void _onToUnitChanged(String? unit) {
    if (unit == null) {
      return;
    }
    setState(() {
      _toUnit = unit;
    });
    _updateResult();
  }

  void _swapUnits() {
    if (_fromUnit == _toUnit) {
      return;
    }
    setState(() {
      final currentFrom = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = currentFrom;
    });
    _updateResult();
  }

  void _addCurrentConversionToHistory() {
    final text = _valueController.text.trim();
    final value = double.tryParse(text);

    if (text.isEmpty || value == null) {
      return;
    }

    try {
      final converted = UnitConverterMath.convert(
        category: _selectedCategory,
        value: value,
        fromUnit: _fromUnit,
        toUnit: _toUnit,
      );

      final item = ConversionHistoryItem(
        category: _selectedCategory,
        inputValue: _formatNumber(value),
        fromUnit: _fromUnit,
        outputValue: _formatNumber(converted),
        toUnit: _toUnit,
        createdAt: DateTime.now(),
      );

      setState(() {
        _history.insert(0, item);
        if (_history.length > 12) {
          _history.removeLast();
        }
      });
    } on ArgumentError {
      // Ignore unsupported conversions for history.
    }
  }

  void _useHistoryItem(ConversionHistoryItem item) {
    final units = _unitsByCategory[item.category]!;
    if (!units.contains(item.fromUnit) || !units.contains(item.toUnit)) {
      return;
    }

    setState(() {
      _selectedCategory = item.category;
      _fromUnit = item.fromUnit;
      _toUnit = item.toUnit;
      _valueController.text = item.inputValue;
    });
    _updateResult();
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _updateResult() {
    final text = _valueController.text.trim();
    final value = double.tryParse(text);

    if (text.isEmpty) {
      setState(() {
        _resultText = '0';
      });
      return;
    }

    if (value == null) {
      setState(() {
        _resultText = 'Invalid input';
      });
      return;
    }

    try {
      final converted = UnitConverterMath.convert(
        category: _selectedCategory,
        value: value,
        fromUnit: _fromUnit,
        toUnit: _toUnit,
      );
      setState(() {
        _resultText = _formatNumber(converted);
      });
    } on ArgumentError {
      setState(() {
        _resultText = 'Unsupported conversion';
      });
    }
  }

  String _formatNumber(double value) {
    if (value == 0.0) {
      return '0';
    }

    final precise = value.toStringAsPrecision(12);
    if (precise.contains('e') || precise.contains('E')) {
      return precise;
    }

    return precise
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final units = _unitsByCategory[_selectedCategory]!;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF2FF), Color(0xFFF8FCFF), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Unit Converter',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: Color(0xFF1D2B4E),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F2B4A99),
                            blurRadius: 24,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildLabel('Category'),
                          const SizedBox(height: 8),
                          _buildDropdown(
                            value: _selectedCategory,
                            items: _unitsByCategory.keys.toList(),
                            onChanged: _onCategoryChanged,
                          ),
                          const SizedBox(height: 16),
                          _buildLabel('From Unit'),
                          const SizedBox(height: 8),
                          _buildDropdown(
                            value: _fromUnit,
                            items: units,
                            onChanged: _onFromUnitChanged,
                          ),
                          const SizedBox(height: 16),
                          _buildLabel('To Unit'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDropdown(
                                  value: _toUnit,
                                  items: units,
                                  onChanged: _onToUnitChanged,
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton.filledTonal(
                                onPressed: _swapUnits,
                                icon: const Icon(Icons.swap_vert_rounded),
                                tooltip: 'Swap units',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildLabel('Enter Value'),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _valueController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Type a number',
                              filled: true,
                              fillColor: const Color(0xFFF3F7FF),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _addCurrentConversionToHistory,
                            icon: const Icon(Icons.history_rounded),
                            label: const Text('Save To History'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF3FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFCADBFF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Result',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4A5D87),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$_resultText $_toUnit',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF20345E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x142B4A99),
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Conversion History',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF20345E),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _history.isEmpty
                                    ? null
                                    : () {
                                        setState(() {
                                          _history.clear();
                                        });
                                      },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_history.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              alignment: Alignment.center,
                              child: const Text(
                                'No history yet. Save a conversion to see it here.',
                                style: TextStyle(
                                  color: Color(0xFF5D709D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          else
                            ..._history.map(
                              (item) => Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                elevation: 0,
                                color: const Color(0xFFF7FAFF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: Color(0xFFD9E5FF),
                                  ),
                                ),
                                child: ListTile(
                                  onTap: () => _useHistoryItem(item),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 2,
                                  ),
                                  title: Text(
                                    '${item.inputValue} ${item.fromUnit}  ->  ${item.outputValue} ${item.toUnit}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF20345E),
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${item.category}  •  ${_formatTime(item.createdAt)}',
                                    style: const TextStyle(
                                      color: Color(0xFF5D709D),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF3C507D),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map(
                (unit) =>
                    DropdownMenuItem<String>(value: unit, child: Text(unit)),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
