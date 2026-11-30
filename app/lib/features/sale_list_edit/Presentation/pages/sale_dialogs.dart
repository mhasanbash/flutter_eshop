import 'package:app/core/config/app_config.dart';
import 'dart:async';

import 'package:app/core/utils/numbers.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Returns the scanned barcode, or null when cancelled.
Future<String?> showScanBarcodeDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _ScanBarcodeDialog(),
  );
}

class _ScanBarcodeDialog extends StatefulWidget {
  const _ScanBarcodeDialog();

  @override
  State<_ScanBarcodeDialog> createState() => _ScanBarcodeDialogState();
}

class _ScanBarcodeDialogState extends State<_ScanBarcodeDialog> {
  final TextEditingController _manual = TextEditingController();
  late final MobileScannerController _scanner;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _scanner = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _manual.dispose();
    _scanner.dispose();
    super.dispose();
  }

  void _finish(String code) {
    if (_handled) return;
    final cleaned = code.trim();
    if (cleaned.isEmpty) return;
    _handled = true;
    try {
      _scanner.stop();
    } catch (_) {}
    Navigator.of(context).pop(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.qr_code_scanner, color: Colors.teal),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'اسکن بارکد کالا',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _manual,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'یا بارکد را تایپ کنید',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => _finish(_manual.text),
                    icon: const Icon(Icons.check),
                  ),
                ),
                onSubmitted: _finish,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 240,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _scanner,
                        onDetect: (capture) {
                          for (final barcode in capture.barcodes) {
                            final code = barcode.rawValue ?? '';
                            if (code.isNotEmpty) {
                              _finish(code);
                              return;
                            }
                          }
                        },
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          tooltip: 'چراغ',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                          ),
                          onPressed: () => _scanner.toggleTorch(),
                          icon: const Icon(Icons.flashlight_on,
                              color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'اگر دوربینی در دسترس نیست، بارکد را در کادر بالا تایپ و Enter بزنید.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets the shopkeeper find a product by name and add one of its variants
/// without a barcode.
Future<OrderItemEntity?> showProductSearchDialog(BuildContext context) {
  return showDialog<OrderItemEntity>(
    context: context,
    builder: (_) => const _ProductSearchDialog(),
  );
}

class _ProductSearchDialog extends StatefulWidget {
  const _ProductSearchDialog();

  @override
  State<_ProductSearchDialog> createState() => _ProductSearchDialogState();
}

class _ProductSearchDialogState extends State<_ProductSearchDialog> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  String? _error;
  List<ProductEntity> _products = [];
  ProductEntity? _selected;
  List<InventoryItemEntity>? _variants;
  bool _loadingVariants = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _runSearch);
  }

  Future<void> _runSearch() async {
    final query = _search.text.trim();
    if (query.isEmpty) {
      setState(() {
        _products = [];
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _selected = null;
      _variants = null;
    });
    try {
      final products = await sl<GetProductUseCase>()(params: [query, '']);
      if (!mounted) return;
      setState(() => _products = products);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'جست‌وجو ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectProduct(ProductEntity product) async {
    if (product.id == null) return;
    setState(() {
      _selected = product;
      _loadingVariants = true;
      _variants = null;
    });
    try {
      final variants =
          await sl<GetProductItemInvetoryUseCase>()(params: product.id!);
      if (!mounted) return;
      setState(() => _variants = variants);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'دریافت رنگ/سایزها ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _loadingVariants = false);
    }
  }

  void _pickVariant(InventoryItemEntity variant, ProductEntity product) {
    Navigator.of(context).pop(
      OrderItemEntity(
        inventoryItem: variant.id,
        name: product.name,
        type: '${variant.color ?? ''} / ${variant.size ?? ''}',
        selling_price: variant.price,
        raw_price: variant.raw_price,
        discount: variant.discount,
        count: 1,
        max_count: variant.shop_quantity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: size.width * 0.75,
        height: size.height * 0.8,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.search, color: Colors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selected == null
                          ? 'جست‌وجوی کالا'
                          : (_selected!.name ?? 'انتخاب رنگ/سایز'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_selected != null)
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _selected = null;
                        _variants = null;
                      }),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('بازگشت'),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_selected == null)
                TextField(
                  controller: _search,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'نام محصول',
                    hintText: 'حداقل ۲ حرف از نام محصول',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading || _loadingVariants) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_selected != null) {
      final variants = _variants ?? [];
      if (variants.isEmpty) {
        return const Center(
          child: Text('برای این محصول رنگ/سایز تعریف نشده است.'),
        );
      }
      return ListView.separated(
        itemCount: variants.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final variant = variants[index];
          final stock = variant.shop_quantity ?? 0;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  stock > 0 ? Colors.teal.shade50 : Colors.red.shade50,
              child: Icon(
                Icons.checkroom,
                color: stock > 0 ? Colors.teal : Colors.redAccent,
              ),
            ),
            title: Text(
              '${variant.color ?? 'بدون رنگ'} / ${variant.size ?? 'بدون سایز'}',
            ),
            subtitle: Text(
              'موجودی: $stock • قیمت: ${formatMoney(variant.price ?? 0)} تومان',
            ),
            trailing: stock <= 0
                ? const Text(
                    'ناموجود',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  )
                : FilledButton(
                    onPressed: () => _pickVariant(variant, _selected!),
                    child: const Text('افزودن'),
                  ),
            enabled: stock > 0,
            onTap: stock > 0 ? () => _pickVariant(variant, _selected!) : null,
          );
        },
      );
    }

    if (_products.isEmpty) {
      return const Center(
        child: Text(
          'نام محصول را بنویسید تا نتایج نمایش داده شود.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      itemCount: _products.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final product = _products[index];
        return ListTile(
          leading: SizedBox(
            width: 48,
            height: 48,
            child: product.image != null && product.image!.isNotEmpty
                ? Image.network(
                    '${sl<ConfigService>().baseUrl}/${product.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.checkroom),
                  )
                : const Icon(Icons.checkroom),
          ),
          title: Text(product.name ?? ''),
          subtitle: Text(
            '${formatMoney(product.price ?? 0)} تومان • موجود: ${product.is_available == true ? 'بله' : 'نامشخص'}',
          ),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => _selectProduct(product),
        );
      },
    );
  }
}
