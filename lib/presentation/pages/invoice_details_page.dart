import 'package:flutter/material.dart';
import 'package:debt_manager/data/repositories_impl/invoice_repository_impl.dart';
import 'package:debt_manager/domain/entities/invoice.dart';
import 'package:share_plus/share_plus.dart';

class InvoiceDetailsPage extends StatefulWidget {
  final Invoice invoice;
  const InvoiceDetailsPage({super.key, required this.invoice});

  @override
  State<InvoiceDetailsPage> createState() => _InvoiceDetailsPageState();
}

class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
  final _invoiceRepo = InvoiceRepositoryImpl();
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final items = await _invoiceRepo.getInvoiceDetails(widget.invoice.id!);
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  void _shareInvoice() {
    final date = widget.invoice.date;
    final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    
    StringBuffer sb = StringBuffer();
    sb.writeln('=== GROCERY STORE RECEIPT ===');
    sb.writeln('Invoice #${widget.invoice.id}');
    sb.writeln('Date: $formattedDate');
    sb.writeln('Type: ${widget.invoice.isDebt ? "Debt" : "Cash"}');
    if (widget.invoice.notes != null && widget.invoice.notes!.isNotEmpty) {
      sb.writeln('Notes: ${widget.invoice.notes}');
    }
    sb.writeln('-----------------------------');
    for (var item in _items) {
      final name = item['product_name'] ?? 'Unknown';
      final qty = item['quantity'];
      final price = (item['price'] as num).toDouble().toStringAsFixed(2);
      final total = (item['total'] as num).toDouble().toStringAsFixed(2);
      sb.writeln('$name');
      sb.writeln('  $qty x \$$price = \$$total');
    }
    sb.writeln('-----------------------------');
    sb.writeln('GRAND TOTAL: \$${widget.invoice.totalAmount.toStringAsFixed(2)}');
    sb.writeln('=============================');
    sb.writeln('Thank you for your business!');

    Share.share(sb.toString(), subject: 'Invoice #${widget.invoice.id} Details');
  }

  @override
  Widget build(BuildContext context) {
    final date = widget.invoice.date;
    final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text('Invoice #${widget.invoice.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isLoading ? null : _shareInvoice,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('STORE RECEIPT', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 8),
                    if (widget.invoice.holderName != null && widget.invoice.holderName!.isNotEmpty)
                      Text('Holder: ${widget.invoice.holderName}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('Invoice #${widget.invoice.id}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(formattedDate, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.invoice.isDebt ? Colors.red[100] : Colors.green[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.invoice.isDebt ? 'DEBT' : 'CASH',
                          style: TextStyle(color: widget.invoice.isDebt ? Colors.red[900] : Colors.green[900], fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(thickness: 2),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(flex: 3, child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text('Total', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                    const Divider(thickness: 2),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['product_name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text('\$${(item['price'] as num).toDouble().toStringAsFixed(2)} each', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text('${item['quantity']}', textAlign: TextAlign.center),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text('\$${(item['total'] as num).toDouble().toStringAsFixed(2)}', textAlign: TextAlign.right),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(thickness: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('GRAND TOTAL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('\$${widget.invoice.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (widget.invoice.notes != null && widget.invoice.notes!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                        child: Text('Notes: ${widget.invoice.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
