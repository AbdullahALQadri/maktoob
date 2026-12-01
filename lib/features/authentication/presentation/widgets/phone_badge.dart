import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Phone display badge widget.
class PhoneBadge extends StatelessWidget {
  final String phone;

  const PhoneBadge({super.key, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.primaryWash,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        phone,
        textDirection: TextDirection.ltr,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.primaryText),
      ),
    );
  }
}
