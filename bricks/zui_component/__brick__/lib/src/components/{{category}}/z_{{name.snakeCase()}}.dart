import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Z{{name.pascalCase()}} component
class Z{{name.pascalCase()}} extends StatelessWidget {
  const Z{{name.pascalCase()}}({
    this.child,
    super.key,
  });

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Container(
      padding: const EdgeInsets.all(ZSpacing.s3),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.md)),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }
}
