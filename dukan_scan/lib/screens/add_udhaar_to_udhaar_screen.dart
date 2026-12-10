import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/udhaar_provider.dart';

class AddBillToUdhaarScreen extends StatefulWidget {
  final String prefilledItems;
  final double prefilledAmount;

  const AddBillToUdhaarScreen({
    super.key,
    required this.prefilledItems,
    required this.prefilledAmount,
  });

  @override
  State<AddBillToUdhaarScreen> createState() => _AddBillToUdhaarScreenState();
}

class _AddBillToUdhaarScreenState extends State<AddBillToUdhaarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  late final TextEditingController _itemsController;
  late final TextEditingController _amountController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _itemsController = TextEditingController(text: widget.prefilledItems);
    _amountController = TextEditingController(
      text: widget.prefilledAmount.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _itemsController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveUdhaarBill() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final udhaarProvider = context.read<UdhaarProvider>();
      final billingProvider = context.read<BillingProvider>();

      await udhaarProvider.addUdhaarFromBill(
        customerName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        itemsDescription: _itemsController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
      );

      await billingProvider.deductStockForUdhaar();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ادھار کھاتے میں محفوظ ہو گیا!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('مسئلہ آ گیا: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ادھار کھاتہ انٹری')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'گاہک کا نام (Customer Name) *',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'نام لکھنا ضروری ہے'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'فون نمبر (Phone Number)',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _itemsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'چیز کا نام / تفصیل (Items)',
                  prefixIcon: Icon(Icons.shopping_bag),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'تفصیل لکھیں' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'قیمت / کل رقم (Price) *',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || double.tryParse(val) == null
                    ? 'درست رقم لکھیں'
                    : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveUdhaarBill,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isSaving
                        ? 'محفوظ ہو رہا ہے...'
                        : 'ادھار محفوظ کریں (Save)',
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