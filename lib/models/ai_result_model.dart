class AiResourceItem {
  final String name;
  final String type;
  final String url;
  final String language;
  final String cost;
  final String description;
  final String bestFor;

  AiResourceItem({
    required this.name,
    required this.type,
    required this.url,
    required this.language,
    required this.cost,
    required this.description,
    required this.bestFor,
  });

  factory AiResourceItem.fromJson(Map<String, dynamic> json) {
    return AiResourceItem(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      url: json['url'] ?? '',
      language: json['language'] ?? '',
      cost: json['cost'] ?? '',
      description: json['description'] ?? '',
      bestFor: json['best_for'] ?? '',
    );
  }
}

class AiResourceCategory {
  final String category;
  final List<AiResourceItem> resources;

  AiResourceCategory({
    required this.category,
    required this.resources,
  });

  factory AiResourceCategory.fromJson(Map<String, dynamic> json) {
    var list = json['resources'] as List? ?? [];
    List<AiResourceItem> resList = list.map((i) => AiResourceItem.fromJson(i)).toList();
    return AiResourceCategory(
      category: json['category'] ?? '',
      resources: resList,
    );
  }
}

class AiResultPayload {
  final List<AiResourceCategory> categories;
  final bool isCpst;

  AiResultPayload({
    required this.categories,
    required this.isCpst,
  });

  factory AiResultPayload.fromJson(Map<String, dynamic> json) {
    var resourcesObj = json['resources'] ?? {};
    var categoriesList = resourcesObj['categories'] as List? ?? [];
    List<AiResourceCategory> cats = categoriesList.map((i) => AiResourceCategory.fromJson(i)).toList();

    var filtersObj = json['filters'] ?? {};
    bool isCpst = filtersObj['is_cpst'] ?? false;

    return AiResultPayload(
      categories: cats,
      isCpst: isCpst,
    );
  }
}
