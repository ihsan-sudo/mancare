import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

class BillingScreen extends StatefulWidget {
  final Billing billing;
  const BillingScreen({super.key, required this.billing});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String _selectedMethod = 'Cash';
  bool _isProcessing = false;

  void _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);

    final success = await dbProvider.updateBillingStatus(
      widget.billing.id,
      'paid',
      _selectedMethod,
      widget.billing.hospitalId,
      patientId: authProvider.currentUser?.role == UserRole.patient ? authProvider.currentPatient?.id : null,
      doctorId: authProvider.currentUser?.role == UserRole.doctor ? authProvider.currentDoctor?.id : null,
      isAdmin: authProvider.currentUser?.role == UserRole.admin,
    );

    setState(() {
      _isProcessing = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Payment recorded successfully! Receipt generated."),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(dbProvider.errorMessage ?? "Payment processing failed."),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: "₦ ", decimalDigits: 2);
    final dateFormat = DateFormat("dd MMM yyyy, hh:mm a");
    final auth = Provider.of<AuthProvider>(context);
    final isPatient = auth.currentUser?.role == UserRole.patient;
    final isPaid = widget.billing.paymentStatus == 'paid';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPaid ? "Payment Receipt" : "Invoice Settlement"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Receipt Header / Invoice Logo Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      isPaid ? Icons.check_circle_outline : Icons.receipt_long_outlined,
                      size: 64,
                      color: isPaid ? AppTheme.success : AppTheme.warning,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isPaid ? "PAYMENT SUCCESSFUL" : "PAYMENT DUE",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1.5,
                        color: isPaid ? AppTheme.success : AppTheme.warning,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormat.format(widget.billing.netAmount),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                    ),
                    if (widget.billing.discount > 0)
                      Text(
                        "Discount applied: ${currencyFormat.format(widget.billing.discount)}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const Divider(height: 32),
                    _invoiceRow("Invoice ID", widget.billing.id.substring(0, 10).toUpperCase()),
                    _invoiceRow("Patient Name", widget.billing.patientName ?? "Unknown Patient"),
                    _invoiceRow("Billing Date", dateFormat.format(widget.billing.createdAt)),
                    if (isPaid) ...[
                      _invoiceRow("Payment Method", widget.billing.paymentMethod ?? "Not specified"),
                      _invoiceRow("Status", "PAID", valueColor: AppTheme.success),
                    ] else ...[
                      _invoiceRow("Status", "UNPAID", valueColor: AppTheme.error),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Itemized Bill details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Itemized Charges",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.billing.billingItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 20),
                      itemBuilder: (context, idx) {
                        final item = widget.billing.billingItems[idx];
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.item,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              currencyFormat.format(item.cost),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        );
                      },
                    ),
                    const Divider(height: 36, thickness: 1.5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Amount",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          currencyFormat.format(widget.billing.totalAmount),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Action / Settlement details
            if (!isPaid) ...[
              if (isPatient) ...[
                // For Patients: Show payment instructions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Payment Instructions",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Please proceed to the hospital billing department to settle this invoice. Alternatively, transfer the net amount to the bank account below and present the proof of payment to the cashier.",
                          style: TextStyle(fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _invoiceRow("Bank Name", "Keystone Bank Ltd"),
                              _invoiceRow("Account Number", "1028345791"),
                              _invoiceRow("Account Name", "Healthcare Poly Clinic"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // For Admin/Staff: Allow recording payments directly
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Record Payment Settled",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedMethod,
                          decoration: const InputDecoration(labelText: "Payment Method"),
                          items: ['Cash', 'Card', 'Transfer']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedMethod = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isProcessing ? null : _processPayment,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                          child: _isProcessing
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Approve & Mark Paid"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ] else ...[
              // Print Receipt / Share proof
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Simulating receipt download..."), backgroundColor: AppTheme.success),
                  );
                },
                icon: const Icon(Icons.print_outlined),
                label: const Text("Print / Download PDF Receipt"),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _invoiceRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
