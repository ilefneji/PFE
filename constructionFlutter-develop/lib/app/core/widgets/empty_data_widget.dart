import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:flutter/material.dart';

class EmptyDataMessage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? imagePath; // Accepts asset or network image path
  final IconData? icon; // Fallback icon when no image is provided
  final double imageSize;
  final Widget? action; // Optional action button or widget
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color backgroundColor;

  const EmptyDataMessage({
    super.key,
    required this.title,
    this.subtitle,
    this.imagePath,
    this.icon,
    this.imageSize = 140,
    this.action,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
  });

  bool get _hasImage => imagePath != null && imagePath!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Stack(
              children: [
                // White background card with soft shadows
                Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(
                      color: theme.dividerColor.withOpacity(0.12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: scheme.primary.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                // Decorative low-opacity corner blobs
                Positioned(
                  top: -30,
                  left: -30,
                  child: _DecorativeBlob(
                    size: 140,
                    color: scheme.primary.withOpacity(0.06),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  right: -40,
                  child: _DecorativeBlob(
                    size: 180,
                    color: scheme.secondary.withOpacity(0.06),
                  ),
                ),
                // Content
                Container(
                  padding: padding,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (_hasImage)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildImage(context),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildIcon(context),
                        ),
                      Text(
                        title,
                        style: AppTextStyles.emptyDataMessage.copyWith(
                          fontWeight: FontWeight.w600,
                          // Ensure good contrast on white even in dark mode
                          color: isDark ? Colors.black87 : theme.textTheme.titleMedium?.color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            // Ensure good contrast on white even in dark mode
                            color: isDark
                                ? Colors.black54
                                : theme.textTheme.bodyMedium?.color?.withOpacity(0.75),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (action != null) ...[
                        const SizedBox(height: 16),
                        action!,
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final path = imagePath!;
    final Widget image = (path.startsWith('http://') || path.startsWith('https://'))
        ? Image.network(
            path,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => _fallbackIcon(context),
          )
        : Image.asset(
            path,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => _fallbackIcon(context),
          );

    return Container(
      width: imageSize + 24,
      height: imageSize + 24,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: ClipOval(child: image),
    );
  }

  Widget _buildIcon(BuildContext context) {
    return _fallbackIcon(context);
  }

  Widget _fallbackIcon(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: imageSize + 24,
      height: imageSize + 24,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              scheme.primary.withOpacity(0.12),
              scheme.primary.withOpacity(0.04),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          icon ?? Icons.inbox_outlined,
          size: imageSize * 0.42,
          color: scheme.primary.withOpacity(0.8),
        ),
      ),
    );
  }
}

class _DecorativeBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withOpacity(0.0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}
