part of 'contact_picker_widget.dart';

/// Reading the phone's contacts and drawing the list.
extension _ContactPickerView on _ContactPickerWidgetState {
  Future<void> _loadContacts() async {
    final t = AppLocalizations.of(context)!;
    _change(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Read only: WRITE_CONTACTS is not in the manifest, so asking for it
      // made Android report "denied" even after the user granted read access.
      // iOS 18 "limited" (the user picked some contacts) is enough too.
      final status = await FlutterContacts.permissions.request(PermissionType.read);
      final hasPermission = status == PermissionStatus.granted || status == PermissionStatus.limited;

      if (!hasPermission) {
        if (!mounted) return;
        _change(() {
          _errorMessage = t.translate('contacts_permission_required');
          _isLoading = false;
        });
        return;
      }

      final contacts = await FlutterContacts.getAll(
        properties: {ContactProperty.name, ContactProperty.phone},
      );

      // Filter contacts with valid Palestinian phone numbers
      final validContacts = contacts.where((contact) {
        return contact.phones.any((phone) =>
          _isValidPalestinianNumber(phone.number));
      }).toList();

      // Sort by name
      validContacts.sort((a, b) =>
        (a.shownName).compareTo(b.shownName));

      if (!mounted) return;
      _change(() {
        _contacts = validContacts;
        _filteredContacts = validContacts;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('Error loading contacts: $e');
      debugPrint('Stack trace: $stackTrace');
      if (!mounted) return;
      _change(() {
        _errorMessage = '${t.translate('contacts_error_loading')}\n$e';
        _isLoading = false;
      });
    }
  }

  Widget _buildView(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.translate('contacts_select_title')),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: _selectedPhones.isEmpty ? null : _confirmSelection,
            child: Text(
              '${t.translate('common_confirm')} (${_selectedPhones.length})',
              style: TextStyle(
                color: _selectedPhones.isEmpty
                    ? Colors.white54
                    : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Field
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: AppTextField(
              controller: _searchController,
              hintText: t.translate('contacts_search_hint'),
              prefixIcon: Icons.search,
              onChanged: _filterContacts,
            ),
          ),

          // Info banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.primary.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.translate('contacts_palestinian_only'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: ContactPickerList(
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              contacts: _filteredContacts,
              hasAnyContact: _contacts.isNotEmpty,
              isSelected: _isContactSelected,
              isValidNumber: _isValidPalestinianNumber,
              onToggle: _toggleContact,
              onRetry: _loadContacts,
            ),
          ),

          // Bottom confirm button
          if (_selectedPhones.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardBg,
                border: Border.all(color: context.borderColor),
              ),
              child: PrimaryButton(
                text: '${t.translate('guest_add_button')} (${_selectedPhones.length})',
                onPressed: _confirmSelection,
                width: double.infinity,
              ),
            ),
        ],
      ),
    );
  }
}
