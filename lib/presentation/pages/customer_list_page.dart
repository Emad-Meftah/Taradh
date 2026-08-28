import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:debt_manager/presentation/controllers/customer_controller.dart';
import 'package:debt_manager/presentation/pages/customer_statement_page.dart';

class CustomerListPage extends StatelessWidget {
  const CustomerListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CustomerController controller = Get.put(CustomerController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Debts'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.customers.isEmpty) {
          return const Center(child: Text('No customers found. Add one!'));
        }
        return ListView.builder(
          itemCount: controller.customers.length,
          itemBuilder: (context, index) {
            final customer = controller.customers[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(customer.name),
              subtitle: Text(customer.phone ?? 'No phone'),
              trailing: Text(
                '\$${customer.totalDebt.toStringAsFixed(2)}',
                style: TextStyle(
                  color: customer.totalDebt > 0 ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              onTap: () {
                Get.to(() => CustomerStatementPage(customer: customer));
              },
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCustomerDialog(context, controller),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  void _showAddCustomerDialog(BuildContext context, CustomerController controller) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    Get.defaultDialog(
      title: 'Add Customer',
      content: Column(
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: phoneController,
            decoration: const InputDecoration(labelText: 'Phone'),
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () {
          if (nameController.text.isNotEmpty) {
            controller.addCustomer(nameController.text, phoneController.text);
            Get.back();
            Get.snackbar('Success', 'Customer added');
          }
        },
        child: const Text('Save'),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: const Text('Cancel'),
      ),
    );
  }
}
