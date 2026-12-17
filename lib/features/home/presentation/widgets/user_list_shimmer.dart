import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Shimmer placeholder list matching the layout of [UserListCard].
class UserListShimmer extends StatefulWidget {
  const UserListShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  State<UserListShimmer> createState() => _UserListShimmerState();
}

class _UserListShimmerState extends State<UserListShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = _controller.value * 2 - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 + slide, -0.3),
              end: Alignment(1.0 + slide, 0.3),
              colors: const [
                AppTheme.homeShimmerBase,
                AppTheme.homeShimmerHighlight,
                AppTheme.homeShimmerBase,
              ],
              stops: const [0.1, 0.5, 0.9],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppTheme.homeHorizontalPadding,
          0,
          AppTheme.homeHorizontalPadding,
          96,
        ),
        itemCount: widget.itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, _) => const _UserShimmerCard(),
      ),
    );
  }
}

class _UserShimmerCard extends StatelessWidget {
  const _UserShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTheme.homeCardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.homeCardBackground,
        borderRadius: BorderRadius.circular(AppTheme.homeCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.homeCardShadow,
            blurRadius: 4,
            offset: Offset.zero,
          ),
        ],
      ),
      child: const Row(
        children: [
          _ShimmerPlaceholder(
            width: AppTheme.homeAvatarSize,
            height: AppTheme.homeAvatarSize,
            shape: BoxShape.circle,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerPlaceholder(width: 140, height: 13),
                SizedBox(height: 6),
                _ShimmerPlaceholder(width: 68, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder({
    required this.width,
    required this.height,
    this.shape = BoxShape.rectangle,
  });

  final double width;
  final double height;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.homeShimmerBase,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(6)
            : null,
      ),
    );
  }
}
