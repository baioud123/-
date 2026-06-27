class GameMap {
  final String mapId;
  final String nameEn;
  final String nameZh;
  final String imageUrl;
  final double minX, maxX, minY, maxY;
  final List<Resource> resources;

  GameMap({
    required this.mapId,
    required this.nameEn,
    required this.nameZh,
    required this.imageUrl,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.resources,
  });

  factory GameMap.fromJson(Map<String, dynamic> j) {
    final b = j['bounds'] ?? {};
    return GameMap(
      mapId: j['map_id'],
      nameEn: j['name_en'] ?? '',
      nameZh: j['name_zh'] ?? '',
      imageUrl: j['image_url'] ?? '',
      minX: (b['min_x'] ?? 0).toDouble(),
      maxX: (b['max_x'] ?? 100).toDouble(),
      minY: (b['min_y'] ?? 0).toDouble(),
      maxY: (b['max_y'] ?? 100).toDouble(),
      resources: (j['resources'] as List).map((r) => Resource.fromJson(r)).toList(),
    );
  }
}

class Resource {
  final String resourceId;
  final String nameEn;
  final String nameZh;
  final List<ResourcePoint> points;

  Resource({required this.resourceId, required this.nameEn, required this.nameZh, required this.points});

  factory Resource.fromJson(Map<String, dynamic> j) {
    return Resource(
      resourceId: j['resource_id'],
      nameEn: j['name_en'] ?? '',
      nameZh: j['name_zh'] ?? '',
      points: (j['points'] as List).map((p) => ResourcePoint.fromJson(p)).toList(),
    );
  }
}

class ResourcePoint {
  final double x;
  final double y;
  final String noteEn;
  final String noteZh;
  final String source;
  ResourcePoint({required this.x, required this.y, required this.noteEn, required this.noteZh, required this.source});

  factory ResourcePoint.fromJson(Map<String, dynamic> j) {
    return ResourcePoint(
      x: (j['x'] as num).toDouble(),
      y: (j['y'] as num).toDouble(),
      noteEn: j['note_en'] ?? '',
      noteZh: j['note_zh'] ?? '',
      source: j['source'] ?? '',
    );
  }
}
