// The actual mix of both the frontend and backend

import 'package:flutter/material.dart';
import '../services/employeeServices.dart';

// ── Color palette for the dialog ──────────────────────────────────────────────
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
  late Future<List<Employee>> _future;

  @override
  void initState() {
    super.initState();
    _future = EmployeeService.fetchEmployees();
  }

  void _refresh() =>
      setState(() => _future = EmployeeService.fetchEmployees());

  Color _parseColor(String hex) {
    try {
      final h = hex.replaceAll('#', '');
      return Color(int.parse('FF$h', radix: 16));
    } catch (_) {
      return const Color(0xFF6366f1);
    }
  }

  // ── Coming Soon snackbar ───────────────────────────────────────────────────
  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E1E2A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: const [
            Icon(Icons.construction_rounded,
                color: Color(0xFFFFC107), size: 16),
            SizedBox(width: 10),
            Text('Coming soon — backend not ready yet',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Add / Edit dialog (Save disabled, shows Coming Soon) ──────────────────
  void _openEmployeeDialog({Employee? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?.phone ?? '');
    Color selected = existing != null
        ? _parseColor(existing.color)
        : kEmployeeColors[0];

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: const Color(0xFF1E1E2A),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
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
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: const Icon(Icons.close,
                          color: Colors.grey, size: 22),
                    ),
                  ],
                ),

                // Coming soon banner
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC107).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFFFFC107).withOpacity(0.25)),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.construction_rounded,
                          color: Color(0xFFFFC107), size: 14),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Add/Edit is coming soon — backend not ready yet.',
                          style: TextStyle(
                              color: Color(0xFFFFC107), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Name field (read-only preview)
                _dlgLabel('NAME'),
                const SizedBox(height: 6),
                _dlgInput(
                    controller: nameCtrl,
                    hint: 'e.g. Alice',
                    enabled: false),
                const SizedBox(height: 18),

                // Color palette (non-interactive)
                _dlgLabel('COLOR'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kEmployeeColors.map((c) {
                    final isSel = selected == c;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c.withOpacity(isSel ? 1.0 : 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSel
                              ? Colors.white
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: isSel
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Phone field (read-only preview)
                _dlgLabel('PHONE'),
                const SizedBox(height: 6),
                _dlgInput(
                    controller: phoneCtrl,
                    hint: '+1 555-0123',
                    keyboard: TextInputType.phone,
                    enabled: false),
                const SizedBox(height: 28),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey[700]!),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    // ── Save disabled — coming soon ──
                    Tooltip(
                      message: 'Backend not ready yet',
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showComingSoon();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF6C63FF).withOpacity(0.35),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_outline,
                                size: 13, color: Colors.white54),
                            const SizedBox(width: 6),
                            Text(
                              existing == null
                                  ? 'Save Employee'
                                  : 'Save Changes',
                              style: const TextStyle(
                                  color: Colors.white54,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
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

  // ── Delete — fully wired to backend ───────────────────────────────────────
  Future<void> _confirmDelete(Employee emp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2A),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        title: const Text('Remove Employee?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold)),
        content: Text(
          '"${emp.name}" will be permanently removed.',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A1A1A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Yes, Remove',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await EmployeeService.deleteEmployee(emp.id);
        _refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF1E1E2A),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Color(0xFF4CAF82), size: 16),
                  const SizedBox(width: 10),
                  Text('${emp.name} removed',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF3A1A1A),
              content: Text('Error: $e',
                  style:
                      const TextStyle(color: Colors.redAccent)),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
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
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => _openEmployeeDialog(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('New Employee',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── FutureBuilder ────────────────────────────────────
              Expanded(
                child: FutureBuilder<List<Employee>>(
                  future: _future,
                  builder: (context, snapshot) {

                    // Loading
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF)),
                      );
                    }

                    // Error
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.redAccent, size: 40),
                            const SizedBox(height: 12),
                            Text('${snapshot.error}',
                                style: const TextStyle(
                                    color: Colors.white54),
                                textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: _refresh,
                              child: const Text('Retry',
                                  style: TextStyle(
                                      color: Color(0xFF6C63FF))),
                            ),
                          ],
                        ),
                      );
                    }

                    final employees = snapshot.data ?? [];

                    // Empty
                    if (employees.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people_outline,
                                color: Colors.grey[700], size: 48),
                            const SizedBox(height: 12),
                            Text('No employees yet',
                                style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('Tap "New Employee" to add one',
                                style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 12)),
                          ],
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${employees.length} employee${employees.length != 1 ? 's' : ''}',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 13),
                        ),
                        const SizedBox(height: 12),

                        // Table header
                        Row(
                          children: [
                            Expanded(
                                flex: 3,
                                child: _colHeader('Name')),
                            const SizedBox(width: 28),
                            Expanded(
                                flex: 3,
                                child: _colHeader('Phone')),
                            Expanded(
                                flex: 2,
                                child: _colHeader('Status')),
                            const SizedBox(width: 64),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Expanded(
                          child: ListView.separated(
                            itemCount: employees.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final emp = employees[i];
                              final color = _parseColor(emp.color);

                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF13131A),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.white
                                          .withOpacity(0.06)),
                                ),
                                child: Row(
                                  children: [

                                    // Color dot
                                    Container(
                                      width: 20,
                                      height: 20,
                                      margin: const EdgeInsets.only(
                                          right: 10),
                                      decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle),
                                    ),

                                    // Name
                                    Expanded(
                                      flex: 3,
                                      child: Text(emp.name,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight:
                                                  FontWeight.w600,
                                              fontSize: 15)),
                                    ),

                                    const SizedBox(width: 8),

                                    // Phone
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                          emp.phone.isEmpty
                                              ? '—'
                                              : emp.phone,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 13)),
                                    ),

                                    // Status badge (display only — no toggle since no updateEmployee yet)
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1A3A2A),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        '● Active',
                                        style: TextStyle(
                                          color: Color(0xFF4CAF82),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    // Edit — opens dialog (coming soon)
                                    GestureDetector(
                                      onTap: () =>
                                          _openEmployeeDialog(
                                              existing: emp),
                                      child: const Icon(
                                          Icons.edit_outlined,
                                          color: Colors.grey,
                                          size: 18),
                                    ),

                                    const SizedBox(width: 10),

                                    // Delete — fully wired ✅
                                    GestureDetector(
                                      onTap: () =>
                                          _confirmDelete(emp),
                                      child: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.redAccent,
                                          size: 18),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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
          color: Colors.grey[500],
          fontSize: 12,
          fontWeight: FontWeight.w600));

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
    bool enabled = true,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboard,
        enabled: enabled,
        style: TextStyle(
            color: enabled ? Colors.white : Colors.white38,
            fontSize: 14),
        cursorColor: const Color(0xFF6C63FF),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: enabled
              ? const Color(0xFF252538)
              : const Color(0xFF1A1A28),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.04)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: Color(0xFF6C63FF), width: 1.5),
          ),
        ),
      );
}