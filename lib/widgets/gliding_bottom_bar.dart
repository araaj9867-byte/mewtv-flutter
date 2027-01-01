import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class MewTabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const MewTabItem({required this.icon, required this.activeIcon, required this.label});
}

class GlidingBottomBar extends StatelessWidget {
  final int currentIndex;
  final List<MewTabItem> items;
  final ValueChanged<int> onTap;

  const GlidingBottomBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final w = MediaQuery.of(context).size.width;
    final tabW = w / items.length;

    return Container(
      height: 58 + (bottomPad > 6 ? bottomPad : 6),
      padding: EdgeInsets.only(bottom: bottomPad > 6 ? bottomPad : 6),
      decoration: const BoxDecoration(
        color: MewColors.bg,
        border: Border(top: BorderSide(color: MewColors.border)),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            left: currentIndex * tabW,
            top: 0,
            width: tabW,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 48,
                  height: 16,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x28FFFFFF), Colors.transparent],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: List.generate(items.length, (i) {
              final on = i == currentIndex;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(on ? item.activeIcon : item.icon, size: 22, color: on ? Colors.white : MewColors.muted),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                          color: on ? Colors.white : MewColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
