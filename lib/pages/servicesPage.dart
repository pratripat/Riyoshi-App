import 'package:flutter/material.dart';

class Service {
  final String id;
  final String name;
  final String description;
  final int duration;
  final double price;
  bool isActive;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    this.isActive = true,
  });
}

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  List<Service> _services = [
    Service(id: '1', name: 'Haircut', description: 'Classic haircut', duration: 30, price: 200),
    Service(id: '2', name: 'Beard Trim', description: 'Beard shaping and trim', duration: 15, price: 100),
    Service(id: '3', name: 'Male Hair Colour', description: 'Full hair colour treatment', duration: 60, price: 800),
  ];

  void _openCreateSheet({Service? editing}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ServiceFormSheet(
        existing: editing,
        onSave: (s) {
          setState(() {
            if (editing != null) {
              final i = _services.indexWhere((x) => x.id == editing.id);
              if (i != -1) _services[i] = s;
            } else {
              _services.add(s);
            }
          });
        },
      ),
    );
  }

  void _deleteService(String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Remove Service?',
          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '"$name" will be permanently removed from your services list.',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _services.removeWhere((s) => s.id == id));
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
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Services',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () => _openCreateSheet(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Create Service',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                '${_services.length} service${_services.length == 1 ? '' : 's'}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),

              const SizedBox(height: 16),

              // ── List ──
              Expanded(
                child: _services.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.cut_outlined, color: Colors.grey[700], size: 48),
                            const SizedBox(height: 12),
                            Text('No services yet',
                                style: TextStyle(color: Colors.grey[600], fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('Tap "Create Service" to add one',
                                style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: _services.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final s = _services[i];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF13131A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                // ── Row 1: Name + Status + Actions ──
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.name,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Status toggle
                                    GestureDetector(
                                      onTap: () => setState(() => s.isActive = !s.isActive),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: s.isActive
                                              ? const Color(0xFF1A3A2A)
                                              : const Color(0xFF2A2A2A),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          s.isActive ? '● Active' : '○ Inactive',
                                          style: TextStyle(
                                            color: s.isActive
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
                                      onTap: () => _openCreateSheet(editing: s),
                                      child: const Icon(Icons.edit_outlined,
                                          color: Colors.grey, size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    // Delete
                                    GestureDetector(
                                      onTap: () => _deleteService(s.id, s.name),
                                      child: const Icon(Icons.delete_outline,
                                          color: Colors.redAccent, size: 18),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                // ── Row 2: Duration + Price ──
                                Row(
                                  children: [
                                    _InfoChip(
                                      icon: Icons.timer_outlined,
                                      label: '${s.duration} min',
                                    ),
                                    const SizedBox(width: 10),
                                    _InfoChip(
                                      icon: Icons.currency_rupee,
                                      label: s.price.toStringAsFixed(0),
                                    ),
                                  ],
                                ),

                                // Description
                                if (s.description.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    s.description,
                                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                  ),
                                ],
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
}

// ── Info Chip ─────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.grey[400], size: 13),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: Colors.grey[300], fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Column Header ─────────────────────────────────────────
class _ColHeader extends StatelessWidget {
  final String text;
  const _ColHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
            fontWeight: FontWeight.w600));
  }
}

// ── Service Form Sheet ────────────────────────────────────
class _ServiceFormSheet extends StatefulWidget {
  final Service? existing;
  final void Function(Service) onSave;

  const _ServiceFormSheet({this.existing, required this.onSave});

  @override
  State<_ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<_ServiceFormSheet> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _durationController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController = TextEditingController(text: widget.existing?.description ?? '');
    _durationController = TextEditingController(text: '${widget.existing?.duration ?? 30}');
    _priceController = TextEditingController(text: '${widget.existing?.price.toStringAsFixed(0) ?? 0}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final service = Service(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: _descController.text.trim(),
      duration: int.tryParse(_durationController.text) ?? 30,
      price: double.tryParse(_priceController.text) ?? 0,
      isActive: widget.existing?.isActive ?? true,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          widget.existing != null ? 'Update Service?' : 'Add Service?',
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
        ),
        content: Text(
          widget.existing != null
              ? 'Save changes to "${service.name}"?'
              : '"${service.name}" will be added to your services list.',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              widget.onSave(service);
              Navigator.pop(context); // close sheet
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              widget.existing != null ? 'Yes, Update' : 'Yes, Add',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF13131A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.existing != null ? 'Edit Service' : 'New Service',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _label('SERVICE NAME'),
            const SizedBox(height: 6),
            _input(controller: _nameController, hint: "e.g. Men's Haircut"),

            const SizedBox(height: 14),

            _label('DESCRIPTION'),
            const SizedBox(height: 6),
            _input(controller: _descController, hint: 'Details...', maxLines: 3),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('DURATION (MIN)'),
                      const SizedBox(height: 6),
                      _input(
                        controller: _durationController,
                        hint: '30',
                        keyboard: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('PRICE (₹)'),
                      const SizedBox(height: 6),
                      _input(
                        controller: _priceController,
                        hint: '0',
                        keyboard: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[700]!),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Save Service',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: TextStyle(
          color: Colors.grey[500],
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1));

  Widget _input({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        cursorColor: const Color(0xFF6C63FF),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: const Color(0xFF1E1E2A),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      );
}