import 'package:material_ui/material_ui.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';

class SidebarTabItem {
  final IconData icon;
  final String label;
  final (IconData, Color, String)? status;

  const SidebarTabItem({
    required this.icon,
    required this.label,
    this.status,
  });
}

class SidebarTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final List<SidebarTabItem> tabs;

  const SidebarTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2C2C)),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final tab = tabs[index];
          final isSelected = selectedIndex == index;
          final status = tab.status;

          return Expanded(
            child: LabeledIconControl(
              label: status == null ? tab.label : '${tab.label} · ${status.$3}',
              selected: isSelected,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  focusColor: settingsFocusColor,
                  onTap: () => onTabSelected(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2A2A2A)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          tab.icon,
                          size: 18,
                          color: isSelected
                              ? const Color(0xFF53FC18)
                              : const Color(0xFF8E8E8E),
                        ),
                        if (status case (final icon, final color, _))
                          Positioned(
                            top: -5,
                            right: 1,
                            child: Icon(icon, size: 12, color: color),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
