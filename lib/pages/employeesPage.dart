import 'package:flutter/material.dart';

class Employee {
  final String id;
  String name;
  Color color;
  String phone;
  bool isActive;

  Employee({
    required this.id,
    required this.name,
    required this.color,
    required this.phone,
    this.isActive = true,
  });
}

const List<Color> kEmployeeColors = [
  Color(0xFF3b82f6),
  Color(0xFFa23bec),
  Color(0xFF22c55e),
  Color(0xFFf59e0b),
  Color(0xFFef4444),
  Color(0xFFec4899),
  Color(0xFF14b8a6),
  Color(0xFFf97316),
  Color(0xFF6366f1),
  Color(0xFF84cc16),
  Color(0xFF06b6d4),
  Color(0xFFe879f9),
];

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final List<Employee> _employees = [
    Employee(id: '1', name: 'Preeti Das',   color: const Color(0xFFa23bec), phone: '12345-67890'),
    Employee(id: '2', name: 'Amir Khan',    color: const Color(0xFF3b82f6), phone: '98765-43210'),
    Employee(id: '3', name: 'Riya Sharma',  color: const Color(0xFF22c55e), phone: '91234-56789'),
    Employee(id: '4', name: 'Tarun',        color: const Color(0xFF3b82f6), phone: '+9031220898'),
  ];

  // ── Add / Edit dialog ──────────────────────────────────────────────────────
  void _openEmployeeDialog({Employee? existing}) {
    final nameCtrl  = TextEditingController(text: existing?.name  ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    Color selected  = existing?.color ?? kEmployeeColors[0];

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: const Color(0xFF1E1E2A), // ← same as services dialog
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Title row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      existing == null ? 'New Employee' : 'Edit Employee',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: const Icon(Icons.close, color: Colors.grey, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Name
                _dlgLabel('NAME'),
                const SizedBox(height: 6),
                _dlgInput(controller: nameCtrl, hint: 'e.g. Alice'),
                const SizedBox(height: 18),

                // Color palette
                _dlgLabel('COLOR'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kEmployeeColors.map((c) {
                    final isSel = selected == c;
                    return GestureDetector(
                      onTap: () => setDlg(() => selected = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 34, height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel ? Colors.white : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: isSel
                              ? [BoxShadow(color: c.withOpacity(0.6), blurRadius: 8, spreadRadius: 1)]
                              : [],
                        ),
                        child: isSel
                            ? const Icon(Icons.check, color: Colors.white, size: 16)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Phone
                _dlgLabel('PHONE'),
                const SizedBox(height: 6),
                _dlgInput(controller: phoneCtrl, hint: '+1 555-0123', keyboard: TextInputType.phone),
                const SizedBox(height: 28),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey[700]!),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        final name  = nameCtrl.text.trim();
                        final phone = phoneCtrl.text.trim();
                        if (name.isEmpty || phone.isEmpty) return;
                        setState(() {
                          if (existing == null) {
                            _employees.add(Employee(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              name: name, color: selected, phone: phone,
                            ));
                          } else {
                            existing.name  = name;
                            existing.color = selected;
                            existing.phone = phone;
                          }
                        });
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF), // ← same purple as services
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: Text(
                        existing == null ? 'Save Employee' : 'Save Changes',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Delete confirmation ────────────────────────────────────────────────────
  void _deleteEmployee(Employee emp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Remove Employee?',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        content: Text(
          '"${emp.name}" will be permanently removed.',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _employees.removeWhere((e) => e.id == emp.id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A1A1A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Yes, Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F), // ← same as services page
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Employees',
                      style: TextStyle(
                          color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => _openEmployeeDialog(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF), // ← same purple as services
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('New Employee',
                          style: TextStyle(
                              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                '${_employees.length} employee${_employees.length != 1 ? 's' : ''}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),

              const SizedBox(height: 16),

              // ── Table header ─────────────────────────────────────
              Row(
                children: [
                  Expanded(flex: 3, child: _colHeader('Name')),
                  const SizedBox(width: 28),
                  Expanded(flex: 3, child: _colHeader('Phone')),
                  Expanded(flex: 2, child: _colHeader('Status')),
                  const SizedBox(width: 64, child: SizedBox()), // actions spacer
                ],
              ),

              const SizedBox(height: 8),

              // ── Employee list ────────────────────────────────────
              Expanded(
                child: _employees.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people_outline, color: Colors.grey[700], size: 48),
                            const SizedBox(height: 12),
                            Text('No employees yet',
                                style: TextStyle(color: Colors.grey[600], fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('Tap "New Employee" to add one',
                                style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: _employees.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final emp = _employees[i];
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF13131A), // ← same as service card
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: Row(
                              children: [

                                // Color dot
                                Container(
                                  width: 20, height: 20,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                      color: emp.color, shape: BoxShape.circle),
                                ),

                                // Name
                                Expanded(
                                  flex: 3,
                                  child: Text(emp.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15)),
                                ),

                                const SizedBox(width: 8),

                                // Phone
                                Expanded(
                                  flex: 3,
                                  child: Text(emp.phone,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                                ),

                                // Status badge — tappable toggle
                                GestureDetector(
                                  onTap: () => setState(() => emp.isActive = !emp.isActive),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: emp.isActive
                                          ? const Color(0xFF1A3A2A)
                                          : const Color(0xFF2A2A2A),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      emp.isActive ? '● Active' : '○ Inactive',
                                      style: TextStyle(
                                        color: emp.isActive
                                            ? const Color(0xFF4CAF82)
                                            : Colors.grey,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // Edit
                                GestureDetector(
                                  onTap: () => _openEmployeeDialog(existing: emp),
                                  child: const Icon(Icons.edit_outlined,
                                      color: Colors.grey, size: 18),
                                ),

                                const SizedBox(width: 10),

                                // Delete
                                GestureDetector(
                                  onTap: () => _deleteEmployee(emp),
                                  child: const Icon(Icons.delete_outline,
                                      color: Colors.redAccent, size: 18),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colHeader(String text) => Text(text,
      style: TextStyle(
          color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w600));

  // ── Dialog helpers (match services sheet style) ──────────────────────────
  Widget _dlgLabel(String text) => Text(text,
      style: TextStyle(
          color: Colors.grey[500],
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1));

  Widget _dlgInput({
  required TextEditingController controller,
  required String hint,
  TextInputType keyboard = TextInputType.text,
}) =>
    TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      cursorColor: const Color(0xFF6C63FF),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[500]),

        // ✅ Better background (matches services UI)
        filled: true,
        fillColor: const Color(0xFF252538),

        // ✅ Proper padding (fixes box feel)
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

        // ✅ Visible border (THIS was missing)
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.08),
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.08),
          ),
        ),

        // ✅ Focus effect (purple glow)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF6C63FF),
            width: 1.5,
          ),
        ),
      ),
    );}