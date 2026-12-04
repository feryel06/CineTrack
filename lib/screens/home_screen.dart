import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import 'my_list_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthService>();
    context.read<LibraryService>().load(auth.userId!);
  }

  Future<void> _logout() async {
    context.read<LibraryService>().clear();
    await context.read<AuthService>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthService>().email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Découvrir' : 'Mes listes'),
        actions: [
          Center(
              child: Text(email, style: Theme.of(context).textTheme.bodySmall)),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: IndexedStack(
          index: _index,
          children: const [SearchScreen(), MyListScreen()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
              icon: Icon(Icons.video_library), label: 'Mes listes'),
        ],
      ),
    );
  }
}
