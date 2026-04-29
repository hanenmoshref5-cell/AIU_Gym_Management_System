import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../models/payment.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/custom_button.dart';

class PaymentReceiptScreen extends StatefulWidget {
  const PaymentReceiptScreen({super.key});

  @override
  State<PaymentReceiptScreen> createState() => _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends State<PaymentReceiptScreen> {
  final _ctrl = Get.find<MembershipController>();
  PaymentModel? _payment;
  bool          _loading = true;

  @override
  void initState() {
    super.initState();
    final paymentId = Get.arguments as int?;
    if (paymentId != null) _loadPayment(paymentId);
  }

  Future<void> _loadPayment(int id) async {
    final p = await _ctrl.getPaymentById(id);
    setState(() {
      _payment = p;
      _loading  = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Payment Receipt'),
      body: _loading
          ? const LoadingIndicator()
          : _payment == null
              ? const Center(
                  child: Text('Receipt not found',
                      style: TextStyle(color: AppColors.textSecondary)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildReceipt(_payment!),
                      const SizedBox(height: 24),
                      CustomButton(
                        label:    'Close',
                        variant:  ButtonVariant.outlined,
                        onPressed:Get.back,
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildReceipt(PaymentModel p) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: AppColors.surfaceBorder),
        boxShadow: [
          BoxShadow(
            color:       Colors.black.withOpacity(0.2),
            blurRadius:  20,
            offset:      const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient:     AppColors.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    color: Colors.black, size: 40),
                const SizedBox(height: 12),
                const Text('Payment Receipt',
                    style: TextStyle(
                        fontSize:   20,
                        fontWeight: FontWeight.w800,
                        color:      Colors.black)),
                const SizedBox(height: 4),
                Text('Receipt #${p.id?.toString().padLeft(6, '0') ?? '000001'}',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),

          // ── Dashed Divider ────────────────────────────────
          _dashedDivider(),

          // ── Body ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _receiptRow('Member',          p.memberName  ?? '—'),
                _receiptRow('Plan',            p.membershipTypeName ?? '—'),
                _receiptRow('Membership No.',  p.membershipNumber   ?? '—'),
                _receiptRow('Payment Date',
                    AppFormatters.formatDateTime(p.paymentDate)),
                _receiptRow('Payment Method',
                    AppFormatters.paymentMethodLabel(p.paymentMethod)),
                if (p.notes != null && p.notes!.isNotEmpty)
                  _receiptRow('Notes', p.notes!),
                if (p.createdByName != null)
                  _receiptRow('Processed By', p.createdByName!),
              ],
            ),
          ),

          // ── Dashed Divider ────────────────────────────────
          _dashedDivider(),

          // ── Amount ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('TOTAL PAID',
                    style: TextStyle(
                        fontSize:   14,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textSecondary,
                        letterSpacing: 1)),
                Text(AppFormatters.formatCurrency(p.amount),
                    style: const TextStyle(
                        fontSize:   28,
                        fontWeight: FontWeight.w900,
                        color:      AppColors.primary)),
              ],
            ),
          ),

          // ── Footer ────────────────────────────────────────
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color:        AppColors.surfaceLight,
              borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20)),
            ),
            child: const Column(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 28),
                SizedBox(height: 6),
                Text('Payment Successful',
                    style: TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.success)),
                SizedBox(height: 2),
                Text('Thank you for your payment',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textHint)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textHint)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize:   13,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary),
                textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }

  Widget _dashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(
          30,
          (_) => Expanded(
            child: Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              color:  AppColors.surfaceBorder,
            ),
          ),
        ),
      ),
    );
  }
}
