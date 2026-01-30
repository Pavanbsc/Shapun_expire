import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import '../../services/auth_service.dart';
import '../../services/item_service.dart';
// import '../../auth/login_screen.dart';
import 'upload_screen.dart';
import 'widgets/expiry_card.dart';
import '../../theme/app_theme.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  List<ExpiryItem> _allItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() => _isLoading = true);
    final service = Provider.of<ItemService>(context, listen: false);
    final items = await service.getItems();
    if (mounted) {
      setState(() {
        _allItems = items;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter items based on index (logic mapped to tabs previously)
    // 0: Due Soon (Home), 1: Active (Safe), 2: Expired (History)
    List<ExpiryItem> displayItems;
    String title;

    switch (_currentIndex) {
      case 0:
        title = 'Due Soon';
        displayItems = _allItems
            .where((i) => i.daysRemaining >= 0 && i.daysRemaining <= 60)
            .toList();
        break;
      case 1:
        title = 'Active Items';
        displayItems = _allItems.where((i) => i.daysRemaining > 60).toList();
        break;
      case 2:
        title = 'History';
        displayItems = _allItems.where((i) => i.daysRemaining < 0).toList();
        break;
      default:
        title = 'Home';
        displayItems = _allItems;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchItems,
              child: displayItems.isEmpty
                  ? Center(
                      child: FadeIn(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 80,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No items found',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        top: 16,
                        bottom: 80,
                        left: 16,
                        right: 16,
                      ),
                      itemCount: displayItems.length,
                      itemBuilder: (context, index) {
                        return FadeInUp(
                          delay: Duration(milliseconds: index * 100),
                          child: ExpiryCard(item: displayItems[index]),
                        );
                      },
                    ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Due Soon',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_outlined),
            selectedIcon: Icon(Icons.verified),
            label: 'Active',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Expired',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const UploadScreen()));
          _fetchItems();
        },
        label: const Text('New Item'),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
