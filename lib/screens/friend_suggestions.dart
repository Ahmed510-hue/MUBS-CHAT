import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/app_drawer.dart';

class SuggestedFriend {
  final String name;
  final String course;
  final String year;
  final String semester;
  final int mutualCourses;
  final String avatarText;
  bool isAdded;

  SuggestedFriend({
    required this.name,
    required this.course,
    required this.year,
    required this.semester,
    required this.mutualCourses,
    required this.avatarText,
    this.isAdded = false,
  });
}

class FriendSuggestionsScreen extends StatefulWidget {
  const FriendSuggestionsScreen({super.key});

  @override
  State<FriendSuggestionsScreen> createState() =>
      _FriendSuggestionsScreenState();
}

class _FriendSuggestionsScreenState extends State<FriendSuggestionsScreen> {
  String _userCourse = 'BBC Y3S1';
  List<SuggestedFriend> _suggestions = [];
  List<SuggestedFriend> _filteredSuggestions = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadSuggestions();
    _searchController.addListener(_filterSuggestions);
  }

  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final course = prefs.getString('course') ?? 'BBC Y3S1';
      setState(() {
        _userCourse = course;
      });
    } catch (e) {
      // Use default course
    }
  }

  void _loadSuggestions() {
    // Sample friend suggestions
    _suggestions = [
      SuggestedFriend(
        name: 'Sarah Namukasa',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 3,
        avatarText: 'SM',
      ),
      SuggestedFriend(
        name: 'David Okello',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 5,
        avatarText: 'DK',
      ),
      SuggestedFriend(
        name: 'Rebecca Namatovu',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 2,
        avatarText: 'RN',
      ),
      SuggestedFriend(
        name: 'Patrick Kibirige',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 4,
        avatarText: 'PK',
      ),
      SuggestedFriend(
        name: 'Grace Nakato',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 3,
        avatarText: 'GN',
      ),
      SuggestedFriend(
        name: 'James Ssemakula',
        course: 'BBC',
        year: 'Year 3',
        semester: 'Semester 1',
        mutualCourses: 6,
        avatarText: 'JS',
      ),
    ];
    _filteredSuggestions = List.from(_suggestions);
  }

  void _filterSuggestions() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredSuggestions = List.from(_suggestions);
      } else {
        _filteredSuggestions = _suggestions
            .where(
              (s) =>
                  s.name.toLowerCase().contains(query) ||
                  s.course.toLowerCase().contains(query) ||
                  s.semester.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  void _addFriend(SuggestedFriend friend) {
    setState(() {
      friend.isAdded = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${friend.name} added to your contacts'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _refreshSuggestions() {
    setState(() {
      _loadSuggestions();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Suggestions refreshed'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterSuggestions);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Friend Suggestions',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () async {
              await showSearch(
                context: context,
                delegate: FriendSearchDelegate(_suggestions, onAdd: _addFriend),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshSuggestions,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.school, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Based on your course: $_userCourse',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  decoration: InputDecoration(
                    hintText: 'Search suggestions...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredSuggestions.length,
              itemBuilder: (context, index) {
                return _buildSuggestionCard(_filteredSuggestions[index], index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(SuggestedFriend friend, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF6C63FF),
              child: Text(
                friend.avatarText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    friend.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${friend.course} ${friend.year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue[400],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${friend.semester} • ${friend.mutualCourses} mutual courses',
                    style: TextStyle(fontSize: 13, color: Colors.blue[300]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: friend.isAdded ? null : () => _addFriend(friend),
              style: ElevatedButton.styleFrom(
                backgroundColor: friend.isAdded ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(friend.isAdded ? Icons.check : Icons.add, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    friend.isAdded ? 'Added' : 'Add',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FriendSearchDelegate extends SearchDelegate<SuggestedFriend?> {
  final List<SuggestedFriend> suggestions;
  final void Function(SuggestedFriend) onAdd;

  FriendSearchDelegate(this.suggestions, {required this.onAdd});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = suggestions
        .where(
          (s) =>
              s.name.toLowerCase().contains(query.toLowerCase()) ||
              s.course.toLowerCase().contains(query.toLowerCase()) ||
              s.semester.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final s = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF6C63FF),
            child: Text(
              s.avatarText,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Text(s.name),
          subtitle: Text('${s.course} ${s.year} • ${s.mutualCourses} mutual'),
          trailing: ElevatedButton(
            onPressed: s.isAdded
                ? null
                : () {
                    onAdd(s);
                    close(context, s);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: s.isAdded ? Colors.grey : Colors.green,
            ),
            child: Text(s.isAdded ? 'Added' : 'Add'),
          ),
          onTap: () {},
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final filtered = suggestions
        .where(
          (s) =>
              s.name.toLowerCase().contains(query.toLowerCase()) ||
              s.course.toLowerCase().contains(query.toLowerCase()) ||
              s.semester.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final s = filtered[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF6C63FF),
            child: Text(
              s.avatarText,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Text(s.name),
          subtitle: Text('${s.course} ${s.year}'),
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(s.name),
                content: Text('Add ${s.name} to your contacts?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      onAdd(s);
                      Navigator.of(context).pop();
                      close(context, s);
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
