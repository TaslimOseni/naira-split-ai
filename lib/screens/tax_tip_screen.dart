import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/split_provider.dart';
import 'summary_screen.dart';

class TaxTipScreen extends StatefulWidget {
  const TaxTipScreen({super.key});

  @override
  State<TaxTipScreen> createState() => _TaxTipScreenState();
}

class _TaxTipScreenState extends State<TaxTipScreen> {
  final _taxController = TextEditingController();
  final _tipController = TextEditingController();

  bool _isTaxPercentage = true;
  bool _isTipPercentage = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<SplitProvider>();
    _isTaxPercentage = provider.isTaxPercentage;
    _isTipPercentage = provider.isTipPercentage;
    if (provider.taxAmount > 0) {
      _taxController.text = provider.taxAmount.toStringAsFixed(2);
    }
    if (provider.tipAmount > 0) {
      _tipController.text = provider.tipAmount.toStringAsFixed(2);
    }
  }

  void _saveAndProceed() {
    final provider = context.read<SplitProvider>();
    final taxAmount = double.tryParse(_taxController.text) ?? 0.0;
    final tipAmount = double.tryParse(_tipController.text) ?? 0.0;

    provider.setTax(taxAmount, _isTaxPercentage);
    provider.setTip(tipAmount, _isTipPercentage);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SummaryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tax & Tip')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tax',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taxController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixText: _isTaxPercentage ? '' : '₦ ',
                      suffixText: _isTaxPercentage ? '%' : '',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ToggleButtons(
                  isSelected: [_isTaxPercentage, !_isTaxPercentage],
                  onPressed: (index) {
                    setState(() {
                      _isTaxPercentage = index == 0;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('%'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('₦'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Tip',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tipController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixText: _isTipPercentage ? '' : '₦ ',
                      suffixText: _isTipPercentage ? '%' : '',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ToggleButtons(
                  isSelected: [_isTipPercentage, !_isTipPercentage],
                  onPressed: (index) {
                    setState(() {
                      _isTipPercentage = index == 0;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('%'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('₦'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveAndProceed,
                child: const Text('Calculate Split'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
