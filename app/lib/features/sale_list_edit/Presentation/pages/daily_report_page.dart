import 'package:app/core/utils/numbers.dart';
import 'package:app/core/widgets/jalali_date_picker.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_day_orders.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_orderid.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:share_plus/share_plus.dart';

class DailyProductSale {
  DailyProductSale(this.name);

  final String name;
  int quantity = 0;
  double revenue = 0;
  double discount = 0;
  double cost = 0;

  double get profit => revenue - cost;
}

class DailyReportData {
  DailyReportData(this.orders);

  final List<OrderEntity> orders;
  final Map<String, DailyProductSale> products = {};
  final List<String> warnings = [];

  int itemCount = 0;
  int cashOrders = 0;
  int creditOrders = 0;
  double gross = 0;
  double sales = 0;
  double paid = 0;
  double discount = 0;
  double cost = 0;
  double itemsRevenue = 0;
  double itemsCost = 0;

  double get remaining {
    final value = sales - paid;
    return value < 0 ? 0 : value;
  }

  // Order-level cost is written on every checkout, so prefer it for the
  // grand total (item reads can partially fail); item cost drives the
  // per-product breakdown.
  double get profit => sales - (cost > 0 ? cost : itemsCost);

  List<DailyProductSale> get sortedProducts {
    final list = products.values.toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
    return list;
  }
}

class DailyReportPage extends StatefulWidget {
  const DailyReportPage({super.key});

  @override
  State<DailyReportPage> createState() => _DailyReportPageState();
}

class _DailyReportPageState extends State<DailyReportPage> {
  late Jalali _date;
  DailyReportData? _report;
  bool _loading = true;
  String _status = 'در حال آماده‌سازی...';
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _date = Jalali.now();
    _load();
  }

  String get _dateString =>
      '${_date.year}/${_date.month.toString().padLeft(2, '0')}/${_date.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showJalaliDatePicker(
      context,
      initialDate: _date,
      firstDate: Jalali(1395, 1),
      lastDate: Jalali.now(),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
    await _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
      _status = 'دریافت سفارش‌های $_dateString ...';
    });

    try {
      final orders = await sl<GetDayOrdersUseCase>()(params: _dateString);
      if (!mounted || requestId != _requestId) return;

      final data = DailyReportData(orders);
      for (final order in orders) {
        data.gross += order.amount_raw ?? 0;
        data.sales += order.amount ?? 0;
        data.paid += order.amount_paid ?? 0;
        data.cost += order.cost_raw ?? 0;
        if (order.status == 'f') {
          data.creditOrders++;
        } else {
          data.cashOrders++;
        }
      }
      data.discount = data.gross - data.sales;

      final ordersWithId =
          orders.where((order) => order.id != null).toList(growable: false);
      const chunkSize = 4;
      var done = 0;
      for (var start = 0; start < ordersWithId.length; start += chunkSize) {
        final chunk = ordersWithId.sublist(
          start,
          (start + chunkSize).clamp(0, ordersWithId.length),
        );
        await Future.wait(
          chunk.map((order) async {
            try {
              final items = await sl<GetItemsByOrderIdUseCase>()(
                params: order.id,
              );
              for (final item in items) {
                final name = (item.name ?? '').trim();
                final key = name.isEmpty ? 'کالای بدون نام' : name;
                final sale = data.products.putIfAbsent(
                  key,
                  () => DailyProductSale(key),
                );
                final count = item.count ?? 0;
                final price = item.selling_price ?? 0;
                final itemDiscount = item.discount ?? 0;
                final raw = item.raw_price ?? 0;
                final gross = price * count;
                final net = gross * (1 - itemDiscount / 100);
                sale.quantity += count;
                sale.revenue += net;
                sale.discount += gross - net;
                sale.cost += raw * count;
                data.itemsRevenue += net;
                data.itemsCost += raw * count;
                data.itemCount += count;
              }
            } catch (_) {
              data.warnings.add(
                'اقلام سفارش ${order.ordercode ?? order.id} دریافت نشد.',
              );
            }
          }),
        );
        done += chunk.length;
        if (!mounted || requestId != _requestId) return;
        setState(() {
          _status = 'محاسبه اقلام: $done از ${ordersWithId.length} سفارش...';
        });
      }

      if (!mounted || requestId != _requestId) return;
      setState(() {
        _report = data;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  String _statusLabel(String? status) {
    if (status == 'f') return 'قسطی';
    if (status == 't') return 'نقدی';
    return status ?? '-';
  }

  String _orderTime(String? utcString) {
    if (utcString == null || utcString.isEmpty) return '-';
    try {
      final local = DateTime.parse(utcString).toLocal();
      final jalali = Jalali.fromDateTime(local);
      return '${jalali.hour.toString().padLeft(2, '0')}:'
          '${jalali.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }

  Future<void> _share() async {
    final report = _report;
    if (report == null) return;
    final buffer = StringBuffer()
      ..writeln('گزارش پایان روز — فروشگاه خلیج فارس')
      ..writeln('تاریخ: $_dateString')
      ..writeln('تعداد سفارش: ${report.orders.length}')
      ..writeln('تعداد کالای فروخته‌شده: ${report.itemCount}')
      ..writeln('جمع فروش (پس از تخفیف): ${formatMoney(report.sales)} تومان')
      ..writeln('تخفیف کل: ${formatMoney(report.discount)} تومان')
      ..writeln('دریافت‌شده: ${formatMoney(report.paid)} تومان')
      ..writeln('مانده (قسطی): ${formatMoney(report.remaining)} تومان')
      ..writeln('سود تقریبی: ${formatMoney(report.profit)} تومان')
      ..writeln('')
      ..writeln('فروش به تفکیک کالا:');
    for (final product in report.sortedProducts.take(100)) {
      buffer.writeln(
        '• ${product.name}: ${product.quantity} عدد — '
        '${formatMoney(product.revenue)} تومان',
      );
    }
    await Share.share(buffer.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          if (_loading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(_status, style: const TextStyle(fontSize: 12)),
          ],
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.account_balance_wallet_outlined,
                color: Colors.teal),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'گزارش پایان روز',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _loading ? null : _pickDate,
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(_dateString),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'به‌روزرسانی',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'اشتراک‌گذاری گزارش',
              onPressed: _report == null ? null : _share,
              icon: const Icon(Icons.share),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_error != null) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48, color: Colors.orange),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('تلاش دوباره'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final report = _report;
    if (report == null) return const SizedBox.shrink();

    return ListView(
      children: [
        if (report.warnings.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Text(
              'برخی سفارش‌ها کامل خوانده نشدند؛ جمع‌ها ممکن است کمی کمتر باشند:\n'
              '${report.warnings.take(3).join('\n')}',
              style: const TextStyle(fontSize: 11, color: Colors.deepOrange),
            ),
          ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _KpiCard(
              label: 'فروش روز',
              value: '${formatMoney(report.sales)} ت',
              icon: Icons.payments_outlined,
              color: Colors.teal,
            ),
            _KpiCard(
              label: 'دریافت‌شده',
              value: '${formatMoney(report.paid)} ت',
              icon: Icons.savings_outlined,
              color: Colors.green,
            ),
            _KpiCard(
              label: 'مانده قسطی',
              value: '${formatMoney(report.remaining)} ت',
              icon: Icons.pending_actions_outlined,
              color: Colors.orange,
            ),
            _KpiCard(
              label: 'تعداد کالا',
              value: '${report.itemCount} عدد',
              icon: Icons.inventory_2_outlined,
              color: Colors.blue,
            ),
            _KpiCard(
              label: 'سفارش‌ها',
              value:
                  '${report.orders.length} (${report.cashOrders} نقدی / ${report.creditOrders} قسطی)',
              icon: Icons.receipt_long_outlined,
              color: Colors.indigo,
            ),
            _KpiCard(
              label: 'سود تقریبی',
              value: '${formatMoney(report.profit)} ت',
              icon: Icons.trending_up,
              color: Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildProductTable(report),
        const SizedBox(height: 12),
        _buildOrders(report),
      ],
    );
  }

  Widget _buildProductTable(DailyReportData report) {
    final products = report.sortedProducts;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.bar_chart, color: Colors.teal),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'فروش به تفکیک کالا',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${products.length} کالا',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
            const Divider(),
            if (products.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'برای این تاریخ فروشی ثبت نشده است.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              )
            else ...[
              const _ProductHeaderRow(),
              ...products.take(200).map((product) => _ProductRow(
                    product: product,
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrders(DailyReportData report) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: const Icon(Icons.receipt_long, color: Colors.teal),
        title: Text(
          'سفارش‌های روز (${report.orders.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          if (report.orders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('سفارشی ثبت نشده است.'),
            )
          else
            ...report.orders.map(
              (order) => ListTile(
                dense: true,
                leading: Text(
                  _orderTime(order.created_at),
                  style: const TextStyle(fontSize: 11),
                ),
                title: Text(
                  '${order.ordercode ?? '#${order.id}'} • ${order.customer_phone ?? 'بدون شماره'}',
                  style: const TextStyle(fontSize: 12),
                ),
                subtitle: Text(
                  '${_statusLabel(order.status)} • '
                  'پرداخت: ${formatMoney(order.amount_paid ?? 0)} از ${formatMoney(order.amount ?? 0)}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Text(
                  '${formatMoney(order.amount ?? 0)} ت',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style:
                          const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductHeaderRow extends StatelessWidget {
  const _ProductHeaderRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text('کالا')),
          SizedBox(
            width: 70,
            child: Text('تعداد', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 120,
            child: Text('فروش', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 120,
            child: Text('سود', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final DailyProductSale product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              product.name,
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              '${product.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(
              formatMoney(product.revenue),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(
              formatMoney(product.profit),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: product.profit >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
