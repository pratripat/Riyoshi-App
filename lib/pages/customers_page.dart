import 'package:flutter/material.dart';

// ── Data model ────────────────────────────────────────────────────────────────
class Customer {
  final String id;
  final String name;
  final String phone;
  final int visits;
  final List<String> servicesAvailed;
  final String specialistWorked;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.visits,
    required this.servicesAvailed,
    required this.specialistWorked,
  });
}

// ── Hardcoded data ────────────────────────────────────────────────────────────
const List<Customer> _allCustomers = [
  Customer(
    id: '1',
    name: 'Manas',
    phone: '7337372821',
    visits: 4,
    servicesAvailed: ['Haircut', 'Beard', 'Haircut', "Men's Haircut"],
    specialistWorked: 'Preeti Das',
  ),
  Customer(
    id: '2',
    name: 'Priya',
    phone: '800382918',
    visits: 1,
    servicesAvailed: ["Women's Haircut"],
    specialistWorked: 'Riya Sharma',
  ),
  Customer(
    id: '3',
    name: 'Rohan',
    phone: '912929291',
    visits: 1,
    servicesAvailed: ["Men's Haircut", "Women's Haircut"],
    specialistWorked: 'Amir Khan',
  ),
  Customer(
    id: '4',
    name: 'Zoya',
    phone: '8192971929',
    visits: 1,
    servicesAvailed: ["Women's Haircut"],
    specialistWorked: 'Preeti Das',
  ),
  Customer(
    id: '5',
    name: 'Vishu',
    phone: '7002929812',
    visits: 8,
    servicesAvailed: ['Haircut', "Men's Haircut"],
    specialistWorked: 'Amir Khan',
  ),
  Customer(
    id: '6',
    name: 'Karan',
    phone: '9865433210',
    visits: 4,
    servicesAvailed: ['Haircut', 'Beard', "Men's Haircut"],
    specialistWorked: 'Preeti Das',
  ),
  Customer(
    id: '7',
    name: 'Sneha',
    phone: '9123456789',
    visits: 3,
    servicesAvailed: ['Hair Spa', "Women's Haircut"],
    specialistWorked: 'Riya Sharma',
  ),
  Customer(
    id: '8',
    name: 'Arjun',
    phone: '7890123456',
    visits: 6,
    servicesAvailed: ['Haircut', 'Beard', 'Male Hair Colour'],
    specialistWorked: 'Amir Khan',
  ),
  Customer(
    id: '9',
    name: 'Divya',
    phone: '9876543210',
    visits: 2,
    servicesAvailed: ['Hair Spa', "Women's Haircut"],
    specialistWorked: 'Riya Sharma',
  ),
  Customer(
    id: '10',
    name: 'Rahul',
    phone: '7654321098',
    visits: 5,
    servicesAvailed: ['Haircut', 'Beard Trim', "Men's Haircut"],
    specialistWorked: 'Preeti Das',
  ),
];

// ── Page ──────────────────────────────────────────────────────────────────────
class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  List<Customer> get _filtered {
    if (_query.trim().isEmpty) return _allCustomers;
    final q = _query.trim().toLowerCase();
    return _allCustomers
        .where((c) => c.name.toLowerCase().contains(q) || c.phone.contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Customer detail bottom sheet ───────────────────────────────────────────
  void _showDetail(Customer c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF13131A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Name + close
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOMER',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Info box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'PHONE',
                    value: c.phone,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.repeat_rounded,
                    label: 'TOTAL VISITS',
                    value: '${c.visits} visit${c.visits != 1 ? 's' : ''}',
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'SPECIALIST',
                    value: c.specialistWorked,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'SERVICES AVAILED',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            // Service chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: c.servicesAvailed
                  .toSet()
                  .map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        s,
                        style: const TextStyle(
                          color: Color(0xFF9D96FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customers = _filtered;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────
              const Text(
                'Customer Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'View and manage your client base.',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),

              const SizedBox(height: 20),

              // ── Search bar ───────────────────────────────────────────
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                cursorColor: const Color(0xFF6C63FF),
                decoration: InputDecoration(
                  hintText: 'Search by name or phone...',
                  hintStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                          child: Icon(
                            Icons.close,
                            color: Colors.grey[600],
                            size: 18,
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF13131A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF6C63FF),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ── Count ────────────────────────────────────────────────
              Text(
                '${customers.length} customer${customers.length != 1 ? 's' : ''}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),

              const SizedBox(height: 12),

              // ── Table header ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    // Name — fixed width
                    const SizedBox(
                      width: 90,
                      child: Text(
                        'Name',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Visits — fixed width
                    const SizedBox(
                      width: 80,
                      child: Text(
                        'Visits',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Services — takes remaining space
                    Expanded(
                      child: Text(
                        'Services Availed',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Specialist — fixed width
                    const SizedBox(
                      width: 90,
                      child: Text(
                        'Specialist',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Table rows ───────────────────────────────────────────
              Expanded(
                child: customers.isEmpty
                    ? Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF13131A),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline,
                                color: Colors.grey[700],
                                size: 40,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No customers found',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF13131A),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: ListView.separated(
                          itemCount: customers.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                          itemBuilder: (_, i) {
                            final c = customers[i];
                            return InkWell(
                              onTap: () => _showDetail(c),
                              borderRadius: i == customers.length - 1
                                  ? const BorderRadius.vertical(
                                      bottom: Radius.circular(12),
                                    )
                                  : BorderRadius.zero,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    // Name — fixed width, matches header
                                    SizedBox(
                                      width: 90,
                                      child: Text(
                                        c.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),

                                    // Visits — fixed width, matches header
                                    SizedBox(
                                      width: 80,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            margin: const EdgeInsets.only(
                                              right: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF6C63FF),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                          Text(
                                            '${c.visits} Visit${c.visits != 1 ? 's' : ''}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Services — takes remaining space
                                    Expanded(
                                      child: Text(
                                        c.servicesAvailed.join(', '),
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 12,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),

                                    // Specialist — fixed width, matches header
                                    SizedBox(
                                      width: 90,
                                      child: Text(
                                        c.specialistWorked,
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 13,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail row inside bottom sheet ───────────────────────────────────────────
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6C63FF), size: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
