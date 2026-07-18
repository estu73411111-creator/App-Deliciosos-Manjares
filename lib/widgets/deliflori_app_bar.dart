import 'package:flutter/material.dart';

class DelifloriAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  final bool showBack;

  const DelifloriAppBar({
    super.key,
    this.title,
    this.actions,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title == null
          ? Image.asset(
              'assets/logo.png',
              height: 96,
              fit: BoxFit.contain,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 88,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Text(
                  title!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.surface,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.maybePop(context),
            )
          : null,
      actions: actions,
    );
  }
}
