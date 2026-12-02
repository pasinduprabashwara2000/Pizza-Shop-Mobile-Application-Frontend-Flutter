import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pizza_app_front/models/customer_model.dart';

class CustomerService {

  static const baseUrl = 'http://192.168.1.10:/5000/api/customers';

  //CREATE CUSTOMER
  Future<void> createCustomer(Customer customer) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-type' : 'application/json'},
      body : jsonEncode(customer.toJson()),
    );

    if (response.statusCode != 201){
      throw Exception('Failed to Create Customer');
    }

  }

}