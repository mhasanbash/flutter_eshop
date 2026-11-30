import 'package:app/features/sale_list_edit/Domain/entities/sale_metric.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_sales/sales_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ReportChart extends StatefulWidget {
  ReportChart({super.key});

  @override
  State<ReportChart> createState() => _ReportChart();
}
class _ReportChart extends State<ReportChart> {
  String type = "day";

  @override
  void initState() {
    super.initState();
  }

  void _onTypeChange(String newType) {
    setState(() {
      type = newType;
    });
    sl<SaleBloc>().add(GetSaleReport(newType));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(color: Colors.white),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text("روزانه"),
                  selected: type == "day",
                  onSelected: (val) => _onTypeChange("day"),
                ),
                ChoiceChip(
                  label: const Text("ماهانه"),
                  selected: type == "month",
                  onSelected: (val) => _onTypeChange("month"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocListener<SaleBloc, SaleState>(
                listener: (context, state) {
                  if (state is ErrorState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.redAccent,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: BlocBuilder<SaleBloc, SaleState>(
                  builder: (_, state) {
                    if (state is SaleLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is SaleDone) {
                      return ListReportChart(report: state.report!, type: type);
                    } else {
                      return ListReportChart(
                        report: SalesReportEntity(
                          sumPriceItems: 0,
                          sumRawPriceItems: 0,
                          totalAmount: 0,
                          totalAmountPaid: 0,
                          totalAmountRaw: 0,
                          reportList: [],
                        ),
                        type: type,
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      );
  }
}

class ListReportChart extends StatefulWidget {
  final SalesReportEntity? report;
  final String? type;
  const ListReportChart({super.key, this.report, this.type});
  

  @override
  State<ListReportChart> createState() => _ListReportChartState();
}

class _ListReportChartState extends State<ListReportChart> {
  @override
  Widget build(BuildContext context) {
    final reportList = widget.report!.reportList!;

    return Center(
      child: SingleChildScrollView( 
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "📊 نمودار فروش",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  AspectRatio(
                    aspectRatio: 1.6,
                    child: BarChart(
                      BarChartData(
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            axisNameWidget: const Text('تاریخ'),
                            sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            interval: 1,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              int index = value.toInt();
                              if (index >= 0 && index < reportList.length) {
                                final date = reportList[index].date;
                                final label = widget.type == 'month'
                                    ? DateFormat('MMM').format(date!)
                                    : DateFormat('MM/dd').format(date!);
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(label, style: const TextStyle(fontSize: 10)),
                                );
                              } else {
                                return const SizedBox.shrink();
                              }
                            },
                          )

                          ),
                          leftTitles: const AxisTitles(
                            axisNameWidget: Text('مبلغ'),
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                            ),
                          ),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(show: true),
                        barGroups: List.generate(reportList.length, (index) {
                          final entry = reportList[index];
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: entry.total!,
                                color: Colors.blue,
                                width: 18,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Sales statistics
                  Text("💰 مجموع فروش: ${widget.report!.totalAmount ?? 0} تومان"),
                  Text("🧾 مجموع خام: ${widget.report!.totalAmountRaw ?? 0} تومان"),
                  Text("✅ پرداخت شده: ${widget.report!.totalAmountPaid ?? 0} تومان"),
                  Text("📦 جمع قیمت خام انبار: ${widget.report!.sumRawPriceItems ?? 0} تومان"),
                  Text("🏷️ جمع قیمت فروش انبار: ${widget.report!.sumPriceItems ?? 0} تومان"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sales chart screen wired to the shared [SaleBloc].
class SalesChartPage extends StatelessWidget {
  const SalesChartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<SaleBloc>()..add(GetSaleReport('day')),
      child: ReportChart(),
    );
  }
}
