import 'dart:async';

import 'package:app/core/utils/numbers.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_barcode.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_order_detail/order_detail_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/cart/cart_store.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/sale_dialogs.dart';
import 'package:app/injection_container.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The point-of-sale screen.
///
/// Design goals (from shopkeeper feedback): one barcode box that works with a
/// hardware scanner, no dialog dance for every item, visible totals at all
/// times, and an invoice that survives a crash or an app restart.
class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final TextEditingController _barcode = TextEditingController();
  final FocusNode _barcodeFocus = FocusNode();
  final TextEditingController _discount = TextEditingController();
  final TextEditingController _paid = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final AudioPlayer _player = AudioPlayer();

  final List<CartLine> _lines = [];

  String _status = 't';
  double _extraDiscount = 0;
  double _paidAmount = 0;
  bool _busy = false;
  bool _loading = true;
  bool _restored = false;
  String? _lastAdded;
  Timer? _persistTimer;

  /// A handheld scanner can send several barcodes while one lookup is still
  /// running. Queue them instead of dropping scans.
  final List<String> _pendingScans = [];

  double get _gross => _lines.fold(0.0, (sum, line) => sum + line.gross);

  double get _itemsDiscount =>
      _lines.fold(0.0, (sum, line) => sum + line.itemDiscount);

  double get _rawTotal => _lines.fold(0.0, (sum, line) => sum + line.rawTotal);

  double get _payable {
    final value = _gross - _itemsDiscount - _extraDiscount;
    return value < 0 ? 0 : value;
  }

  int get _pieceCount => _lines.fold(0, (sum, line) => sum + line.quantity);

  @override
  void initState() {
    super.initState();
    _discount.addListener(_onDiscountChanged);
    _paid.addListener(_onPaidChanged);
    _phone.addListener(_onMetaChanged);
    _loadSavedInvoice();
  }

  @override
  void dispose() {
    _persistTimer?.cancel();
    _persist();
    _barcode.dispose();
    _barcodeFocus.dispose();
    _discount.dispose();
    _paid.dispose();
    _phone.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadSavedInvoice() async {
    final lines = await CartStore.loadCart();
    final meta = await CartStore.loadMeta();
    if (!mounted) return;
    setState(() {
      _lines
        ..clear()
        ..addAll(lines);
      _phone.text = (meta['phone'] ?? '').toString();
      _status = meta['status'] == 'f' ? 'f' : 't';
      _extraDiscount = (meta['extra_discount'] as num?)?.toDouble() ?? 0;
      _paidAmount = (meta['paid'] as num?)?.toDouble() ?? 0;
      if (_extraDiscount > 0) {
        _discount.text = _extraDiscount.toStringAsFixed(0);
      }
      if (_paidAmount > 0) {
        _paid.text = _paidAmount.toStringAsFixed(0);
      }
      _restored = lines.isNotEmpty;
      _loading = false;
    });
  }

  void _onDiscountChanged() {
    final value = parseNumber(_discount.text) ?? 0;
    setState(() => _extraDiscount = value < 0 ? 0 : value);
    _schedulePersist();
  }

  void _onPaidChanged() {
    final value = parseNumber(_paid.text) ?? 0;
    setState(() => _paidAmount = value < 0 ? 0 : value);
    _schedulePersist();
  }

  void _onMetaChanged() {
    _schedulePersist();
  }

  void _schedulePersist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 250), _persist);
  }

  Future<void> _persist() async {
    // Capture synchronously: this is also called from dispose(), after the
    // text controllers are gone.
    final phone = _phone.text;
    final status = _status;
    final discount = _extraDiscount;
    final paid = _paidAmount;
    final lines = _lines.map((line) => line.toJson()).toList();
    try {
      await CartStore.saveCart(
        lines.map((json) => CartLine.fromJson(json)).toList(),
      );
      await CartStore.saveMeta(
        phone: phone,
        status: status,
        extraDiscount: discount,
        paid: paid,
      );
    } catch (_) {
      // Persistence must never break a sale.
    }
  }

  Future<void> _beep() async {
    try {
      await _player.stop();
      await _player.play(AssetSource('beep.mp3'));
    } catch (_) {}
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.redAccent : null,
        duration: Duration(seconds: error ? 4 : 2),
      ),
    );
  }

  Future<void> _addByBarcode([String? rawCode]) async {
    final code = toEnglishDigits(rawCode ?? _barcode.text).trim();
    if (_busy) {
      if (code.isNotEmpty) {
        _pendingScans.add(code);
        _barcode.clear();
      }
      return;
    }
    if (code.isEmpty) {
      _barcodeFocus.requestFocus();
      return;
    }

    setState(() => _busy = true);
    try {
      final item = await sl<GetItemUseCase>()(params: code);
      _addItem(item, barcode: code);
      _barcode.clear();
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
      _barcode.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _barcode.text.length,
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _barcodeFocus.requestFocus();
        if (_pendingScans.isNotEmpty) {
          final next = _pendingScans.removeAt(0);
          scheduleMicrotask(() => _addByBarcode(next));
        }
      }
    }
  }

  void _addItem(OrderItemEntity item, {String barcode = ''}) {
    final inventoryItem = item.inventoryItem;
    if (inventoryItem == null) {
      _showMessage('این کالا قابل فروش نیست (شناسه موجودی ندارد).',
          error: true);
      return;
    }
    final maxQuantity = item.max_count ?? 0;
    if (maxQuantity <= 0) {
      _showMessage('«${item.name ?? 'کالا'}» موجود نیست.', error: true);
      _beep();
      return;
    }

    final existing = _lines.where(
      (line) => line.inventoryItem == inventoryItem,
    );
    if (existing.isNotEmpty) {
      final line = existing.first;
      if (line.quantity < line.maxQuantity) {
        setState(() {
          line.quantity++;
          _lastAdded = '${line.name} (${line.quantity})';
        });
      } else {
        _showMessage(
          'موجودی «${line.name}» فقط ${line.maxQuantity} عدد است.',
          error: true,
        );
      }
    } else {
      setState(() {
        _lines.add(
          CartLine(
            inventoryItem: inventoryItem,
            name: item.name ?? 'کالا',
            type: item.type ?? '',
            sellingPrice: item.selling_price ?? 0,
            rawPrice: item.raw_price ?? 0,
            discount: item.discount ?? 0,
            quantity: 1,
            maxQuantity: maxQuantity,
            barcode: barcode,
          ),
        );
        _lastAdded = '${item.name ?? 'کالا'} / ${item.type ?? ''}';
      });
    }

    _beep();
    _schedulePersist();
    _barcodeFocus.requestFocus();
  }

  void _changeQuantity(CartLine line, int delta) {
    if (line.maxQuantity <= 0) return;
    setState(() {
      final next = line.quantity + delta;
      if (next <= 0) {
        _lines.remove(line);
      } else if (next > line.maxQuantity) {
        _showMessage(
          'بیشتر از موجودی (${line.maxQuantity}) نمی‌شود.',
          error: true,
        );
      } else {
        line.quantity = next;
      }
    });
    _schedulePersist();
  }

  void _setQuantity(CartLine line, int value) {
    if (line.maxQuantity <= 0) return;
    final next = value.clamp(1, line.maxQuantity);
    setState(() => line.quantity = next);
    _schedulePersist();
  }

  void _removeLine(CartLine line) {
    setState(() => _lines.remove(line));
    _schedulePersist();
  }

  Future<void> _clearInvoice() async {
    if (_lines.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فاکتور جدید'),
        content: const Text(
          'فاکتور فعلی پاک شود؟ (فروش ثبت نشده از بین می‌رود)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('خیر'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'پاک شود',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _lines.clear();
      _discount.clear();
      _extraDiscount = 0;
      _paid.clear();
      _paidAmount = 0;
      _lastAdded = null;
      _restored = false;
    });
    await CartStore.clear();
  }

  Future<void> _openSearch() async {
    final item = await showProductSearchDialog(context);
    if (!mounted || item == null) return;
    _addItem(item);
  }

  Future<void> _openScanner() async {
    final code = await showScanBarcodeDialog(context);
    if (!mounted || code == null) return;
    await _addByBarcode(code);
  }

  Future<void> _checkout() async {
    if (_lines.isEmpty) {
      _showMessage('فاکتور خالی است.', error: true);
      return;
    }
    if (_extraDiscount > _gross - _itemsDiscount) {
      _showMessage('تخفیف بیشتر از مبلغ فاکتور است.', error: true);
      return;
    }

    final phone = _phone.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأیید ثبت فروش'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryRow(
                label: 'تعداد اقلام',
                value: '$_pieceCount عدد (${_lines.length} ردیف)',
              ),
              _SummaryRow(
                label: 'جمع کالا',
                value: '${formatMoney(_gross)} تومان',
              ),
              _SummaryRow(
                label: 'تخفیف',
                value: '${formatMoney(_itemsDiscount + _extraDiscount)} تومان',
              ),
              const Divider(),
              _SummaryRow(
                label: 'قابل پرداخت',
                value: '${formatMoney(_payable)} تومان',
                bold: true,
                color: Colors.teal,
              ),
              _SummaryRow(
                label: 'نوع فروش',
                value: _status == 't' ? 'نقدی' : 'قسطی',
              ),
              if (_status == 'f')
                _SummaryRow(
                  label: 'پرداخت‌شده',
                  value: '${formatMoney(_paidAmount)} تومان',
                ),
              _SummaryRow(
                label: 'مشتری',
                value: phone.isEmpty ? 'بدون شماره' : phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('بازبینی'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.check),
            label: const Text('ثبت نهایی'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) await _submitOrder(phone);
  }

  Future<void> _submitOrder(String phone) async {
    _persistTimer?.cancel();
    setState(() => _busy = true);
    final createdAt = DateTime.now().toUtc().toIso8601String();
    final order = OrderEntity(
      created_at: createdAt,
      modified_at: createdAt,
      amount_raw: _gross,
      amount: _payable,
      amount_paid:
          _status == 't' ? _payable : _paidAmount.clamp(0, _payable).toDouble(),
      cost_raw: _rawTotal,
      status: _status,
      customer_phone: phone.isEmpty ? 'بدون شماره' : phone,
      description: '',
      is_online: false,
      online_status: '',
    );
    final items = _lines
        .map(
          (line) => OrderItemEntity(
            inventoryItem: line.inventoryItem,
            name: line.name,
            type: line.type,
            count: line.quantity,
            max_count: line.maxQuantity,
            selling_price: line.sellingPrice,
            raw_price: line.rawPrice,
            discount: line.discount,
          ),
        )
        .toList();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 16),
            Expanded(child: Text('در حال ثبت فروش...')),
          ],
        ),
      ),
    );

    final bloc = sl<OrderDetailBloc>();
    var success = false;
    var failureMessage = 'ثبت فروش ناموفق بود.';

    try {
      final outcome = bloc.stream
          .firstWhere(
            (state) => state is OrderDetailDone || state is ErrorDetailState,
          )
          .timeout(const Duration(seconds: 90));
      bloc.add(AddOrderDeatil(order, items));
      final state = await outcome;
      if (state is OrderDetailDone) {
        success = true;
      } else if (state is ErrorDetailState) {
        failureMessage = state.message;
      }
    } on TimeoutException {
      failureMessage =
          'سرور پاسخ نداد. فروش ممکن است ثبت شده باشد؛ گزارش امروز را بررسی کنید.';
    } catch (error) {
      failureMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      await bloc.close();
      if (mounted) Navigator.of(context).pop(); // progress dialog
      if (mounted) setState(() => _busy = false);
    }

    if (!mounted) return;

    if (success) {
      final paidTotal = _payable;
      await CartStore.clear();
      if (!mounted) return;
      setState(() {
        _lines.clear();
        _discount.clear();
        _extraDiscount = 0;
        _paid.clear();
        _paidAmount = 0;
        _lastAdded = null;
        _restored = false;
      });
      await _beep();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('فروش ثبت شد'),
            ],
          ),
          content: Text(
            'مبلغ ${formatMoney(paidTotal)} تومان ثبت شد.\n'
            'موجودی انبار به‌صورت خودکار کاهش یافت.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('فاکتور بعدی'),
            ),
          ],
        ),
      );
      _barcodeFocus.requestFocus();
    } else {
      _showMessage(
        '$failureMessage\n'
        'فاکتور شما حفظ شده است. قبل از تلاش دوباره، گزارش امروز را بررسی کنید تا سفارش تکراری ثبت نشود.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _buildBarcodeBar(),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 950;
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: _buildCartCard()),
                      const SizedBox(width: 12),
                      SizedBox(width: 360, child: _buildSummaryCard()),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(child: _buildCartCard()),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: constraints.maxHeight * 0.48,
                      child: SingleChildScrollView(child: _buildSummaryCard()),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeBar() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _barcode,
                    focusNode: _barcodeFocus,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'بارکد کالا',
                      hintText: 'بارکد را اسکن کنید یا تایپ کرده و Enter بزنید',
                      prefixIcon: Icon(Icons.qr_code_2),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (value) => _addByBarcode(value),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'افزودن با بارکد',
                  onPressed: _busy ? null : () => _addByBarcode(),
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add_shopping_cart),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _openScanner,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('اسکن'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _openSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('جست‌وجوی کالا'),
                ),
              ],
            ),
            if (_lastAdded != null || _restored) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 15, color: Colors.teal),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _restored
                          ? 'فاکتور نیمه‌کاره قبلی بازیابی شد.'
                          : 'آخرین افزوده: $_lastAdded',
                      style: const TextStyle(fontSize: 11, color: Colors.teal),
                    ),
                  ),
                  if (_restored)
                    TextButton(
                      onPressed: () => setState(() => _restored = false),
                      child: const Text('باشه', style: TextStyle(fontSize: 11)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCartCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_long, color: Colors.teal),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'اقلام فاکتور',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '$_pieceCount عدد • ${_lines.length} ردیف',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _lines.isEmpty ? null : _clearInvoice,
                  icon: const Icon(Icons.delete_sweep, size: 18),
                  label: const Text('فاکتور جدید'),
                ),
              ],
            ),
            const Divider(height: 12),
            Expanded(
              child: _lines.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_scanner,
                              size: 52, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'بارکد کالا را اسکن کنید تا فاکتور شروع شود',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    )
                  : Scrollbar(
                      thumbVisibility: true,
                      child: ListView.separated(
                        itemCount: _lines.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final line = _lines[index];
                          return _CartLineTile(
                            key: ValueKey(line.inventoryItem),
                            line: line,
                            onMinus: () => _changeQuantity(line, -1),
                            onPlus: () => _changeQuantity(line, 1),
                            onRemove: () => _removeLine(line),
                            onQuantityEdited: (value) =>
                                _setQuantity(line, value),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'خلاصه فروش',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _SummaryRow(
              label: 'جمع کالا',
              value: '${formatMoney(_gross)} تومان',
            ),
            _SummaryRow(
              label: 'تخفیف اقلام',
              value: '${formatMoney(_itemsDiscount)} تومان',
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _discount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'تخفیف اضافه (تومان)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const Text(
                    'قابل پرداخت',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    '${formatMoney(_payable)} تومان',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'شماره مشتری (اختیاری)',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.phone, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('نقدی'),
                  selected: _status == 't',
                  onSelected: (_) {
                    setState(() => _status = 't');
                    _schedulePersist();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('قسطی'),
                  selected: _status == 'f',
                  onSelected: (_) {
                    setState(() => _status = 'f');
                    _schedulePersist();
                  },
                ),
              ],
            ),
            if (_status == 'f') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _paid,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'مبلغ پرداخت‌شده (تومان)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _lines.isEmpty || _busy ? null : _checkout,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.teal,
              ),
              icon: const Icon(Icons.point_of_sale),
              label: const Text(
                'ثبت فروش',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'فاکتور بعد از هر تغییر به‌صورت خودکار ذخیره می‌شود؛ با بسته شدن برنامه از بین نمی‌رود.',
              style: TextStyle(fontSize: 10, color: Colors.black45),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 14 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _CartLineTile extends StatefulWidget {
  const _CartLineTile({
    super.key,
    required this.line,
    required this.onMinus,
    required this.onPlus,
    required this.onRemove,
    required this.onQuantityEdited,
  });

  final CartLine line;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityEdited;

  @override
  State<_CartLineTile> createState() => _CartLineTileState();
}

class _CartLineTileState extends State<_CartLineTile> {
  late final TextEditingController _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = TextEditingController(text: widget.line.quantity.toString());
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _syncText() {
    _quantity.text = widget.line.quantity.toString();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${line.type.isEmpty ? 'بدون رنگ/سایز' : line.type} • موجودی ${line.maxQuantity}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: Text(
              '${formatMoney(line.sellingPrice)} تومان',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          SizedBox(
            width: 154,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'کمتر',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    widget.onMinus();
                    _syncText();
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                SizedBox(
                  width: 48,
                  child: TextField(
                    controller: _quantity,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    ),
                    onSubmitted: (value) {
                      final parsed = parseInteger(value);
                      if (parsed != null) {
                        widget.onQuantityEdited(parsed);
                      }
                      setState(_syncText);
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'بیشتر',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    widget.onPlus();
                    _syncText();
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 130,
            child: Text(
              '${formatMoney(line.total)} تومان',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
          IconButton(
            tooltip: 'حذف از فاکتور',
            color: Colors.redAccent,
            onPressed: widget.onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
