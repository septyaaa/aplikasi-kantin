import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.22.16:3000/api';

  // --- AUTH ---
  static register({
    required String nama,
    required String email,
    required String password,
    String role = 'pembeli',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'email': email,
        'password': password,
        'role': role,
      }),
    );
    return jsonDecode(response.body);
  }

  static login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }

  // --- MENU ---
  static getMenus({String? kategori}) async {
    final uri = kategori != null && kategori.isNotEmpty
        ? Uri.parse('$baseUrl/menus?kategori=$kategori')
        : Uri.parse('$baseUrl/menus');

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } else {
      throw Exception('Gagal memuat data menu (Kode: ${response.statusCode})');
    }
  }

  static addMenu({
    required String namaMenu,
    required String kategori,
    required int harga,
    required int stok,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/menus'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama_menu': namaMenu,
        'kategori': kategori,
        'harga': harga,
        'stok': stok,
      }),
    );
    return jsonDecode(response.body);
  }

  static updateMenu({
    required int id,
    required String namaMenu,
    required String kategori,
    required int harga,
    required int stok,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/menus/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama_menu': namaMenu,
        'kategori': kategori,
        'harga': harga,
        'stok': stok,
      }),
    );
    return jsonDecode(response.body);
  }

  static deleteMenu(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/menus/$id'));
    return jsonDecode(response.body);
  }

  // --- ORDERS ---
  static createOrder({
    required int userId,
    required String waktuAmbil,
    required int totalHarga,
    required List items,
    String catatan = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'waktu_ambil': waktuAmbil,
        'total_harga': totalHarga,
        'catatan': catatan,
        'items': items,
      }),
    );
    return jsonDecode(response.body);
  }

  static getOrders() async {
    final response = await http.get(Uri.parse('$baseUrl/orders'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } else {
      throw Exception('Gagal memuat data pesanan');
    }
  }

  static updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    return jsonDecode(response.body);
  }
}