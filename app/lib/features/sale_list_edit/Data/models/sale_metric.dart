import 'package:app/features/sale_list_edit/Domain/entities/sale_metric.dart';

class SalesEntryModel extends SalesEntryEntity{
  SalesEntryModel({
    super.date,
    super.total,
  });



  factory SalesEntryModel.fromJson(Map<String, dynamic> json, {bool isMonthly = false}) {
    final rawDate = isMonthly ? json['month'] : json['day'];
    return SalesEntryModel(
      date: DateTime.parse(rawDate),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class SalesReportModel extends SalesReportEntity {
  SalesReportModel({
    super.totalAmount,
    super.totalAmountRaw,
    super.totalAmountPaid,
    //value of hole products:
    super.sumRawPriceItems,
    super.sumPriceItems,
    super.reportList
  });
  
}
