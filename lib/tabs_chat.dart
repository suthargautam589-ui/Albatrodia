import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tabs_chat.dart';

final supabase = Supabase.instance.client;

class ReelsTab extends StatelessWidget {
  const ReelsTab({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Reels Ready')));
}

class FeedPostsTab extends StatelessWidget {
  const FeedPostsTab({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Public Posts Ready')));
}

class SearchTab extends StatelessWidget {
  const SearchTab({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search'), backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
      body: FutureBuilder(
        future: supabase.from('profiles').select(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data as List;
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) => ListTile(title: Text(list[i]['full_name'] ?? ''), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatDetailScreen(otherUser: list[i])))),
          );
        },
      ),
    );
  }
}

class SettingsTab extends StatelessWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;
  const SettingsTab({super.key, required this.onThemeChanged, required this.isDarkMode});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
      body: ListView(
        children: [
          SwitchListTile(title: const Text('Dark Mode'), value: isDarkMode, onChanged: onThemeChanged),
          ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text('Logout'), onTap: () => supabase.auth.signOut()),
        ],
      ),
    );
  }
}
