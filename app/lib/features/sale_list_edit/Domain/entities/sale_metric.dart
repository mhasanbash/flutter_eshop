class SalesEntryEntity{
  DateTime? date;
  double? total;
  
  SalesEntryEntity({
    this.date, 
    this.total
    });
}

class SalesReportEntity {
  double? totalAmount;
  double? totalAmountRaw;
  double? totalAmountPaid;
  //value of hole products:
  double? sumRawPriceItems;
  double? sumPriceItems;
  List<SalesEntryEntity>? reportList;

  SalesReportEntity({
    this.totalAmount,
    this.totalAmountRaw,
    this.totalAmountPaid,
    this.sumRawPriceItems,
    this.sumPriceItems,
    this.reportList
  });
}