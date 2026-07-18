import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/models.dart';

class RecipeMediaViewer extends StatefulWidget {
  final Recipe recipe;
  final double height;

  const RecipeMediaViewer({
    super.key,
    required this.recipe,
    this.height = 280,
  });

  @override
  State<RecipeMediaViewer> createState() => _RecipeMediaViewerState();
}

class _RecipeMediaViewerState extends State<RecipeMediaViewer> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.recipe.mediaType != MediaType.image &&
        widget.recipe.videoUrl != null) {
      // Check if it's a local asset or network URL
      if (widget.recipe.videoUrl!.startsWith('http')) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.recipe.videoUrl!),
        );
      } else {
        _controller = VideoPlayerController.asset(
          widget.recipe.videoUrl!,
        );
      }
      _controller!.initialize().then((_) {
        if (mounted) {
          setState(() => _initialized = true);
          _controller!.setLooping(true);
          _controller!.play();
        }
      }).catchError((error) {
        if (mounted) setState(() => _initialized = false);
      });
    }
  }

  Widget _buildImage() {
    return Image.network(
      widget.recipe.imageUrl,
      height: widget.height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          height: widget.height,
          width: double.infinity,
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        height: widget.height,
        width: double.infinity,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.broken_image,
          size: 64,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recipe.mediaType == MediaType.image ||
        widget.recipe.videoUrl == null) {
      return _buildImage();
    }

    if (!_initialized) {
      return Stack(
        alignment: Alignment.center,
        children: [
          _buildImage(),
          Container(
            height: widget.height,
            width: double.infinity,
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        ],
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: _initialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                )
              : Container(
                  height: widget.height,
                  width: double.infinity,
                  color: Colors.black,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
        ),
        if (_initialized)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.recipe.mediaType == MediaType.reel
                        ? Icons.video_collection
                        : Icons.play_circle_fill,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.recipe.mediaType == MediaType.reel
                        ? 'Reel'
                        : 'Video',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        if (_initialized)
          IconButton(
            icon: Icon(
              _controller!.value.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
              color: Colors.white.withValues(alpha: 0.9),
              size: 56,
            ),
            onPressed: () {
              setState(() {
                _controller!.value.isPlaying
                    ? _controller!.pause()
                    : _controller!.play();
              });
            },
          ),
      ],
    );
  }
}
