import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/authService.dart';
import '../services/bookingsService.dart';

class NewBookingSheet extends StatefulWidget {
  const NewBookingSheet({super.key});

  @override
  State<NewBookingSheet> createState() => _NewBookingSheetState();
}

class _NewBookingSheetState extends State<NewBookingSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // customer state
  List<Map<String, dynamic>> _searchResults = [];
  Map<String, dynamic>? _selectedCustomer; // null = new customer
  bool _isSearching = false;
  bool _isNewCustomer = false;
  Timer? _debounce;

  // booking state
  String? _selectedSpecialistId;
  String? _selectedSpecialistName;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _allServices = [
    {
      'name': "Men's Haircut",
      'duration': 30,
      'id': 'prod_01KDFVCJ62MPCAQRMG9708T9CG',
    },
    {
      'name': "Women's Haircut",
      'duration': 45,
      'id': 'prod_01KDFVDXNTYXSKRYVM2PFQ2D4P',
    },
  ];

  // hardcoded specialists until backend fixes /admin/employees
  final List<Map<String, String>> _specialists = [
    {'name': 'Specialist 1', 'id': '01KDFVFSJRDP92KK8MGBJ0GM2P'},
    {'name': 'Specialist 2', 'id': '390c39e9-0d3d-413c-8781-dfb5d458af05'},
    {'name': 'Unassigned', 'id': ''},
  ];

  final List<int> _selectedServiceIndexes = [];

  List<String> get _timeSlots {
    final slots = <String>[];
    for (int h = 9; h <= 20; h++) {
      for (int m = 0; m < 60; m += 15) {
        slots.add(
          '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
        );
      }
    }
    return slots;
  }

  int get _totalDuration => _selectedServiceIndexes.fold(
    0,
    (sum, i) => sum + ((_allServices[i]['duration'] as int?) ?? 0),
  );

  // ── Customer search ──────────────────────────────────────
  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _selectedCustomer = null;
        _isNewCustomer = false;
      });
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _searchCustomers(query),
    );
  }

  Future<void> _searchCustomers(String query) async {
    setState(() => _isSearching = true);
    try {
      final res = await http
          .get(
            Uri.parse(
              '${AuthService.baseUrl}/admin/customers?q=${Uri.encodeComponent(query)}',
            ),
            headers: AuthService.authHeaders,
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final customers = (data['customers'] as List)
            .map(
              (c) => {
                'id': c['id'],
                'name': '${c['first_name'] ?? ''} ${c['last_name'] ?? ''}'
                    .trim(),
                'phone': c['phone'] ?? '',
                'email': c['email'] ?? '',
              },
            )
            .where(
              (c) =>
                  (c['name'] as String).toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  (c['phone'] as String).contains(query) ||
                  (c['email'] as String).toLowerCase().contains(
                    query.toLowerCase(),
                  ),
            )
            .toList();

        setState(() {
          _searchResults = customers;
          _isSearching = false;
        });
      }
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    setState(() {
      _selectedCustomer = customer;
      _isNewCustomer = false;
      _searchController.text = customer['name'];
      _phoneController.text = customer['phone'];
      _searchResults = [];
    });
  }

  void _selectNewCustomer() {
    setState(() {
      _selectedCustomer = null;
      _isNewCustomer = true;
      _searchResults = [];
    });
  }

  // ── Create new customer if needed ───────────────────────
  Future<String?> _ensureCustomer() async {
    if (_selectedCustomer != null) return _selectedCustomer!['id'];

    // create new customer
    try {
      final nameParts = _searchController.text.trim().split(' ');
      final res = await http
          .post(
            Uri.parse('${AuthService.baseUrl}/admin/customers'),
            headers: AuthService.authHeaders,
            body: jsonEncode({
              'first_name': nameParts.first,
              'last_name': nameParts.length > 1
                  ? nameParts.sublist(1).join(' ')
                  : '',
              'phone': _phoneController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        return data['customer']['id'];
      }
    } catch (e) {
      print('Create customer error: $e');
    }
    return null;
  }

  // ── Submit ───────────────────────────────────────────────
  Future<void> _submit() async {
    final name = _searchController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter customer name');
      return;
    }
    if (_selectedServiceIndexes.isEmpty) {
      _showError('Please select at least one service');
      return;
    }
    if (_selectedTime == null) {
      _showError('Please select a time slot');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // parse start time
      final timeParts = _selectedTime!.split(':');
      final startLocal = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
      final endLocal = startLocal.add(Duration(minutes: _totalDuration));

      // convert to UTC for API
      final startUtc = startLocal.toUtc();
      final endUtc = endLocal.toUtc();

      final serviceNames = _selectedServiceIndexes
          .map((i) => _allServices[i]['name'] as String)
          .join(', ');

      final serviceIds = _selectedServiceIndexes
          .map((i) => _allServices[i]['id'] as String)
          .toList();

      final payload = {
        'start_time': startUtc.toIso8601String(),
        'end_time': endUtc.toIso8601String(),
        'status': 'scheduled',
        'service_variant_id': serviceIds.first, // backend takes one ID
        if (_selectedSpecialistId != null && _selectedSpecialistId!.isNotEmpty)
          'employee_id': _selectedSpecialistId,
        'metadata': {
          'customer_name': name,
          'customer_phone': phone,
          'service_name': serviceNames,
          'service_ids': serviceIds,
        },
      };

      print('Payload: ${jsonEncode(payload)}');

      await BookingService.createAppointment(payload);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking created successfully!'),
            backgroundColor: Color(0xFF4CAF82),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showError('Failed to create booking. Try again.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _phoneController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6C63FF),
            surface: Color(0xFF1E1E2A),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF13131A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Title ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'New Appointment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Customer Search ──
            _sectionLabel('CUSTOMER'),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              cursorColor: const Color(0xFF6C63FF),
              decoration: InputDecoration(
                hintText: 'Search by name, phone or email...',
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                filled: true,
                fillColor: const Color(0xFF1E1E2A),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF),
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : _selectedCustomer != null
                    ? const Icon(
                        Icons.check_circle,
                        color: Color(0xFF4CAF82),
                        size: 20,
                      )
                    : null,
              ),
            ),

            // ── Search results ──
            if (_searchResults.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  children: [
                    ..._searchResults.map(
                      (c) => ListTile(
                        dense: true,
                        onTap: () => _selectCustomer(c),
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(
                            0xFF6C63FF,
                          ).withValues(alpha: 0.2),
                          child: Text(
                            (c['name'] as String).isNotEmpty
                                ? (c['name'] as String)[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(
                          c['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          c['phone'],
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),

                    // "Create new" option
                    ListTile(
                      dense: true,
                      onTap: _selectNewCustomer,
                      leading: const CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(0xFF2A2A3A),
                        child: Icon(Icons.add, color: Colors.grey, size: 16),
                      ),
                      title: Text(
                        'Create "${_searchController.text.trim()}"',
                        style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Text(
                        'New customer',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── new customer badge ──
            if (_isNewCustomer)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_add_outlined,
                      color: Color(0xFF6C63FF),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'New customer will be created',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // ── Phone (shown for new customers or editable) ──
            if (_isNewCustomer || _selectedCustomer == null) ...[
              _sectionLabel('PHONE'),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                cursorColor: const Color(0xFF6C63FF),
                decoration: InputDecoration(
                  hintText: '+91...',
                  hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                  filled: true,
                  fillColor: const Color(0xFF1E1E2A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 4),

            // ── Services ──
            _sectionLabel('SELECT SERVICES'),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_allServices.length, (i) {
                      final selected = _selectedServiceIndexes.contains(i);
                      return GestureDetector(
                        onTap: () => setState(() {
                          selected
                              ? _selectedServiceIndexes.remove(i)
                              : _selectedServiceIndexes.add(i);
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF6C63FF)
                                : const Color(0xFF2A2A3A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF6C63FF)
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            _allServices[i]['name'],
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.grey[400],
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Total: ${_selectedServiceIndexes.length} service${_selectedServiceIndexes.length == 1 ? '' : 's'} (${_totalDuration}m)',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Specialist ──
            _sectionLabel('SPECIALIST'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedSpecialistName,
                  hint: Text(
                    'Select Specialist',
                    style: TextStyle(color: Colors.grey[500], fontSize: 14),
                  ),
                  isExpanded: true,
                  dropdownColor: const Color(0xFF1E1E2A),
                  iconEnabledColor: Colors.grey,
                  items: _specialists
                      .map(
                        (s) => DropdownMenuItem(
                          value: s['name'],
                          child: Text(
                            s['name']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (name) {
                    final specialist = _specialists.firstWhere(
                      (s) => s['name'] == name,
                    );
                    setState(() {
                      _selectedSpecialistName = name;
                      _selectedSpecialistId = specialist['id'];
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Date ──
            _sectionLabel('DATE'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(_selectedDate),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.grey,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Time Slots ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionLabel('AVAILABLE TIME SLOTS'),
                if (_totalDuration > 0)
                  Text(
                    '${_totalDuration}m total',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.2,
              ),
              itemCount: _timeSlots.length,
              itemBuilder: (_, i) {
                final slot = _timeSlots[i];
                final isSelected = _selectedTime == slot;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTime = slot),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                          : const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      slot,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[300],
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // ── Buttons ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[700]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed:
                        (_selectedServiceIndexes.isEmpty ||
                            _selectedTime == null ||
                            _isSubmitting)
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      disabledBackgroundColor: const Color(0xFF3A3A5A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Confirm ${_selectedServiceIndexes.length} Service${_selectedServiceIndexes.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: TextStyle(
      color: Colors.grey[500],
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
    ),
  );
}
