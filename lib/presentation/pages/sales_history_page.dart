import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:debt_manager/data/repositories_impl/invoice_repository_impl.dart';
import 'package:debt_manager/domain/entities/invoice.dart';
import 'package:debt_manager/presentation/pages/invoice_details_page.dart';

class SalesHistoryPage extends StatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  State<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends State<SalesHistoryPage> {
  final _invoiceRepo = InvoiceRepositoryImpl();
  List<Invoice> _invoices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchInvoices();
  }

  Future<void> _fetchInvoices() async {
    final invoices = await _invoiceRepo.getInvoices();
    setState(() {
      _invoices = invoices;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales & Invoices History'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _invoices.isEmpty
              ? const Center(child: Text('No invoices found.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _invoices.length,
                  itemBuilder: (context, index) {
                    final invoice = _invoices[index];
                    final date = invoice.date;
                    final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: invoice.isDebt ? Colors.redAccent.withOpacity(0.2) : Colors.green.withOpacity(0.2),
                          child: Icon(
                            invoice.isDebt ? Icons.money_off : Icons.attach_money,
                            color: invoice.isDebt ? Colors.red : Colors.green,
                          ),
                        ),
                        title: Text('Invoice #${invoice.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('$formattedDate\n${invoice.isDebt ? 'Debt' : 'Cash'}'),
                        isThreeLine: true,
                        trailing: Text(
                          '\$${invoice.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          Get.to(() => InvoiceDetailsPage(invoice: invoice));
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
