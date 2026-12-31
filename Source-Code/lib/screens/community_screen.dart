import 'package:material_ui/material_ui.dart';

import '../models/community_post.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';

/// Offline-friendly community feed displaying announcements, plantation
/// activities, milestones, and care tips persisted locally on device.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<CommunityPost> _posts;
  String _searchQuery = '';
  CommunityPostType? _typeFilter;
  bool _pinnedOnly = false;
  bool _likedOnly = false;

  @override
  void initState() {
    super.initState();
    _posts = widget.storage?.loadCommunityPosts() ?? defaultCommunityPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _searchQuery.isNotEmpty ||
      _typeFilter != null ||
      _pinnedOnly ||
      _likedOnly;

  List<CommunityPost> get _filteredPosts {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _posts.where((post) {
      final matchesType = _typeFilter == null || post.type == _typeFilter;
      final matchesPinned = !_pinnedOnly || post.isPinned;
      final matchesLiked = !_likedOnly || post.isLiked;
      final matchesQuery = query.isEmpty ||
          post.title.toLowerCase().contains(query) ||
          post.body.toLowerCase().contains(query) ||
          post.authorName.toLowerCase().contains(query) ||
          post.type.label.toLowerCase().contains(query) ||
          (post.location?.toLowerCase().contains(query) ?? false);
      return matchesType && matchesPinned && matchesLiked && matchesQuery;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return filtered;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _typeFilter = null;
      _pinnedOnly = false;
      _likedOnly = false;
    });
  }

  Future<void> _persistPosts() async {
    await widget.storage?.saveCommunityPosts(_posts);
  }

  Future<void> _toggleLike(CommunityPost post) async {
    final nextLiked = !post.isLiked;
    final nextLikes = (post.likes + (nextLiked ? 1 : -1)).clamp(0, 999999);
    setState(() {
      _posts = _posts
          .map(
            (item) => item.id == post.id
                ? item.copyWith(isLiked: nextLiked, likes: nextLikes)
                : item,
          )
          .toList();
    });
    await _persistPosts();
  }

  Future<void> _togglePin(CommunityPost post) async {
    final nextPinned = !post.isPinned;
    setState(() {
      _posts = _posts
          .map(
            (item) => item.id == post.id
                ? item.copyWith(isPinned: nextPinned)
                : item,
          )
          .toList();
    });
    await _persistPosts();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(nextPinned ? 'Pinned to top of feed' : 'Post unpinned'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deletePost(CommunityPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete post?'),
        content: Text('Remove "${post.title}" from the community feed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() {
      _posts = _posts.where((item) => item.id != post.id).toList();
    });
    await _persistPosts();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${post.title}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openCreatePostSheet() async {
    final created = await showModalBottomSheet<CommunityPost>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _CreatePostSheet(),
    );
    if (created == null) {
      return;
    }
    setState(() {
      _posts = [created, ..._posts];
    });
    await _persistPosts();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Published "${created.title}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final posts = _filteredPosts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TREVIA Community'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: 'New Post',
              onPressed: _openCreatePostSheet,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
        bottom: _posts.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(68),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        setState(() => _searchQuery = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search announcements, activities, or authors...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
              ),
      ),
      body: _posts.isEmpty
          ? EmptyStateView(
              icon: Icons.forum_outlined,
              title: 'No community updates yet',
              message:
                  'Share local plantation activities, announcements, or care tips offline.',
              actionLabel: 'New Post',
              onAction: _openCreatePostSheet,
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 18,
                          color: colors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Offline feed • Announcements & activities saved on device',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _typeFilter == null &&
                              !_pinnedOnly &&
                              !_likedOnly,
                          onSelected: (_) => setState(() {
                            _typeFilter = null;
                            _pinnedOnly = false;
                            _likedOnly = false;
                          }),
                        ),
                      ),
                      ...CommunityPostType.values.map(
                        (type) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(type.label),
                            selected: _typeFilter == type,
                            onSelected: (selected) => setState(
                              () => _typeFilter = selected ? type : null,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: const Icon(Icons.push_pin_outlined, size: 15),
                          label: const Text('Pinned'),
                          selected: _pinnedOnly,
                          onSelected: (selected) =>
                              setState(() => _pinnedOnly = selected),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: const Icon(Icons.thumb_up_outlined, size: 15),
                          label: const Text('Liked'),
                          selected: _likedOnly,
                          onSelected: (selected) =>
                              setState(() => _likedOnly = selected),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                  child: Row(
                    children: [
                      Text(
                        '${posts.length} ${posts.length == 1 ? 'post' : 'posts'} shown',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (_hasFilters)
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear filters'),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: posts.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No matching updates',
                          message:
                              'Try another search term or clear your feed filters.',
                          actionLabel: 'Clear filters',
                          onAction: _clearFilters,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: posts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final post = posts[index];
                            return _CommunityPostCard(
                              post: post,
                              onToggleLike: () => _toggleLike(post),
                              onTogglePin: () => _togglePin(post),
                              onDelete: () => _deletePost(post),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({
    required this.post,
    required this.onToggleLike,
    required this.onTogglePin,
    required this.onDelete,
  });

  final CommunityPost post;
  final VoidCallback onToggleLike;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PostTypeBadge(type: post.type),
                if (post.isPinned) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.push_pin_rounded,
                    size: 15,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    'Pinned',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  Formatters.shortDate(post.createdAt),
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    post.authorInitials,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        post.authorRole,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              post.body,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            if (post.location != null || post.treesCount != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (post.location != null && post.location!.trim().isNotEmpty)
                    _PostTag(
                      icon: Icons.location_on_outlined,
                      label: post.location!.trim(),
                    ),
                  if (post.treesCount != null && post.treesCount! > 0)
                    _PostTag(
                      icon: Icons.park_outlined,
                      label: '${post.treesCount} saplings',
                    ),
                ],
              ),
            ],
            const Divider(height: 20),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onToggleLike,
                  icon: Icon(
                    post.isLiked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    size: 18,
                    color: post.isLiked
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                  label: Text(
                    '${post.likes}',
                    style: TextStyle(
                      color: post.isLiked
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: post.isPinned ? 'Unpin post' : 'Pin post',
                  onPressed: onTogglePin,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    post.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    size: 19,
                    color: post.isPinned
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete post',
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: colors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PostTypeBadge extends StatelessWidget {
  const _PostTypeBadge({required this.type});

  final CommunityPostType type;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (type) {
      CommunityPostType.announcement => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          Icons.campaign_outlined,
        ),
      CommunityPostType.activity => (
          colors.secondaryContainer,
          colors.onSecondaryContainer,
          Icons.park_outlined,
        ),
      CommunityPostType.milestone => (
          colors.tertiaryContainer,
          colors.onTertiaryContainer,
          Icons.emoji_events_outlined,
        ),
      CommunityPostType.tip => (
          colors.surfaceContainer,
          colors.onSurfaceVariant,
          Icons.lightbulb_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            type.label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PostTag extends StatelessWidget {
  const _PostTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet();

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _authorController = TextEditingController(text: 'TREVIA Member');
  final _locationController = TextEditingController();
  final _treesCountController = TextEditingController();
  CommunityPostType _selectedType = CommunityPostType.activity;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _authorController.dispose();
    _locationController.dispose();
    _treesCountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final authorName = _authorController.text.trim();
    final location = _locationController.text.trim();
    final treesRaw = _treesCountController.text.trim();
    final treesCount = treesRaw.isEmpty ? null : int.tryParse(treesRaw);

    final post = CommunityPost(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      type: _selectedType,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      authorName: authorName,
      authorRole: 'Community Member',
      authorInitials: initialsFromName(authorName),
      location: location.isEmpty ? null : location,
      treesCount: treesCount,
      createdAt: DateTime.now(),
    );
    Navigator.of(context).pop(post);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Share Community Update',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<CommunityPostType>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Post type',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: CommunityPostType.values
                      .map(
                        (type) => DropdownMenuItem<CommunityPostType>(
                          value: type,
                          child: Text(type.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Headline',
                    hintText: 'e.g., Sunday Sapling Drive Recap',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter a headline';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bodyController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Update details',
                    hintText: 'Share announcement info or planting highlights',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter update details';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _authorController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Posted by',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _locationController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Location (optional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _treesCountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Saplings (optional)',
                        ),
                        validator: (value) {
                          final raw = (value ?? '').trim();
                          if (raw.isEmpty) {
                            return null;
                          }
                          final parsed = int.tryParse(raw);
                          if (parsed == null || parsed < 1) {
                            return 'Enter >= 1';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Publish Post'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
