import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../services/vodafone_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../models/card_model.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _msisdn;
  int _selectedCategory = 0;
  final Map<String, bool> _loadingCards = {};

  final List<String> _categories = ['الكل', 'فكة', 'مارد'];

  final List<CardModel> _cards = [
    CardModel(id: 'Fakka_2.5_Unite',   title: 'فكة 2.5',   price: 2.5,  type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_2.5_Social',  title: 'فكة 2.5 سوشيال', price: 2.5, type: 'فكة', icon: Icons.wifi),
    CardModel(id: 'Fakka_4.25_Unite',  title: 'فكة 4.25',  price: 4.25, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_4.25_Social', title: 'فكة 4.25 سوشيال', price: 4.25, type: 'فكة', icon: Icons.wifi),
    CardModel(id: 'Fakka_7_Unite',     title: 'فكة 7',     price: 7.0,  type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_7_Social',    title: 'فكة 7 سوشيال',   price: 7.0,  type: 'فكة',  icon: Icons.wifi),
    CardModel(id: 'Fakka_9_Unite',     title: 'فكة 9',     price: 9.0,  type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_9_Social',    title: 'فكة 9 سوشيال',   price: 9.0,  type: 'فكة',  icon: Icons.wifi),
    CardModel(id: 'Fakka_10.5_Unite',  title: 'فكة 10.5',  price: 10.5, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_11.5_Unite',  title: 'فكة 11.5',  price: 11.5, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_12_Unite',    title: 'فكة 12',    price: 12.0, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_13_Unite',    title: 'فكة 13',    price: 13.0, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_15.5_Unite',  title: 'فكة 15.5',  price: 15.5, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_16.5_Unite',  title: 'فكة 16.5',  price: 16.5, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_17.5_Unite',  title: 'فكة 17.5',  price: 17.5, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Fakka_19.5_NewUnite', title: 'فكة 19.5', price: 19.5, type: 'فكة', icon: Icons.bolt),
    CardModel(id: 'Fakka_26_Unite',    title: 'فكة 26',    price: 26.0, type: 'فكة',  icon: Icons.bolt),
    CardModel(id: 'Mared_10_Minuts',   title: 'مارد دقائق', price: 10.0, type: 'مارد', icon: Icons.phone),
    CardModel(id: 'Mared_10_Flexs',    title: 'مارد فليكس', price: 10.0, type: 'مارد', icon: Icons.swap_horiz),
    CardModel(id: 'Mared_10_Social',   title: 'مارد سوشيال', price: 10.0, type: 'مارد', icon: Icons.share),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final msisdn = await AuthService.getMsisdn();
    setState(() => _msisdn = msisdn);
  }

  List<CardModel> get _filtered {
    if (_selectedCategory == 0) return _cards;
    final cat = _categories[_selectedCategory];
    return _cards.where((c) => c.type == cat).toList();
  }

  Future<void> _buyCard(CardModel card) async {
    final confirm = await _showConfirmDialog(card);
    if (!confirm) return;

    setState(() => _loadingCards[card.id] = true);

    final token = await AuthService.getToken();
    final msisdn = await AuthService.getMsisdn();

    if (token == null || msisdn == null) {
      _logout();
      return;
    }

    final result = await VodafoneService.purchaseCard(
      token: token,
      msisdn: msisdn,
      cardId: card.id,
    );

    if (!mounted) return;
    setState(() => _loadingCards[card.id] = false);

    if (result['success']) {
      _showResultDialog(true, 'تم شراء ${card.title} بنجاح! ✅');
    } else {
      if (result['expired'] == true) {
        _logout();
        return;
      }
      _showResultDialog(false, result['message'] ?? 'فشلت العملية');
    }
  }

  Future<bool> _showConfirmDialog(CardModel card) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: const Text('تأكيد الشراء',
                style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(card.icon, size: 48, color: AppTheme.primary),
                const SizedBox(height: 12),
                Text(card.title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${card.price} جنيه',
                    style: const TextStyle(
                        fontSize: 22,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء',
                    style: TextStyle(color: AppTheme.textGray)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('اشتري دلوقتي'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showResultDialog(bool success, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              size: 64,
              color: success ? AppTheme.success : Colors.red,
            ),
            const SizedBox(height: 12),
            Text(msg, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(context),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('فكة ومارد',
                style: TextStyle(fontWeight: FontWeight.bold)),
            if (_msisdn != null)
              Text(_msisdn!,
                  style: const TextStyle(fontSize: 12,
                      fontWeight: FontWeight.normal)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'تسجيل خروج',
          ),
        ],
      ),
      body: Column(
        children: [
          // Categories
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _categories.length,
                (i) => GestureDetector(
                  onTap: () => setState(() => _selectedCategory = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedCategory == i
                          ? AppTheme.primary
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      _categories[i],
                      style: TextStyle(
                        color: _selectedCategory == i
                            ? Colors.white
                            : AppTheme.textGray,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Cards Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _filtered.length,
              itemBuilder: (ctx, i) {
                final card = _filtered[i];
                final isLoading = _loadingCards[card.id] == true;
                return _CardTile(
                  card: card,
                  isLoading: isLoading,
                  onTap: isLoading ? null : () => _buyCard(card),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Card Tile Widget =====
class _CardTile extends StatelessWidget {
  final CardModel card;
  final bool isLoading;
  final VoidCallback? onTap;

  const _CardTile(
      {required this.card, required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = card.type == 'فكة' ? AppTheme.primary : Colors.deepPurple;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: isLoading
            ? Center(
                child: SpinKitThreeBounce(color: color, size: 24))
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(card.icon, color: color, size: 28),
                    ),
                    const SizedBox(height: 10),
                    Text(card.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('${card.price} ج.م',
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ],
                ),
              ),
      ),
    );
  }
}
