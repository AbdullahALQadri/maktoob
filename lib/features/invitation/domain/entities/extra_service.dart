import 'package:equatable/equatable.dart';

/// One level of a service ("4 hours / full day"), priced for the whole event.
class ExtraServiceOption extends Equatable {
  final int id;
  final String name;
  final String nameAr;
  final double price;
  final List<String> includes;
  final List<String> includesAr;

  const ExtraServiceOption({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.price,
    this.includes = const [],
    this.includesAr = const [],
  });

  @override
  List<Object?> get props => [id, name, nameAr, price, includes, includesAr];
}

/// Model for extra paid services related to event types
class ExtraService extends Equatable {
  final int id;
  final String name;
  final String nameAr;
  final String? description;
  final String? descriptionAr;
  final double price;
  final String? iconUrl;
  final int? eventTypeId;

  /// "What the service includes", one item per entry (admin writes one per line).
  final List<String> includes;
  final List<String> includesAr;

  /// Days ahead the service must be booked (0 = any time).
  final int leadTimeDays;

  /// Levels to choose from (empty = one price). [price] is then the "from" price.
  final List<ExtraServiceOption> options;

  /// The level the host picked (set on the copy kept in the selection).
  final int? selectedOptionId;

  const ExtraService({
    required this.id,
    required this.name,
    required this.nameAr,
    this.description,
    this.descriptionAr,
    required this.price,
    this.iconUrl,
    this.eventTypeId,
    this.includes = const [],
    this.includesAr = const [],
    this.leadTimeDays = 0,
    this.options = const [],
    this.selectedOptionId,
  });

  bool get hasLevels => options.length > 1;

  ExtraServiceOption? get selectedOption {
    if (options.isEmpty) return null;
    for (final o in options) {
      if (o.id == selectedOptionId) return o;
    }
    // Same default as the server: the cheapest level.
    return options.reduce((a, b) => b.price < a.price ? b : a);
  }

  /// What this service adds to the bill: the picked level's price, else the price.
  double get effectivePrice => selectedOption?.price ?? price;

  ExtraService copyWith({
    int? id,
    String? name,
    String? nameAr,
    String? description,
    String? descriptionAr,
    double? price,
    String? iconUrl,
    int? eventTypeId,
    int? selectedOptionId,
  }) {
    return ExtraService(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      price: price ?? this.price,
      iconUrl: iconUrl ?? this.iconUrl,
      eventTypeId: eventTypeId ?? this.eventTypeId,
      includes: includes,
      includesAr: includesAr,
      leadTimeDays: leadTimeDays,
      options: options,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        nameAr,
        description,
        descriptionAr,
        price,
        iconUrl,
        eventTypeId,
        includes,
        includesAr,
        leadTimeDays,
        options,
        selectedOptionId,
      ];
}
