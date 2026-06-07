import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

Map _sortByType = {
  "None": "NULL",
  "Stars": "stars",
  "Forks": "forks",
  "Help Wanted": "help-wanted-issues",
  "Updated": "updated",
};

class APIData {
  Future<GitData> getData({
    required String searchTerm,
    required int perPageValue,
    required String sortBy,
    required String orderBy,
    required int page,
  }) async {
    final baseURL = 'api.github.com';
    final endpoint = 'search/repositories';
    final queryParams = {
      'q': searchTerm,
      "per_page": perPageValue.toString(),
      "sort": _sortByType[sortBy],
      "order": orderBy,
      'page': page.toString(),
    };

    final goodUri = Uri.https(baseURL, endpoint, queryParams);

    final response = await http.get(goodUri);

    final data = jsonDecode(response.body);

    return GitData.fromJson(data);
  }
}

class GitData {
  final int totalCount;
  final List<GitItem> items;

  GitData({
    required this.totalCount,
    required this.items,
  });

  static int counter = 0;

  static void ratelimit() {
    final datetime = DateTime.now();
    counter += 1;
    log("PRINT:: $datetime & $counter");
  }

  static GitData fromJson(Map<String, dynamic> data) {
    ratelimit();
    log(data.toString());
    return GitData(
      totalCount: data["total_count"],
      items: List.from(data["items"] as List)
          .map(
            (e) => GitItem.fromJson(e),
          )
          .toList(),
    );
  }
}

class GitItem {
  final int id;
  final String name;
  final String updatedAt;
  final int starCount;
  final int watchCount;
  final int forkCount;
  final Owner owner;

  GitItem({
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.starCount,
    required this.watchCount,
    required this.forkCount,
    required this.owner,
  });

  factory GitItem.fromJson(Map<String, dynamic> data) {
    return GitItem(
      id: data["id"],
      name: data["name"],
      updatedAt: data["updated_at"],
      starCount: data["stargazers_count"],
      watchCount: data["watchers_count"],
      forkCount: data["forks_count"],
      owner: Owner.fromJson(data["owner"]),
    );
  }
}

class Owner {
  final String login;
  final String avatarUrl;
  final String type;

  Owner({
    required this.login,
    required this.avatarUrl,
    required this.type,
  });

  factory Owner.fromJson(Map<String, dynamic> data) {
    return Owner(
      login: data["login"],
      avatarUrl: data["avatar_url"],
      type: data["type"],
    );
  }
}
