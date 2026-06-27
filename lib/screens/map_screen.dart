import 'package:flutter/material.dart';
import '../models/map_models.dart';

class MapScreen extends StatelessWidget {
  final GameMap gameMap;
  final Locale locale;
  MapScreen({required this.gameMap, required this.locale});

  String t(String en, String zh) => locale.languageCode == 'en' ? en : zh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(locale.languageCode == 'en' ? gameMap.nameEn : gameMap.nameZh),
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              return InteractiveViewer(
                panEnabled: true,
                boundaryMargin: EdgeInsets.all(100),
                minScale: 0.5,
                maxScale: 5.0,
                child: Stack(
                  children: [
                    // Map image (network). 如果你有线上图片 URL，替换 gameMap.imageUrl
                    Positioned.fill(
                      child: Image.network(gameMap.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) {
                        return Container(color: Colors.grey[300], child: Center(child: Text('地图图片加载失败，请检查 image_url')));
                      }),
                    ),
                    // Pins
                    ...buildPins(width, height)
                  ],
                ),
              );
            }),
          ),
          // 简单资源列表过滤（显示资源种类）
          Container(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: gameMap.resources.map((r) {
                return GestureDetector(
                  onTap: () {
                    // TODO: 选中资源过滤/定位
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text((locale.languageCode=='en'?r.nameEn:r.nameZh)+' 过滤暂未实现')));
                  },
                  child: Container(
                    width: 140,
                    margin: EdgeInsets.all(8),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(8), color: Colors.white70),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, size: 32, color: Colors.blue),
                        SizedBox(height: 8),
                        Text(locale.languageCode=='en'?r.nameEn:r.nameZh, textAlign: TextAlign.center),
                        Text('${r.points.length} ${t("points","点")}', style: TextStyle(fontSize: 12, color: Colors.grey))
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          )
        ],
      ),
    );
  }

  List<Widget> buildPins(double width, double height) {
    // 假设 JSON 中 x,y 在 0-100 的范围（coord_system 指明）
    return gameMap.resources.expand((r) => r.points.map((p) {
      final left = (p.x - gameMap.minX) / (gameMap.maxX - gameMap.minX) * width;
      final top = (p.y - gameMap.minY) / (gameMap.maxY - gameMap.minY) * height;
      return Positioned(
        left: left - 12,
        top: top - 24,
        child: GestureDetector(
          onTap: () {
            // show details dialog
            final note = locale.languageCode=='en' ? p.noteEn : p.noteZh;
            showDialog(
              context: navigatorKey.currentContext!,
              builder: (_) => AlertDialog(
                title: Text(locale.languageCode=='en' ? 'Resource' : '资源'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note),
                    SizedBox(height: 8),
                    Text('Coord: (${p.x}, ${p.y})'),
                    SizedBox(height: 8),
                    Text('Source: ${p.source}', style: TextStyle(fontSize: 12, color: Colors.blue)),
                  ],
                ),
                actions: [TextButton(onPressed: () => Navigator.pop(navigatorKey.currentContext!), child: Text(locale.languageCode=='en'?'Close':'关闭'))],
              ),
            );
          },
          child: Icon(Icons.place, color: Colors.red, size: 24),
        ),
      );
    })).toList();
  }

  // A global key helper for dialog context inside stateless widget
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
