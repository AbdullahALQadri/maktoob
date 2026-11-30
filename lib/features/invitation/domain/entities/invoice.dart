import 'package:equatable/equatable.dart';

/// Model for individual invoice line items
class InvoiceLineItem extends Equatable {
  final String description;
  final String descriptionAr;
  final double amount;
  final int quantity;

  const InvoiceLineItem({
    required this.description,
    required this.descriptionAr,
    required this.amount,
    this.quantity = 1,
  });

  double get total => amount * quantity;

  @override
  List<Object?> get props => [description, descriptionAr, amount, quantity];
}

/// Model for invoice summary
class InvoiceSummary extends Equatable {
  final String? invoiceNumber;
  final double basePrice;
  final double servicesTotal;
  final double templateFee;
  final double discount;
  final double totalPrice;

  /// Backend `tax_rate` (%) and `tax_amount`; the app never computes tax.
  final double taxRate;
  final double taxAmount;
  final List<InvoiceLineItem> lineItems;
  final DateTime? createdAt;
  final String? eventName;
  final String? packageName;
  final int? guestCount;

  const InvoiceSummary({
    this.invoiceNumber,
    required this.basePrice,
    required this.servicesTotal,
    this.templateFee = 0,
    this.discount = 0,
    required this.totalPrice,
    this.taxRate = 0,
    this.taxAmount = 0,
    required this.lineItems,
    this.createdAt,
    this.eventName,
    this.packageName,
    this.guestCount,
  });

  /// Calculate subtotal before discount
  double get subtotal => basePrice + servicesTotal + templateFee;

  /// Create empty invoice
  factory InvoiceSummary.empty() {
    return const InvoiceSummary(
      basePrice: 0,
      servicesTotal: 0,
      templateFee: 0,
      discount: 0,
      totalPrice: 0,
      lineItems: [],
    );
  }

  InvoiceSummary copyWith({
    String? invoiceNumber,
    double? basePrice,
    double? servicesTotal,
    double? templateFee,
    double? discount,
    double? totalPrice,
    List<InvoiceLineItem>? lineItems,
    DateTime? createdAt,
    String? eventName,
    String? packageName,
    int? guestCount,
  }) {
    return InvoiceSummary(
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      basePrice: basePrice ?? this.basePrice,
      servicesTotal: servicesTotal ?? this.servicesTotal,
      templateFee: templateFee ?? this.templateFee,
      discount: discount ?? this.discount,
      totalPrice: totalPrice ?? this.totalPrice,
      lineItems: lineItems ?? this.lineItems,
      createdAt: createdAt ?? this.createdAt,
      eventName: eventName ?? this.eventName,
      packageName: packageName ?? this.packageName,
      guestCount: guestCount ?? this.guestCount,
    );
  }

  @override
  List<Object?> get props => [
        invoiceNumber,
        basePrice,
        servicesTotal,
        templateFee,
        discount,
        totalPrice,
        lineItems,
        createdAt,
        eventName,
        packageName,
        guestCount,
      ];
}
