import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/reel_service.dart';
import '../../widgets/deliflori_app_bar.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final reelService = Provider.of<ReelService>(context);

    if (reelService.isLoading) {
      return Scaffold(
        appBar: const DelifloriAppBar(title: 'Reels'),
        backgroundColor: Colors.black,
        body: const Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      appBar: const DelifloriAppBar(title: 'Reels'),
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: reelService.reels.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, i) => _ReelItem(
          key: ValueKey(reelService.reels[i].id),
          reel: reelService.reels[i],
          isVisible: i == _currentIndex,
        ),
      ),
    );
  }
}

class _ReelItem extends StatefulWidget {
  final Reel reel;
  final bool isVisible;

  const _ReelItem({super.key, required this.reel, required this.isVisible});

  @override
  State<_ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<_ReelItem> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _failed = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _initController();
    _hideControlsAfterDelay();
  }

  void _initController() {
    if (widget.reel.videoUrl.startsWith('http')) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl));
    } else {
      _controller = VideoPlayerController.asset(widget.reel.videoUrl);
    }
    _controller!.initialize().then((_) {
      if (mounted) {
        setState(() => _initialized = true);
        _controller!.setLooping(true);
        if (widget.isVisible) _controller!.play();
      }
    }).catchError((error) {
      if (mounted) setState(() => _failed = true);
    });
  }

  void _hideControlsAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  @override
  void didUpdateWidget(_ReelItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isVisible != widget.isVisible && _initialized) {
      if (widget.isVisible) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    }
  }

  void _togglePlay() {
    if (!_initialized || _controller == null) return;
    setState(() {
      _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
      _showControls = !_showControls;
      _hideControlsAfterDelay();
    });
  }

  Future<void> _onLike() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final reelService = Provider.of<ReelService>(context, listen: false);
    if (auth.currentUser == null) {
      _showLoginRequired();
      return;
    }
    await reelService.toggleLike(widget.reel.id, auth.currentUser!.email);
  }

  void _showLoginRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inicia sesión para dar Me gusta.')),
    );
  }

  void _showComments() {
    final auth = Provider.of<AuthService>(context, listen: false);
    final reelService = Provider.of<ReelService>(context, listen: false);
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Comentarios',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Divider(),
              Expanded(
                child: reelService.comments(widget.reel.id).isEmpty
                    ? const Center(child: Text('Aún no hay comentarios.'))
                    : ListView.builder(
                        itemCount: reelService.comments(widget.reel.id).length,
                        itemBuilder: (context, i) {
                          final comment =
                              reelService.comments(widget.reel.id)[i];
                          final isOwner = auth.currentUser != null &&
                              comment.author == auth.currentUser!.email;
                          return ListTile(
                            title: Text(comment.author),
                            subtitle: Text(comment.text),
                            trailing: isOwner
                                ? IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () async {
                                      await reelService.deleteComment(
                                          widget.reel.id, comment.id);
                                      setSheetState(() {});
                                    },
                                  )
                                : null,
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 12,
                  right: 12,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: const InputDecoration(
                          hintText: 'Escribe un comentario...',
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _submitComment(
                            auth, reelService, commentController, setSheetState),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () => _submitComment(
                          auth, reelService, commentController, setSheetState),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitComment(
    AuthService auth,
    ReelService reelService,
    TextEditingController controller,
    void Function(void Function()) setSheetState,
  ) async {
    if (auth.currentUser == null) {
      Navigator.of(context).pop();
      _showLoginRequired();
      return;
    }
    await reelService.addComment(
        widget.reel.id, auth.currentUser!.email, controller.text);
    controller.clear();
    setSheetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final reelService = Provider.of<ReelService>(context);
    final isLiked = auth.currentUser != null &&
        reelService.isLiked(widget.reel.id, auth.currentUser!.email);
    final likeCount = reelService.likeCount(widget.reel.id);
    final commentCount = reelService.comments(widget.reel.id).length;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_initialized && _controller != null)
          Center(
            child: GestureDetector(
              onTap: _togglePlay,
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
            ),
          )
        else if (_failed)
          Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.broken_image, color: Colors.white54, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No se pudo cargar el video',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _failed = false;
                        _initialized = false;
                      });
                      _initController();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          )
        else
          const Center(child: CircularProgressIndicator(color: Colors.white)),
        if (_showControls && _initialized && _controller != null)
          Positioned(
            top: 50,
            right: 16,
            child: IconButton(
              icon: Icon(
                _controller!.value.isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                color: Colors.white.withValues(alpha: 0.9),
                size: 40,
              ),
              onPressed: _togglePlay,
            ),
          ),
        Positioned(
          right: 12,
          bottom: 120,
          child: AnimatedOpacity(
            opacity: _showControls ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            child: Column(
              children: [
                AnimatedScale(
                  scale: isLiked ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Column(
                    children: [
                      IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked
                              ? Theme.of(context).colorScheme.primary
                              : Colors.white,
                          size: 32,
                        ),
                        onPressed: _onLike,
                      ),
                      Text(
                        '$likeCount',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.comment_outlined,
                          color: Colors.white, size: 32),
                      onPressed: _showComments,
                    ),
                    Text(
                      '$commentCount',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                IconButton(
                  icon: const Icon(Icons.share_outlined,
                      color: Colors.white, size: 32),
                  onPressed: () {
                    setState(() {
                      _showControls = true;
                      _hideControlsAfterDelay();
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.8),
                    Colors.transparent
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.black.withValues(alpha: 0.5),
                          child: Text(
                            widget.reel.author[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.reel.author,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.reel.title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.reel.caption,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }
}
