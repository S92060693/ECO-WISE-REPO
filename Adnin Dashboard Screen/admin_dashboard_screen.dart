import 'dart:ui' as ui;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {

  // ============================================================
  // COLORS
  // ============================================================

  final Color primaryGreen = const Color(0xFF073D36);
  final Color primaryYellow = const Color(0xFFFFB333);
  final Color cardBackgroundColor = const Color(0xFFECECEC);

  // Dashboard card colors
  final Color mintColor = const Color(0xFFE0F8EB);
  final Color blueColor = const Color(0xFFE3F1FF);
  final Color redColor = const Color(0xFFFFE5E5);
  final Color orangeColor = const Color(0xFFFFF3DF);

Future<void> _openWasteCategoryDropUp() async {
    final renderBox = _wasteCategoryButtonKey.currentContext?.findRenderObject()
        as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlay == null) return;

    final topLeft = renderBox.localToGlobal(Offset.zero, ancestor: overlay);
    final bottomRight = renderBox.localToGlobal(
      renderBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    final buttonWidth = renderBox.size.width;
    final menuBottom = overlay.size.height - topLeft.dy + 6;
    const double maxMenuHeight = 280;
    final menuTop =
        (topLeft.dy - maxMenuHeight - 6).clamp(8.0, topLeft.dy);

    final selected = await showMenu<String>(
      context: context,
      color: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      constraints: BoxConstraints(
        minWidth: buttonWidth,
        maxWidth: buttonWidth,
        maxHeight: maxMenuHeight,
      ),
      position: RelativeRect.fromLTRB(
        topLeft.dx,
        menuTop,
        overlay.size.width - bottomRight.dx,
        menuBottom,
      ),
      items: _wasteCategories.map((category) {
        final isSelected = (_selectedWasteCategory ?? 'All Categories') ==
            category;
        return PopupMenuItem<String>(
          value: category,
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? primaryGreen : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isSelected)
                Icon(Icons.check_rounded, size: 18, color: primaryGreen),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // ======================================================
          // DASHBOARD STATISTICS
          // ======================================================

          GridView.count(
            crossAxisCount: 2,

            crossAxisSpacing: 2,

            mainAxisSpacing: 2,

            childAspectRatio: 1.9,

            shrinkWrap: true,

            physics: const NeverScrollableScrollPhysics(),

            children: [

              _dashboardStatCard(
                icon: Icons.assignment_outlined,
                value: '128',
                title: 'Total Requests',
                backgroundColor: mintColor,
                iconColor: const Color(0xFF176B45),
                textColor: const Color(0xFF176B45),
              ),
            ],
          ),

          const SizedBox(height: 25),

        ],
      ),
    );
  }

}