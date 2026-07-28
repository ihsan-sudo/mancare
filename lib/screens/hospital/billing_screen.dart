import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String _statusFilter = 'All';

  void _openInvoiceForm() {
    final db = context.read<DatabaseProvider>();
    if (db.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ensure you have registered patients before generating invoices!"),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const InvoiceCreateSheet(),
    );
  }

  void _settlePayment(Billing invoice) {
    showDialog(
      context: context,
      builder: (ctx) {
        String method = 'Cash';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Settle Invoice Payment"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Invoice ID: ${invoice.id}"),
                  const SizedBox(height: 8),
                  Text(
                    "Total Net Due: ₦${invoice.netAmount.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  const Text("Select Payment Method:"),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: method,
                    items: ['Cash', 'Card', 'Bank Transfer', 'Insurance'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (val) => setDialogState(() => method = val ?? 'Cash'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text("Cancel"),
                  onPressed: () => Navigator.pop(context),
                ),
                ElevatedButton(
                  child: const Text("Record Payment"),
                  onPressed: () async {
                    Navigator.pop(context);
                    final db = context.read<DatabaseProvider>();
                    final auth = context.read<AuthProvider>();
                    final ok = await db.updateBillingStatus(invoice.id, 'paid', method, auth.hospitalId);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Payment of ₦${invoice.netAmount} processed via $method"), backgroundColor: AppTheme.success),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(String id, String hospitalId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Invoice"),
        content: const Text("Are you sure you want to permanently delete this billing record? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () async {
              Navigator.pop(context);
              final db = context.read<DatabaseProvider>();
              final ok = await db.deleteBilling(id, hospitalId);
              if (mounted) {
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Invoice deleted successfully!"), backgroundColor: AppTheme.success),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(db.errorMessage ?? "Failed to delete invoice"), backgroundColor: AppTheme.error),
                  );
                }
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.billings.where((b) {
      if (_statusFilter == 'All') return true;
      return b.paymentStatus.trim().toLowerCase() == _statusFilter.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Finance & Invoicing", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openInvoiceForm,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text("Create Invoice"),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _filterChip('All'),
                const SizedBox(width: 10),
                _filterChip('Unpaid'),
                const SizedBox(width: 10),
                _filterChip('Paid'),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () => db.refreshAllData(auth.hospitalId),
              child: filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_outlined, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Invoices Found",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Generate custom client bill invoices instantly.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final b = filteredList[idx];
                        final isPaid = b.paymentStatus.toLowerCase() == 'paid';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ExpansionTile(
                            leading: CircleAvatar(
                              backgroundColor: (isPaid ? AppTheme.success : AppTheme.warning).withValues(alpha: 0.12),
                              child: Icon(
                                isPaid ? Icons.check_circle_outline : Icons.pending_outlined,
                                color: isPaid ? AppTheme.success : AppTheme.warning,
                              ),
                            ),
                            title: Text(
                              b.patientName ?? "Patient Name",
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text("Invoice: ${b.id} • ${DateFormat('yyyy-MM-dd').format(b.createdAt)}"),
                            trailing: Text(
                              "₦${b.netAmount.toStringAsFixed(2)}",
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: isPaid ? AppTheme.success : AppTheme.error, fontSize: 16),
                            ),
                            childrenPadding: const EdgeInsets.all(16),
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Subtotal Amount:", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                      Text("₦${b.totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Discounts Applied:", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                      Text("-₦${b.discount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 13, color: AppTheme.success)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Payment Status:", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                      Text(b.paymentStatus.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: isPaid ? AppTheme.success : AppTheme.warning, fontSize: 13)),
                                    ],
                                  ),
                                  if (b.paymentMethod != null) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("Payment Method:", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                        Text(b.paymentMethod!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                  ],
                                  const Divider(height: 20),
                                  const Text("Billing Breakdown Items:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  ...b.billingItems.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("• ${item.item}", style: const TextStyle(fontSize: 12)),
                                        Text("₦${item.cost.toStringAsFixed(2)}", style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  )),
                                  const Divider(height: 24),
                                  Row(
                                    children: [
                                      if (!isPaid) ...[
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () => _settlePayment(b),
                                            icon: const Icon(Icons.payment),
                                            label: const Text("Settle Payment"),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                      ],
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AppTheme.error,
                                            side: const BorderSide(color: AppTheme.error),
                                          ),
                                          onPressed: () => _confirmDelete(b.id, auth.hospitalId ?? ''),
                                          icon: const Icon(Icons.delete_outline),
                                          label: const Text("Delete Invoice"),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String status) {
    final isSelected = _statusFilter == status;
    return ChoiceChip(
      label: Text(status),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _statusFilter = status);
      },
    );
  }
}

class InvoiceCreateSheet extends StatefulWidget {
  const InvoiceCreateSheet({super.key});

  @override
  State<InvoiceCreateSheet> createState() => _InvoiceCreateSheetState();
}

class _InvoiceCreateSheetState extends State<InvoiceCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameCtrl = TextEditingController();
  final _itemCostCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();

  String? _selectedPatientId;
  final List<BillingItem> _items = [];
  double _discount = 0.0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final db = context.read<DatabaseProvider>();
    if (db.patients.isNotEmpty) _selectedPatientId = db.patients.first.id;
  }

  @override
  void dispose() {
    _itemNameCtrl.dispose();
    _itemCostCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    if (_itemNameCtrl.text.isEmpty || _itemCostCtrl.text.isEmpty) return;
    final cost = double.tryParse(_itemCostCtrl.text) ?? 0.0;
    setState(() {
      _items.add(BillingItem(item: _itemNameCtrl.text.trim(), cost: cost));
      _itemNameCtrl.clear();
      _itemCostCtrl.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedPatientId == null || _items.isEmpty) {
      if (_items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Add at least one item to generate invoice!"), backgroundColor: AppTheme.warning),
        );
      }
      return;
    }

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final total = _items.fold<double>(0.0, (sum, item) => sum + item.cost);
    final disc = double.tryParse(_discountCtrl.text) ?? 0.0;
    final net = total - disc;

    final invoice = Billing(
      id: 'bil-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      appointmentId: null,
      patientId: _selectedPatientId!,
      totalAmount: total,
      discount: disc,
      netAmount: net < 0 ? 0.0 : net,
      paymentStatus: 'unpaid',
      billingItems: _items,
      createdAt: DateTime.now(),
    );

    bool ok = false;
    try {
      ok = await db.createBilling(invoice);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Custom patient invoice created!"), backgroundColor: AppTheme.success),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(db.errorMessage ?? "Failed to create invoice"),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final subtotal = _items.fold<double>(0.0, (sum, item) => sum + item.cost);
    final totalDue = subtotal - _discount;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Generate Invoice",
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedPatientId,
                decoration: const InputDecoration(labelText: "Choose Billing Patient", prefixIcon: Icon(Icons.person)),
                dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                items: db.patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                onChanged: (v) => setState(() => _selectedPatientId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              Text("Add Breakdown Line Item:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _itemNameCtrl,
                      decoration: const InputDecoration(labelText: "Item/Service Description"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _itemCostCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Cost (₦)"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppTheme.primary, size: 28),
                    onPressed: _addItem,
                  ),
                ],
              ),
              
              if (_items.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text("Line Items Included:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _items.length,
                    itemBuilder: (context, idx) {
                      final item = _items[idx];
                      return ListTile(
                        dense: true,
                        title: Text(item.item),
                        trailing: Text("₦${item.cost.toStringAsFixed(2)}"),
                        contentPadding: EdgeInsets.zero,
                        leading: IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: AppTheme.error, size: 18),
                          onPressed: () => setState(() => _items.removeAt(idx)),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Discount Amount (₦)"),
                      onChanged: (v) {
                        setState(() {
                          _discount = double.tryParse(v) ?? 0.0;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("Subtotal: ₦${subtotal.toStringAsFixed(2)}", style: const TextStyle(fontSize: 12)),
                      Text(
                        "Net Due: ₦${(totalDue < 0 ? 0.0 : totalDue).toStringAsFixed(2)}",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.error),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text("Generate and Issue Invoice"),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
