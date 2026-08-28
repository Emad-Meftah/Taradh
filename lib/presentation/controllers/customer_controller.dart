import 'package:get/get.dart';
import 'package:debt_manager/domain/entities/customer.dart';
import 'package:debt_manager/data/repositories_impl/customer_repository_impl.dart';

class CustomerController extends GetxController {
  final CustomerRepositoryImpl _repository = CustomerRepositoryImpl();
  
  var customers = <Customer>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCustomers();
  }

  void fetchCustomers() async {
    try {
      isLoading(true);
      var fetchedCustomers = await _repository.getCustomers();
      customers.assignAll(fetchedCustomers);
    } finally {
      isLoading(false);
    }
  }

  Future<void> addCustomer(String name, String phone) async {
    final customer = Customer(
      name: name,
      phone: phone.isEmpty ? null : phone,
      totalDebt: 0.0,
    );
    await _repository.addCustomer(customer);
    fetchCustomers();
  }

  Future<void> deleteCustomer(int id) async {
    await _repository.deleteCustomer(id);
    fetchCustomers();
  }
}
