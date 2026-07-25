// App 外壳:底部导航(首页/学习/我的)+ IndexedStack 保活
// 对齐原型 .global-nav 胶囊风格
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import 'home_page.dart';
import 'learn_page.dart';
import 'me_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [HomePage(), LearnPage(), MePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: _TcBottomNav(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _TcBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _TcBottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: TcTokens.bottomNavHeight,
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkBackground : TcTokens.background,
        border: Border(
          top: BorderSide(
            color: isDark ? TcTokens.darkOutline : TcTokens.outline,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          _item(context, 0, Icons.home_outlined, Icons.home, '首页'),
          _item(context, 1, Icons.book_outlined, Icons.book, '学习'),
          _item(context, 2, Icons.person_outline, Icons.person, '我的'),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int i,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final selected = i == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(i),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(TcTokens.radiusFull),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 20,
                color: selected ? TcTokens.primary : TcTokens.mutedForeground,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? TcTokens.primary
                      : (isDark
                          ? TcTokens.darkMutedForeground
                          : TcTokens.mutedForeground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
