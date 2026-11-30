import '../../domain/entities/invoice.dart';

/// Reading and writing a [InvoiceLineItem] as the API sends it.
extension InvoiceLineItemJson on InvoiceLineItem {
  static InvoiceLineItem fromJson(Map<String, dynamic> json) {
    return InvoiceLineItem(
      description: json['description'] as String,
      descriptionAr: json['description_ar'] as String? ?? json['description'] as String,
      amount: _parseNum(json['amount']),
      quantity: _parseInt(json['quantity']) ?? 1,
    );
  }

  /// Parse number from various formats (String or num)
  static double _parseNum(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Parse integer from various formats (String or int)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'description_ar': descriptionAr,
      'amount': amount,
      'quantity': quantity,
    };
  }
}

/// Reading and writing a [InvoiceSummary] as the API sends it.
extension InvoiceSummaryJson on InvoiceSummary {
  /// Create from JSON response
  static InvoiceSummary fromJson(Map<String, dynamic> json) {
    return InvoiceSummary(
      invoiceNumber: json['invoice_number'] as String?,
      basePrice: _parseNum(json['base_price']),
      servicesTotal: _parseNum(json['services_total']),
      templateFee: _parseNum(json['template_fee']),
      discount: _parseNum(json['discount']),
      totalPrice: _parseNum(json['total_price'] ?? json['total']),
      taxRate: _parseNum(json['tax_rate']),
      taxAmount: _parseNum(json['tax_amount']),
      lineItems: (json['line_items'] as List<dynamic>?)
              ?.map((e) => InvoiceLineItemJson.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      eventName: json['event_name'] as String?,
      packageName: json['package_name'] as String?,
      guestCount: _parseInt(json['guest_count']),
    );
  }

  /// Parse number from various formats (String or num)
  static double _parseNum(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Parse integer from various formats (String or int)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      'base_price': basePrice,
      'services_total': servicesTotal,
      'template_fee': templateFee,
      'discount': discount,
      'total_price': totalPrice,
      'line_items': lineItems.map((e) => e.toJson()).toList(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (eventName != null) 'event_name': eventName,
      if (packageName != null) 'package_name': packageName,
      if (guestCount != null) 'guest_count': guestCount,
    };
  }
}
