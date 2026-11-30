import 'contact_picker_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/phone_normalizer.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../domain/entities/guest_info.dart';

part 'contact_picker_view.dart';

class ContactPickerWidget extends StatefulWidget {
  final List<GuestInfo> previouslySelected;
  final Function(List<GuestInfo>) onContactsSelected;

  const ContactPickerWidget({
    super.key,
    required this.previouslySelected,
    required this.onContactsSelected,
  });

  @override
  State<ContactPickerWidget> createState() => _ContactPickerWidgetState();
}

class _ContactPickerWidgetState extends State<ContactPickerWidget> {
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  final Set<String> _selectedPhones = {};
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize selected phones from previously selected contacts
    for (var guest in widget.previouslySelected) {
      if (guest.source == GuestSource.contacts) {
        _selectedPhones.add(_normalizePhone(guest.phone));
      }
    }
    // Defer loading contacts until after the first frame when context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadContacts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalizePhone(String phone) => PhoneNormalizer.normalize(phone);

  bool _isValidPalestinianNumber(String phone) {
    return PhoneNormalizer.isValidPalestinian(phone);
  }

  void _filterContacts(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredContacts = _contacts;
      });
    } else {
      setState(() {
        _filteredContacts = _contacts.where((contact) {
          final name = contact.shownName.toLowerCase();
          final digits = query.replaceAll(RegExp(r'[^\d]'), '');
          final phones = contact.phones
              .map((p) => p.number.replaceAll(RegExp(r'[^\d]'), ''))
              .join(' ');
          return name.contains(query.toLowerCase()) ||
              (digits.isNotEmpty && phones.contains(digits));
        }).toList();
      });
    }
  }

  void _toggleContact(Contact contact) {
    final validPhone = contact.phones.firstWhere(
      (phone) => _isValidPalestinianNumber(phone.number),
      orElse: () => contact.phones.first,
    );

    final normalizedPhone = _normalizePhone(validPhone.number);

    setState(() {
      if (_selectedPhones.contains(normalizedPhone)) {
        _selectedPhones.remove(normalizedPhone);
      } else {
        _selectedPhones.add(normalizedPhone);
      }
    });
  }

  bool _isContactSelected(Contact contact) {
    for (var phone in contact.phones) {
      if (_selectedPhones.contains(_normalizePhone(phone.number))) {
        return true;
      }
    }
    return false;
  }

  void _confirmSelection() {
    final selectedGuests = <GuestInfo>[];

    for (var contact in _contacts) {
      final validPhone = contact.phones.firstWhere(
        (phone) => _isValidPalestinianNumber(phone.number),
        orElse: () => contact.phones.first,
      );

      final normalizedPhone = _normalizePhone(validPhone.number);

      if (_selectedPhones.contains(normalizedPhone)) {
        selectedGuests.add(GuestInfo(
          name: contact.shownName,
          phone: normalizedPhone,
          source: GuestSource.contacts,
        ));
      }
    }

    widget.onContactsSelected(selectedGuests);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => _buildView(context);

  /// Lets the parts of this screen kept in other files rebuild it.
  void _change(VoidCallback change) => setState(change);
}

extension on Contact {
  String get shownName => displayName ?? '';
}
