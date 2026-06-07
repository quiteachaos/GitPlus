import 'package:flutter/material.dart';
import 'package:flutter_debouncer/flutter_debouncer.dart';
import 'package:gitplus/githubData.dart';
import 'package:intl/intl.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final Throttler _throttler = Throttler();
  final Duration throttleDuration = const Duration(seconds: 10);
  late TextEditingController _controller;
  final APIData _apiData = APIData();
  int totalSearchCount = 0;
  int perPageValue = 30;
  String sortBy = "None";
  bool isOrderDesc = true;
  String orderBy = "desc";
  int pageNumber = 1;

  List<GitItem> items = [];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _throttler.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int pg = (totalSearchCount / perPageValue).ceil();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            searchBox(),
            resAndSort(),
            (totalSearchCount == 0)
                ? SizedBox()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                          onPressed: pageNumber == 1
                              ? null
                              : () {
                                  pageNumber -= 1;
                                  _throttler.throttle(
                                      duration: throttleDuration,
                                      onThrottle: () {
                                        searchMethod(_controller.text);
                                      });
                                },
                          icon: Icon(Icons.arrow_left_rounded)),
                      PageTab(
                        pageNumber: pageNumber > 3
                            ? pageNumber < pg - 2
                                ? pageNumber - 2
                                : pg - 4
                            : 1,
                        isActive: pageNumber == 1,
                      ),
                      if (pg >= 2)
                        PageTab(
                          pageNumber: pageNumber > 3
                              ? pageNumber < pg - 2
                                  ? pageNumber - 1
                                  : pg - 3
                              : 2,
                          isActive: pageNumber == 2,
                        ),
                      if (pg >= 3)
                        PageTab(
                          pageNumber: pageNumber > 3
                              ? pageNumber < pg - 2
                                  ? pageNumber
                                  : pg - 2
                              : 3,
                          isActive: pageNumber >= 3 &&
                              (pageNumber <= pg - 2 || pg == 3),
                        ),
                      if (pg >= 4)
                        PageTab(
                          pageNumber: pageNumber > 3
                              ? pageNumber < pg - 2
                                  ? pageNumber + 1
                                  : pg - 1
                              : 4,
                          isActive: pageNumber == pg - 1,
                        ),
                      if (pg >= 5)
                        PageTab(
                          pageNumber: pageNumber > 3
                              ? pageNumber < pg - 2
                                  ? pageNumber + 2
                                  : pg
                              : 5,
                          isActive: pageNumber == pg,
                        ),
                      IconButton(
                          onPressed: pageNumber.toDouble() == pg
                              ? null
                              : () {
                                  pageNumber += 1;
                                  _throttler.throttle(
                                      duration: throttleDuration,
                                      onThrottle: () {
                                        searchMethod(_controller.text);
                                      });
                                },
                          icon: Icon(Icons.arrow_right_rounded)),
                    ],
                  ),
            listView(),
          ],
        ),
      ),
    );
  }

  Padding resAndSort() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text("Results: "),
          DropdownButton(
            hint: Text(perPageValue.toString()),
            alignment: Alignment.center,
            borderRadius: BorderRadius.circular(5),
            items: <String>['10', '20', '30', '50', '100'].map((String val) {
              return DropdownMenuItem<String>(
                value: val,
                child: Text(val),
              );
            }).toList(),
            onChanged: (v) {
              setState(() {
                perPageValue = int.parse(v ?? "30");
                _throttler.throttle(
                    duration: throttleDuration,
                    onThrottle: () {
                      searchMethod(_controller.text);
                    });
              });
            },
          ),
          Text("/ $totalSearchCount"),
          Spacer(),
          DropdownButton(
            hint: Text(sortBy),
            alignment: Alignment.center,
            items: <String>['None', 'Stars', 'Forks', 'Help Wanted', 'Updated']
                .map((String val) {
              return DropdownMenuItem<String>(
                value: val,
                child: Text(val),
              );
            }).toList(),
            onChanged: (v) {
              setState(() {
                sortBy = v ?? "None";
                _throttler.throttle(
                    duration: throttleDuration,
                    onThrottle: () {
                      searchMethod(_controller.text);
                    });
              });
            },
          ),
          IconButton(
            onPressed: () {
              setState(() {
                isOrderDesc = !isOrderDesc;
                orderBy = isOrderDesc ? "desc" : "asc";
                _throttler.throttle(
                    duration: throttleDuration,
                    onThrottle: () {
                      searchMethod(_controller.text);
                    });
              });
            },
            icon: Icon(
              orderBy == "asc"
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Expanded listView() {
    return Expanded(
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => Container(
          margin: EdgeInsets.symmetric(horizontal: 10),
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: index % 2 != 0 ? Colors.white : const Color(0xFFD8D8D8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(items[index].owner.avatarUrl),
              ),
              SizedBox(width: 20),
              Flexible(
                fit: FlexFit.tight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[index].name,
                      maxLines: 1,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      items[index].owner.login,
                      maxLines: 1,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateFormat('dd-MM-yyyy').format(
                      DateTime.parse(items[index].updatedAt),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 14,
                      ),
                      Flexible(child: Text(items[index].starCount.toString())),
                      SizedBox(width: 10),
                      Icon(
                        Icons.remove_red_eye,
                        size: 14,
                      ),
                      Flexible(child: Text(items[index].watchCount.toString())),
                      SizedBox(width: 10),
                      Icon(
                        Icons.fork_right,
                        size: 14,
                      ),
                      Flexible(child: Text(items[index].forkCount.toString())),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Padding searchBox() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 300,
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Search keyword",
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.black,
                  ),
                ),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                pageNumber = 1;
                _throttler.throttle(
                    duration: throttleDuration,
                    onThrottle: () {
                      searchMethod(_controller.text);
                    });
              },
            ),
          ),
          IconButton(
            icon: Icon(Icons.search),
            iconSize: 24,
            onPressed: () {
              pageNumber = 1;
              _throttler.throttle(
                  duration: throttleDuration,
                  onThrottle: () {
                    searchMethod(_controller.text);
                  });
            },
          ),
        ],
      ),
    );
  }

  void searchMethod(value) async {
    final data = await _apiData.getData(
      searchTerm: value,
      perPageValue: perPageValue,
      sortBy: sortBy,
      orderBy: orderBy,
      page: pageNumber,
    );

    setState(() {
      items = data.items;
      totalSearchCount = data.totalCount;
    });
  }
}

class PageTab extends StatelessWidget {
  const PageTab({
    super.key,
    required this.pageNumber,
    this.isActive = false,
  });

  final int pageNumber;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: isActive ? Colors.amber : Colors.grey,
      ),
      child: Center(child: Text(pageNumber.toString())),
    );
  }
}
