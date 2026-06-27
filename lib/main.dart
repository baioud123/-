import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'screens/map_screen.dart';
import 'models/map_models.dart';

void main() {
  runApp(ArkApp());
}

class ArkApp extends StatefulWidget {
  @override
  State<ArkApp> createState() => _ArkAppState();
}

class _ArkAppState extends State<ArkApp> {
  Locale _locale = Locale('zh');

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'en' ? Locale('zh') : Locale('en');
    });
  }

  Future<List<GameMap>> loadMaps() async {
    final raw = await rootBundle.loadString('assets/maps.json');
    final data = jsonDecode(raw);
    return (data['maps'] as List).map((m) => GameMap.fromJson(m)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<GameMap>>(
      future: loadMaps(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        final maps = snap.data!;
        return MaterialApp(
          title: 'ARK Resource Finder',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(primarySwatch: Colors.blue),
          home: HomePage(maps: maps, locale: _locale, onToggleLocale: _toggleLocale),
        );
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final List<GameMap> maps;
  final Locale locale;
  final VoidCallback onToggleLocale;
  HomePage({required this.maps, required this.locale, required this.onToggleLocale});

  String t(String en, String zh) => locale.languageCode == 'en' ? en : zh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('ARK Resource Finder', '方舟资源查询器')),
        actions: [
          IconButton(icon: Icon(Icons.language), onPressed: onToggleLocale)
        ],
      ),
      body: ListView.builder(
        itemCount: maps.length,
        itemBuilder: (context, i) {
          final gm = maps[i];
          return ListTile(
            title: Text(locale.languageCode == 'en' ? gm.nameEn : gm.nameZh),
            subtitle: Text(gm.mapId),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => MapScreen(gameMap: gm, locale: locale),
            )),
          );
        },
      ),
    );
  }
}
