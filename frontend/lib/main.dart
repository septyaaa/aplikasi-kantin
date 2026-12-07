import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pre-Order Kantin & Snack',
    home: AuthGatePage(),
  ));
}

class AuthGatePage extends StatefulWidget {
  const AuthGatePage({super.key});

  @override
  State<AuthGatePage> createState() => _AuthGatePageState();
}

class _AuthGatePageState extends State<AuthGatePage> {
  bool _isRegister = false;
  bool _isLoading = false;

  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _rolePilihan = 'pembeli';

  Future<void> _submitAuth() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final nama = _namaCtrl.text.trim();

    if (email.isEmpty || password.isEmpty || (_isRegister && nama.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi data terlebih dahulu')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isRegister) {
        final res = await ApiService.register(
          nama: nama,
          email: email,
          password: password,
          role: _rolePilihan,
        );
        if (!mounted) return;
        if (res['status'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message']?.toString() ?? 'Registrasi berhasil! Silakan login.')),
          );
          setState(() => _isRegister = false);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message']?.toString() ?? 'Registrasi gagal')),
          );
        }
      } else {
        final res = await ApiService.login(
          email: email,
          password: password,
        );
        if (!mounted) return;
        if (res['status'] == true && res['data'] != null) {
          final userData = res['data'] as Map<String, dynamic>;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => KantinHomePage(currentUser: userData),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message']?.toString() ?? 'Login gagal')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRegister ? 'Daftar Akun Kantin' : 'Login Kantin'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isRegister ? 'Buat Akun Baru' : 'Masuk ke Pre-Order Kantin',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (_isRegister) ...[
                  TextField(
                    controller: _namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _rolePilihan,
                    decoration: const InputDecoration(
                      labelText: 'Peran / Role',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'pembeli', child: Text('Pembeli')),
                      DropdownMenuItem(value: 'penjual', child: Text('Penjual')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _rolePilihan = val);
                    },
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Memproses...'
                        : (_isRegister ? 'Daftar' : 'Login'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(
                    _isRegister
                        ? 'Sudah punya akun? Login di sini'
                        : 'Belum punya akun? Register di sini',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KantinHomePage extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  const KantinHomePage({super.key, required this.currentUser});

  @override
  State<KantinHomePage> createState() => _KantinHomePageState();
}

class _KantinHomePageState extends State<KantinHomePage> {
  late bool _isPenjual;
  int _navIndex = 0;

  int get _userId => int.tryParse(widget.currentUser['id'].toString()) ?? 1;
  String get _userName => widget.currentUser['nama']?.toString() ?? 'User';

  @override
  void initState() {
    super.initState();
    _isPenjual = widget.currentUser['role']?.toString() == 'penjual';
  }

  void _gantiRole(bool penjual) {
    setState(() {
      _isPenjual = penjual;
      _navIndex = 0;
    });
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthGatePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _isPenjual
        ? [
      PenjualKelolaMenuTab(
        userName: _userName,
        onSwitchRole: () => _gantiRole(false),
        onLogout: _logout,
      ),
      PenjualPesananTab(
        userName: _userName,
        onSwitchRole: () => _gantiRole(false),
        onLogout: _logout,
      ),
    ]
        : [
      PembeliMenuTab(
        userId: _userId,
        userName: _userName,
        onSwitchRole: () => _gantiRole(true),
        onLogout: _logout,
      ),
      PembeliRiwayatTab(
        userId: _userId,
        userName: _userName,
        onSwitchRole: () => _gantiRole(true),
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        selectedItemColor: _isPenjual ? Colors.deepOrange : Colors.orange,
        onTap: (idx) => setState(() => _navIndex = idx),
        items: _isPenjual
            ? const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Kelola Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Pesanan Masuk',
          ),
        ]
            : const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu Kantin',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Pesanan Saya',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODE PEMBELI
// ============================================================================

class PembeliMenuTab extends StatefulWidget {
  final int userId;
  final String userName;
  final VoidCallback onSwitchRole;
  final VoidCallback onLogout;

  const PembeliMenuTab({
    super.key,
    required this.userId,
    required this.userName,
    required this.onSwitchRole,
    required this.onLogout,
  });

  @override
  State<PembeliMenuTab> createState() => _PembeliMenuTabState();
}

class _PembeliMenuTabState extends State<PembeliMenuTab> {
  String? _selectedKategori;
  late Future<dynamic> _menuFuture;

  final List<dynamic> _kategoriList = [
    {'label': 'Semua', 'value': null},
    {'label': 'Makanan Berat', 'value': 'makanan_berat'},
    {'label': 'Makanan Ringan', 'value': 'makanan_ringan'},
    {'label': 'Minuman', 'value': 'minuman'},
  ];

  @override
  void initState() {
    super.initState();
    _menuFuture = ApiService.getMenus();
  }

  Future<void> _refreshMenus() async {
    setState(() {
      _menuFuture = ApiService.getMenus(kategori: _selectedKategori);
    });
  }

  void _bukaFormPreOrder(Map<String, dynamic> menu) {
    final jumlahCtrl = TextEditingController(text: '1');
    final waktuCtrl = TextEditingController(text: '12:00');
    final catatanCtrl = TextEditingController();
    final stokMaks = int.tryParse(menu['stok'].toString()) ?? 0;
    final hargaSatuan = int.tryParse(menu['harga'].toString()) ?? 0;
    final menuId = int.tryParse(menu['id'].toString()) ?? 1;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pre-Order: ${menu['nama_menu'] ?? 'Menu'}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pemesan: ${widget.userName} (ID: ${widget.userId})'),
              const SizedBox(height: 6),
              Text('Harga: Rp $hargaSatuan | Stok: $stokMaks'),
              const SizedBox(height: 10),
              TextField(
                controller: jumlahCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: waktuCtrl,
                decoration: const InputDecoration(
                  labelText: 'Waktu Ambil (cth: 12:00)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: catatanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final jumlah = int.tryParse(jumlahCtrl.text.trim()) ?? 0;
              if (jumlah <= 0 || jumlah > stokMaks) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Jumlah tidak valid / melebihi stok')),
                );
                return;
              }

              final subtotal = hargaSatuan * jumlah;
              final waktuAmbil =
              waktuCtrl.text.trim().isEmpty ? '12:00' : waktuCtrl.text.trim();

              Navigator.pop(context);
              try {
                final res = await ApiService.createOrder(
                  userId: widget.userId,
                  waktuAmbil: waktuAmbil,
                  totalHarga: subtotal,
                  catatan: catatanCtrl.text.trim(),
                  items: [
                    {
                      'menu_id': menuId,
                      'jumlah': jumlah,
                      'subtotal': subtotal,
                    }
                  ],
                );
                if (!mounted) return;
                final pesan = res['error'] != null
                    ? '${res['message']}: ${res['error']}'
                    : (res['message']?.toString() ?? 'Pre-order berhasil dibuat');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(pesan)),
                );
                await _refreshMenus();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal memesan: $e')),
                );
              }
            },
            child: const Text('Pesan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kantin (Pembeli)'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: widget.onSwitchRole,
            icon: const Icon(Icons.storefront, color: Colors.white),
            label: const Text('Penjual', style: TextStyle(color: Colors.white)),
          ),
          IconButton(onPressed: _refreshMenus, icon: const Icon(Icons.refresh)),
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _kategoriList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _kategoriList[index] as Map<String, dynamic>;
                final String? val = item['value'] as String?;
                return ChoiceChip(
                  label: Text(item['label'].toString()),
                  selected: _selectedKategori == val,
                  selectedColor: Colors.orange.shade200,
                  onSelected: (_) {
                    setState(() {
                      _selectedKategori = val;
                      _menuFuture = ApiService.getMenus(kategori: _selectedKategori);
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<dynamic>(
              future: _menuFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error:\n${snapshot.error}'));
                }
                final menus = (snapshot.data as List<dynamic>?) ?? [];
                if (menus.isEmpty) {
                  return const Center(child: Text('Belum ada menu.'));
                }
                return ListView.builder(
                  itemCount: menus.length,
                  itemBuilder: (context, index) {
                    final menu = menus[index] as Map<String, dynamic>;
                    final stok = int.tryParse(menu['stok'].toString()) ?? 0;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(
                          menu['nama_menu']?.toString() ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Kategori: ${menu['kategori']}\nHarga: Rp ${menu['harga']} | Stok: $stok',
                        ),
                        isThreeLine: true,
                        trailing: ElevatedButton(
                          onPressed: stok > 0 ? () => _bukaFormPreOrder(menu) : null,
                          child: const Text('Pre-Order'),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PembeliRiwayatTab extends StatefulWidget {
  final int userId;
  final String userName;
  final VoidCallback onSwitchRole;
  final VoidCallback onLogout;

  const PembeliRiwayatTab({
    super.key,
    required this.userId,
    required this.userName,
    required this.onSwitchRole,
    required this.onLogout,
  });

  @override
  State<PembeliRiwayatTab> createState() => _PembeliRiwayatTabState();
}

class _PembeliRiwayatTabState extends State<PembeliRiwayatTab> {
  late Future<dynamic> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService.getOrders();
  }

  Future<void> _refreshOrders() async {
    setState(() => _ordersFuture = ApiService.getOrders());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: widget.onSwitchRole,
            icon: const Icon(Icons.storefront, color: Colors.white),
            label: const Text('Penjual', style: TextStyle(color: Colors.white)),
          ),
          IconButton(onPressed: _refreshOrders, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: FutureBuilder<dynamic>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error:\n${snapshot.error}'));
          }
          final orders = (snapshot.data as List<dynamic>?) ?? [];
          if (orders.isEmpty) {
            return const Center(child: Text('Belum ada pesanan.'));
          }
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final o = orders[index] as Map<String, dynamic>;
              final catatan = (o['catatan'] ?? '').toString();
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(
                    'Order #${o['id']} — ${o['nama_pemesan'] ?? 'Pembeli'}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Waktu Ambil: ${o['waktu_ambil']} | Total: Rp ${o['total_harga']}\nStatus: ${o['status']}${catatan.isNotEmpty ? ' | Catatan: $catatan' : ''}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODE PENJUAL
// ============================================================================

class PenjualKelolaMenuTab extends StatefulWidget {
  final String userName;
  final VoidCallback onSwitchRole;
  final VoidCallback onLogout;

  const PenjualKelolaMenuTab({
    super.key,
    required this.userName,
    required this.onSwitchRole,
    required this.onLogout,
  });

  @override
  State<PenjualKelolaMenuTab> createState() => _PenjualKelolaMenuTabState();
}

class _PenjualKelolaMenuTabState extends State<PenjualKelolaMenuTab> {
  late Future<dynamic> _menuFuture;

  @override
  void initState() {
    super.initState();
    _menuFuture = ApiService.getMenus();
  }

  Future<void> _refresh() async {
    setState(() => _menuFuture = ApiService.getMenus());
  }

  void _bukaFormMenu({Map<String, dynamic>? existingMenu}) {
    final isEdit = existingMenu != null;
    final namaCtrl = TextEditingController(
      text: existingMenu?['nama_menu']?.toString() ?? '',
    );
    final hargaCtrl = TextEditingController(
      text: existingMenu?['harga']?.toString() ?? '',
    );
    final stokCtrl = TextEditingController(
      text: existingMenu?['stok']?.toString() ?? '10',
    );
    String kategori = existingMenu?['kategori']?.toString() ?? 'makanan_ringan';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Menu' : 'Tambah Menu Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Menu',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'makanan_berat', child: Text('Makanan Berat')),
                    DropdownMenuItem(value: 'makanan_ringan', child: Text('Makanan Ringan')),
                    DropdownMenuItem(value: 'minuman', child: Text('Minuman')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => kategori = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stokCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nama = namaCtrl.text.trim();
                final harga = int.tryParse(hargaCtrl.text.trim()) ?? 0;
                final stok = int.tryParse(stokCtrl.text.trim()) ?? 0;

                if (nama.isEmpty || harga <= 0 || stok < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Isi nama, harga, dan stok dengan benar')),
                  );
                  return;
                }

                Navigator.pop(context);
                try {
                  final res = isEdit
                      ? await ApiService.updateMenu(
                    id: int.parse(existingMenu['id'].toString()),
                    namaMenu: nama,
                    kategori: kategori,
                    harga: harga,
                    stok: stok,
                  )
                      : await ApiService.addMenu(
                    namaMenu: nama,
                    kategori: kategori,
                    harga: harga,
                    stok: stok,
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message']?.toString() ?? 'Tersimpan!')),
                  );
                  await _refresh();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan menu: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _hapusMenu(Map<String, dynamic> menu) async {
    final id = int.tryParse(menu['id'].toString());
    if (id == null) return;
    try {
      final res = await ApiService.deleteMenu(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'Menu dihapus')),
      );
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus menu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Menu (Penjual)'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: widget.onSwitchRole,
            icon: const Icon(Icons.person, color: Colors.white),
            label: const Text('Pembeli', style: TextStyle(color: Colors.white)),
          ),
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaFormMenu(),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<dynamic>(
        future: _menuFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error:\n${snapshot.error}'));
          }
          final menus = (snapshot.data as List<dynamic>?) ?? [];
          if (menus.isEmpty) {
            return const Center(child: Text('Belum ada menu. Tekan + untuk menambah.'));
          }
          return ListView.builder(
            itemCount: menus.length,
            itemBuilder: (context, index) {
              final menu = menus[index] as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(
                    menu['nama_menu']?.toString() ?? '-',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Kategori: ${menu['kategori']}\nHarga: Rp ${menu['harga']} | Stok: ${menu['stok']}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _bukaFormMenu(existingMenu: menu),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _hapusMenu(menu),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PenjualPesananTab extends StatefulWidget {
  final String userName;
  final VoidCallback onSwitchRole;
  final VoidCallback onLogout;

  const PenjualPesananTab({
    super.key,
    required this.userName,
    required this.onSwitchRole,
    required this.onLogout,
  });

  @override
  State<PenjualPesananTab> createState() => _PenjualPesananTabState();
}

class _PenjualPesananTabState extends State<PenjualPesananTab> {
  late Future<dynamic> _ordersFuture;
  final List<String> _statusOptions = [
    'menunggu',
    'diproses',
    'siap_diambil',
    'selesai',
    'dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService.getOrders();
  }

  Future<void> _refresh() async {
    setState(() => _ordersFuture = ApiService.getOrders());
  }

  Future<void> _ubahStatus(int orderId, String newStatus) async {
    try {
      final res = await ApiService.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'Status diubah ke $newStatus'),
        ),
      );
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Masuk (Penjual)'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: widget.onSwitchRole,
            icon: const Icon(Icons.person, color: Colors.white),
            label: const Text('Pembeli', style: TextStyle(color: Colors.white)),
          ),
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: FutureBuilder<dynamic>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error:\n${snapshot.error}'));
          }
          final orders = (snapshot.data as List<dynamic>?) ?? [];
          if (orders.isEmpty) {
            return const Center(child: Text('Belum ada pesanan masuk.'));
          }
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final o = orders[index] as Map<String, dynamic>;
              final orderId = int.tryParse(o['id'].toString()) ?? 0;
              final currentStatus = _statusOptions.contains(o['status']?.toString())
                  ? o['status'].toString()
                  : 'menunggu';
              final catatan = (o['catatan'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(
                    'Order #$orderId — ${o['nama_pemesan'] ?? 'Pembeli'}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Waktu Ambil: ${o['waktu_ambil']} | Total: Rp ${o['total_harga']}${catatan.isNotEmpty ? '\nCatatan: $catatan' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: DropdownButton<String>(
                    value: currentStatus,
                    items: _statusOptions
                        .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null && orderId > 0) {
                        _ubahStatus(orderId, val);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}