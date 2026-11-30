import 'package:app/core/utils/barcode_code39.dart';
import 'package:app/core/utils/numbers.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One color/size combination that will be saved as an inventory item.
class VariantRowDraft {
  VariantRowDraft({
    this.id,
    required this.size,
    this.color = '',
    this.quantity = 0,
    this.price = 0,
    this.rawPrice = 0,
    this.discount = 0,
    this.barcode = '',
  });

  int? id;
  String size;
  String color;
  int quantity;
  double price;
  double rawPrice;
  double discount;
  String barcode;

  bool get isExisting => id != null;

  InventoryItemEntity toEntity(int productId) {
    return InventoryItemEntity(
      id: id,
      product: productId,
      size: size,
      color: color.isEmpty ? null : color,
      shop_quantity: quantity,
      price: price,
      raw_price: rawPrice,
      discount: discount,
      barcode: barcode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'size': size,
        'color': color,
        'quantity': quantity,
        'price': price,
        'raw_price': rawPrice,
        'discount': discount,
        'barcode': barcode,
      };

  static VariantRowDraft fromJson(Map<String, dynamic> json) {
    return VariantRowDraft(
      id: (json['id'] as num?)?.toInt(),
      size: (json['size'] ?? '').toString(),
      color: (json['color'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      rawPrice: (json['raw_price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      barcode: (json['barcode'] ?? '').toString(),
    );
  }
}

/// Holds the whole variant matrix and the values shared by new combinations.
class VariantMatrixController extends ChangeNotifier {
  static const List<String> sizePresets = ['S', 'M', 'L', 'XL', '2XL', '3XL'];
  static const List<String> colorPresets = [
    'مشکی',
    'سفید',
    'سرمه‌ای',
    'طوسی',
    'قرمز',
    'آبی',
    'زرشکی',
    'کرم',
  ];

  final List<String> sizes = [];
  final List<String> colors = [];
  final List<VariantRowDraft> rows = [];

  double defaultPrice = 0;
  double defaultRawPrice = 0;
  double defaultDiscount = 0;
  int defaultQuantity = 0;

  int _uidSeed = 0;
  final Map<VariantRowDraft, int> _uids = {};

  /// Incremented only by bulk edits, so row text fields can refresh without
  /// fighting the user's cursor while they type.
  int bulkRevision = 0;

  int uidOf(VariantRowDraft row) => _uids.putIfAbsent(row, () => _uidSeed++);

  Set<String> get usedBarcodes =>
      rows.map((row) => row.barcode).where((code) => code.isNotEmpty).toSet();

  int get totalStock => rows.fold(0, (sum, row) => sum + row.quantity);

  double get stockValue =>
      rows.fold(0.0, (sum, row) => sum + row.price * row.quantity);

  bool hasSize(String value) =>
      sizes.any((size) => size.toLowerCase() == value.toLowerCase());

  bool hasColor(String value) =>
      colors.any((color) => color.toLowerCase() == value.toLowerCase());

  void addSize(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty || hasSize(cleaned)) return;
    sizes.add(cleaned);
    notifyListeners();
  }

  void removeSize(String value) {
    sizes.removeWhere((size) => size == value);
    notifyListeners();
  }

  void addColor(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty || hasColor(cleaned)) return;
    colors.add(cleaned);
    notifyListeners();
  }

  void removeColor(String value) {
    colors.removeWhere((color) => color == value);
    notifyListeners();
  }

  VariantRowDraft _newRow(String size, String color) {
    final row = VariantRowDraft(
      size: size,
      color: color,
      quantity: defaultQuantity,
      price: defaultPrice,
      rawPrice: defaultRawPrice,
      discount: defaultDiscount,
      barcode: Code39.generateUnique(usedBarcodes),
    );
    rows.add(row);
    return row;
  }

  /// Adds every missing size × color pair in one tap.
  int generateMissingCombinations() {
    if (sizes.isEmpty) return 0;
    final effectiveColors = colors.isEmpty ? [''] : colors;
    var added = 0;
    for (final size in sizes) {
      for (final color in effectiveColors) {
        final exists = rows.any(
          (row) =>
              row.size.trim().toLowerCase() == size.trim().toLowerCase() &&
              row.color.trim().toLowerCase() == color.trim().toLowerCase(),
        );
        if (!exists) {
          _newRow(size, color);
          added++;
        }
      }
    }
    if (added > 0) notifyListeners();
    return added;
  }

  void addBlankRow() {
    final size = sizes.isEmpty ? '' : sizes.first;
    final color = colors.isEmpty ? '' : colors.first;
    _newRow(size, color);
    notifyListeners();
  }

  void removeRow(VariantRowDraft row) {
    rows.remove(row);
    _uids.remove(row);
    notifyListeners();
  }

  void regenerateBarcode(VariantRowDraft row) {
    row.barcode = Code39.generateUnique(usedBarcodes..remove(row.barcode));
    notifyListeners();
  }

  void applyDefaultsToAll() {
    for (final row in rows) {
      row.price = defaultPrice;
      row.rawPrice = defaultRawPrice;
      row.discount = defaultDiscount;
    }
    bulkRevision++;
    notifyListeners();
  }

  void setAllQuantities(int quantity) {
    for (final row in rows) {
      row.quantity = quantity;
    }
    bulkRevision++;
    notifyListeners();
  }

  void clearRows() {
    rows.clear();
    _uids.clear();
    notifyListeners();
  }

  void changeNotified() => notifyListeners();

  Map<String, dynamic> toJson() => {
        'sizes': sizes,
        'colors': colors,
        'default_price': defaultPrice,
        'default_raw_price': defaultRawPrice,
        'default_discount': defaultDiscount,
        'default_quantity': defaultQuantity,
        'rows': rows.map((row) => row.toJson()).toList(),
      };

  void restore(Map<String, dynamic> json) {
    sizes
      ..clear()
      ..addAll(
        ((json['sizes'] as List?) ?? const [])
            .map((value) => value.toString())
            .where((value) => value.isNotEmpty),
      );
    colors
      ..clear()
      ..addAll(
        ((json['colors'] as List?) ?? const [])
            .map((value) => value.toString())
            .where((value) => value.isNotEmpty),
      );
    defaultPrice = (json['default_price'] as num?)?.toDouble() ?? 0;
    defaultRawPrice = (json['default_raw_price'] as num?)?.toDouble() ?? 0;
    defaultDiscount = (json['default_discount'] as num?)?.toDouble() ?? 0;
    defaultQuantity = (json['default_quantity'] as num?)?.toInt() ?? 0;

    bulkRevision++;
    rows
      ..clear()
      ..addAll(
        ((json['rows'] as List?) ?? const []).whereType<Map>().map(
              (row) => VariantRowDraft.fromJson(Map<String, dynamic>.from(row)),
            ),
      );
    notifyListeners();
  }

  /// Fills the matrix from inventory that already exists on the server.
  void loadExisting(List<InventoryItemEntity> items) {
    rows
      ..clear()
      ..addAll(
        items.map(
          (item) => VariantRowDraft(
            id: item.id,
            size: item.size ?? '',
            color: item.color ?? '',
            quantity: item.shop_quantity ?? 0,
            price: item.price ?? 0,
            rawPrice: item.raw_price ?? 0,
            discount: item.discount ?? 0,
            barcode: item.barcode ?? '',
          ),
        ),
      );
    sizes
      ..clear()
      ..addAll(
        rows.map((row) => row.size).where((size) => size.isNotEmpty).toSet(),
      );
    colors
      ..clear()
      ..addAll(
        rows.map((row) => row.color).where((color) => color.isNotEmpty).toSet(),
      );
    defaultPrice = rows.isEmpty ? 0 : rows.first.price;
    defaultRawPrice = rows.isEmpty ? 0 : rows.first.rawPrice;
    defaultDiscount = rows.isEmpty ? 0 : rows.first.discount;
    bulkRevision++;
    notifyListeners();
  }
}

class VariantMatrixEditor extends StatefulWidget {
  const VariantMatrixEditor({super.key, required this.controller});

  final VariantMatrixController controller;

  @override
  State<VariantMatrixEditor> createState() => _VariantMatrixEditorState();
}

class _VariantMatrixEditorState extends State<VariantMatrixEditor> {
  late final TextEditingController _sizeInput;
  late final TextEditingController _colorInput;
  late final TextEditingController _defaultPrice;
  late final TextEditingController _defaultRawPrice;
  late final TextEditingController _defaultDiscount;
  late final TextEditingController _defaultQuantity;
  late final TextEditingController _bulkQuantity;
  String? _hint;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    _sizeInput = TextEditingController();
    _colorInput = TextEditingController();
    _defaultPrice =
        TextEditingController(text: _fieldText(controller.defaultPrice));
    _defaultRawPrice =
        TextEditingController(text: _fieldText(controller.defaultRawPrice));
    _defaultDiscount =
        TextEditingController(text: _fieldText(controller.defaultDiscount));
    _defaultQuantity =
        TextEditingController(text: controller.defaultQuantity.toString());
    _bulkQuantity = TextEditingController();
  }

  String _fieldText(num value) =>
      value == 0 ? '' : value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

  @override
  void dispose() {
    _sizeInput.dispose();
    _colorInput.dispose();
    _defaultPrice.dispose();
    _defaultRawPrice.dispose();
    _defaultDiscount.dispose();
    _defaultQuantity.dispose();
    _bulkQuantity.dispose();
    super.dispose();
  }

  void _submitSize() {
    final value = _sizeInput.text;
    widget.controller.addSize(value);
    _sizeInput.clear();
  }

  void _submitColor() {
    final value = _colorInput.text;
    widget.controller.addColor(value);
    _colorInput.clear();
  }

  void _generate() {
    final controller = widget.controller;
    if (controller.sizes.isEmpty) {
      setState(() => _hint = 'اول حداقل یک سایز اضافه کنید.');
      return;
    }
    if (controller.colors.isEmpty) {
      setState(
        () => _hint =
            'بدون رنگ هم می‌شود ذخیره کرد؛ برای هر سایز یک ردیف ساخته می‌شود.',
      );
    } else {
      setState(() => _hint = null);
    }
    final added = controller.generateMissingCombinations();
    setState(() {
      if (added == 0) {
        _hint = 'همه ترکیب‌ها از قبل ساخته شده‌اند.';
      } else {
        _hint = '$added ترکیب جدید ساخته شد.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.grid_view_rounded, color: Colors.teal),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'رنگ و سایز (سریع)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _SummaryBadge(
                      label: '${controller.rows.length} ترکیب',
                      color: Colors.teal,
                    ),
                    const SizedBox(width: 8),
                    _SummaryBadge(
                      label: 'موجودی ${controller.totalStock}',
                      color: Colors.blueGrey,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'سایزها و رنگ‌ها را وارد کنید، قیمت را یک‌بار بنویسید و دکمه ساخت ترکیب‌ها را بزنید. '
                  'برای هر ترکیب بارکد به صورت خودکار ساخته می‌شود.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                _ChipEditor(
                  label: 'سایزها',
                  presets: VariantMatrixController.sizePresets,
                  values: controller.sizes,
                  input: _sizeInput,
                  onSubmit: _submitSize,
                  onAdd: (value) => controller.addSize(value),
                  onRemove: (value) => controller.removeSize(value),
                ),
                const SizedBox(height: 10),
                _ChipEditor(
                  label: 'رنگ‌ها',
                  presets: VariantMatrixController.colorPresets,
                  values: controller.colors,
                  input: _colorInput,
                  onSubmit: _submitColor,
                  onAdd: (value) => controller.addColor(value),
                  onRemove: (value) => controller.removeColor(value),
                  hintText: 'مثلاً مشکی (خالی = بدون رنگ)',
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      child: _CompactField(
                        label: 'قیمت فروش',
                        controller: _defaultPrice,
                        numeric: true,
                        onChanged: (value) =>
                            controller.defaultPrice = parseNumber(value) ?? 0,
                      ),
                    ),
                    SizedBox(
                      width: 140,
                      child: _CompactField(
                        label: 'قیمت خام',
                        controller: _defaultRawPrice,
                        numeric: true,
                        onChanged: (value) => controller.defaultRawPrice =
                            parseNumber(value) ?? 0,
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: _CompactField(
                        label: 'تخفیف %',
                        controller: _defaultDiscount,
                        numeric: true,
                        onChanged: (value) => controller.defaultDiscount =
                            parseNumber(value) ?? 0,
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: _CompactField(
                        label: 'موجودی',
                        controller: _defaultQuantity,
                        numeric: true,
                        integer: true,
                        onChanged: (value) => controller.defaultQuantity =
                            parseInteger(value) ?? 0,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _generate,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('ساخت همه ترکیب‌ها'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: controller.rows.isEmpty
                          ? null
                          : controller.applyDefaultsToAll,
                      icon: const Icon(Icons.price_change_outlined, size: 18),
                      label: const Text('اعمال قیمت بالا به همه'),
                    ),
                    SizedBox(
                      width: 130,
                      child: _CompactField(
                        label: 'موجودی همه',
                        controller: _bulkQuantity,
                        numeric: true,
                        integer: true,
                        onChanged: (_) {},
                      ),
                    ),
                    OutlinedButton(
                      onPressed: controller.rows.isEmpty
                          ? null
                          : () {
                              final quantity = parseInteger(_bulkQuantity.text);
                              if (quantity == null || quantity < 0) {
                                setState(
                                  () => _hint = 'یک موجودی صحیح وارد کنید.',
                                );
                                return;
                              }
                              controller.setAllQuantities(quantity);
                              setState(() => _hint = null);
                            },
                      child: const Text('ثبت موجودی برای همه'),
                    ),
                    TextButton.icon(
                      onPressed: controller.addBlankRow,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('ردیف دستی'),
                    ),
                    if (controller.rows.isNotEmpty)
                      TextButton.icon(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('پاک کردن همه ردیف‌ها'),
                              content: const Text(
                                'همه ردیف‌های این جدول حذف شوند؟ (پیش‌نویس نگه داشته می‌شود)',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('خیر'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: const Text('بله'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) controller.clearRows();
                        },
                        icon: const Icon(Icons.delete_sweep,
                            color: Colors.redAccent, size: 18),
                        label: const Text(
                          'پاک کردن جدول',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                  ],
                ),
                if (_hint != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _hint!,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
                const Divider(height: 28),
                if (controller.rows.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    alignment: Alignment.center,
                    child: const Text(
                      'هنوز ترکیبی ساخته نشده است. سایز و رنگ را وارد کنید و «ساخت همه ترکیب‌ها» را بزنید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                else
                  Column(
                    children: [
                      const _TableHeader(),
                      const SizedBox(height: 4),
                      for (final row in controller.rows)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _VariantRowCard(
                            key: ValueKey(controller.uidOf(row)),
                            row: row,
                            controller: controller,
                          ),
                        ),
                    ],
                  ),
                if (controller.rows.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ارزش موجودی این محصول: ${formatMoney(controller.stockValue)} تومان',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _ChipEditor extends StatelessWidget {
  const _ChipEditor({
    required this.label,
    required this.presets,
    required this.values,
    required this.input,
    required this.onSubmit,
    required this.onAdd,
    required this.onRemove,
    this.hintText,
  });

  final String label;
  final List<String> presets;
  final List<String> values;
  final TextEditingController input;
  final VoidCallback onSubmit;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final availablePresets = presets.where(
      (preset) => !values.any(
        (value) => value.toLowerCase() == preset.toLowerCase(),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 150,
              child: TextField(
                controller: input,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: hintText,
                  isDense: true,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: 'افزودن',
                    onPressed: onSubmit,
                    icon: const Icon(Icons.add),
                  ),
                ),
                onSubmitted: (_) => onSubmit(),
                textInputAction: TextInputAction.done,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in availablePresets)
                    ActionChip(
                      label: Text(preset, style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onAdd(preset),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (values.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final value in values)
                InputChip(
                  label: Text(value),
                  visualDensity: VisualDensity.compact,
                  onDeleted: () => onRemove(value),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CompactField extends StatelessWidget {
  const _CompactField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.numeric = false,
    this.integer = false,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool numeric;
  final bool integer;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: numeric
          ? TextInputType.numberWithOptions(decimal: !integer)
          : TextInputType.text,
      inputFormatters: numeric
          ? [
              FilteringTextInputFormatter.allow(
                RegExp(integer ? r'[0-9۰-۹٠-٩,٬]' : r'[0-9۰-۹٠-٩.,٫,٬]'),
              ),
            ]
          : null,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      ),
      onChanged: onChanged,
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 850) return const SizedBox.shrink();
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('رنگ')),
              Expanded(flex: 2, child: Text('سایز')),
              Expanded(flex: 2, child: Text('موجودی')),
              Expanded(flex: 2, child: Text('قیمت فروش')),
              Expanded(flex: 2, child: Text('قیمت خام')),
              Expanded(flex: 2, child: Text('تخفیف %')),
              Expanded(flex: 3, child: Text('بارکد')),
              SizedBox(width: 48),
            ],
          ),
        );
      },
    );
  }
}

class _VariantRowCard extends StatefulWidget {
  const _VariantRowCard({
    super.key,
    required this.row,
    required this.controller,
  });

  final VariantRowDraft row;
  final VariantMatrixController controller;

  @override
  State<_VariantRowCard> createState() => _VariantRowCardState();
}

class _VariantRowCardState extends State<_VariantRowCard> {
  late final TextEditingController _color;
  late final TextEditingController _size;
  late final TextEditingController _quantity;
  late final TextEditingController _price;
  late final TextEditingController _rawPrice;
  late final TextEditingController _discount;
  late int _lastBulkRevision;

  @override
  void initState() {
    super.initState();
    _lastBulkRevision = widget.controller.bulkRevision;
    widget.controller.addListener(_onBulkChange);
    final row = widget.row;
    _color = TextEditingController(text: row.color);
    _size = TextEditingController(text: row.size);
    _quantity = TextEditingController(text: row.quantity.toString());
    _price = TextEditingController(
      text: row.price == 0 ? '' : _format(row.price),
    );
    _rawPrice = TextEditingController(
      text: row.rawPrice == 0 ? '' : _format(row.rawPrice),
    );
    _discount = TextEditingController(
      text: row.discount == 0 ? '' : _format(row.discount),
    );
  }

  String _format(num value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toString();

  @override
  void dispose() {
    widget.controller.removeListener(_onBulkChange);
    _color.dispose();
    _size.dispose();
    _quantity.dispose();
    _price.dispose();
    _rawPrice.dispose();
    _discount.dispose();
    super.dispose();
  }

  void _onBulkChange() {
    if (_lastBulkRevision == widget.controller.bulkRevision) return;
    _lastBulkRevision = widget.controller.bulkRevision;
    final row = widget.row;
    _quantity.text = row.quantity.toString();
    _price.text = row.price == 0 ? '' : _format(row.price);
    _rawPrice.text = row.rawPrice == 0 ? '' : _format(row.rawPrice);
    _discount.text = row.discount == 0 ? '' : _format(row.discount);
  }

  void _changeQuantity(int value) {
    final next = value.clamp(0, 1000000);
    widget.row.quantity = next;
    _quantity.text = next.toString();
    widget.controller.changeNotified();
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final controller = widget.controller;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: row.isExisting ? Colors.white : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: row.isExisting ? Colors.grey.shade300 : Colors.teal.shade200,
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 120,
            child: TextField(
              controller: _color,
              decoration: const InputDecoration(
                labelText: 'رنگ',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                row.color = value;
                controller.changeNotified();
              },
            ),
          ),
          SizedBox(
            width: 90,
            child: TextField(
              controller: _size,
              decoration: const InputDecoration(
                labelText: 'سایز',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                row.size = value;
                controller.changeNotified();
              },
            ),
          ),
          SizedBox(
            width: 138,
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _changeQuantity(row.quantity - 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Expanded(
                  child: TextField(
                    controller: _quantity,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'موجودی',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      final parsed = parseInteger(value);
                      if (parsed != null && parsed >= 0) {
                        row.quantity = parsed;
                        controller.changeNotified();
                      }
                    },
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _changeQuantity(row.quantity + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _price,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'قیمت فروش',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                row.price = parseNumber(value) ?? 0;
                controller.changeNotified();
              },
            ),
          ),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _rawPrice,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'قیمت خام',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                row.rawPrice = parseNumber(value) ?? 0;
                controller.changeNotified();
              },
            ),
          ),
          SizedBox(
            width: 90,
            child: TextField(
              controller: _discount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'تخفیف %',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                row.discount = parseNumber(value) ?? 0;
                controller.changeNotified();
              },
            ),
          ),
          SizedBox(
            width: 190,
            child: Row(
              children: [
                Expanded(
                  child: Tooltip(
                    message: 'بارکد این ترکیب',
                    child: SelectableText(
                      row.barcode.isEmpty ? 'بدون بارکد' : row.barcode,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color:
                            row.barcode.isEmpty ? Colors.red : Colors.black87,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'کپی بارکد',
                  visualDensity: VisualDensity.compact,
                  onPressed: row.barcode.isEmpty
                      ? null
                      : () {
                          Clipboard.setData(
                            ClipboardData(text: row.barcode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('بارکد کپی شد'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                  icon: const Icon(Icons.copy, size: 16),
                ),
                IconButton(
                  tooltip: 'ساخت بارکد جدید',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => controller.regenerateBarcode(row),
                  icon: const Icon(Icons.refresh, size: 16),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'حذف این ترکیب',
            onPressed: () => controller.removeRow(row),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}
