import 'wall_post.dart';

class EmpathyWallState {
  const EmpathyWallState({
    required this.selectedTopic,
    required this.posts,
    required this.hiddenIds,
    this.isLoading = false,
    this.errorMessage,
  });

  final String selectedTopic;
  final List<WallPost> posts;
  final Set<String> hiddenIds;
  final bool isLoading;
  final String? errorMessage;

  static const List<String> topics = [
    'Semua',
    'Kuliah',
    'Overthinking',
    'Lelah',
    'Harapan',
  ];

  List<WallPost> get visiblePosts {
    return posts.where((post) {
      if (hiddenIds.contains(post.id)) return false;
      if (post.reportCount >= 3) return false; // Auto-hide global >= 3 laporan
      if (selectedTopic == 'Semua') return true;
      return post.topic.toLowerCase() == selectedTopic.toLowerCase();
    }).toList();
  }

  EmpathyWallState copyWith({
    String? selectedTopic,
    List<WallPost>? posts,
    Set<String>? hiddenIds,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EmpathyWallState(
      selectedTopic: selectedTopic ?? this.selectedTopic,
      posts: posts ?? this.posts,
      hiddenIds: hiddenIds ?? this.hiddenIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
