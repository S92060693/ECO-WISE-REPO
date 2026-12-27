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

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ==========================================================
      // APP BAR
      // ==========================================================

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),

        child: AppBar(
          backgroundColor: primaryGreen,
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 16,

          title: Image.asset(
            'assets/images/eco_wise_white_logo.png',
            height: 40,
            fit: BoxFit.contain,

            errorBuilder: (context, error, stackTrace) {
              return RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'ECO ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: 'WISE',
                      style: TextStyle(
                        color: primaryYellow,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          actions: [

            // User Chats Icon
            IconButton(
              onPressed: () => EcoWiseNavigation.openChat(
                context,
                role: ChatSenderRole.admin,
              ),
              icon: const Icon(
                Icons.chat_outlined,
                color: Colors.white,
                size: 25,
              ),
            ),

            // Notification Icon (no red dot)
            IconButton(
              onPressed: () => EcoWiseNavigation.openNotifications(
                context,
                role: ChatSenderRole.admin,
              ),
              icon: const Icon(
                Icons.notifications_active_outlined,
                color: Colors.white,
                size: 26,
              ),
            ),

            const SizedBox(width: 5),
          ],
        ),
      ),

      // ==========================================================
      // BODY
      // ==========================================================

      body: SafeArea(
        child: _buildSelectedScreen(),
      ),

      // ==========================================================
      // BOTTOM NAVIGATION BAR
      // ==========================================================

      bottomNavigationBar: Container(
        height: 82,
        margin: const EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: 20,
        ),

        decoration: BoxDecoration(
          color: primaryGreen,
          borderRadius: BorderRadius.circular(18),
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),

          child: BottomNavigationBar(
            currentIndex: selectedBottomNavIndex,

            onTap: onBottomNavigationTap,

            backgroundColor: primaryGreen,

            type: BottomNavigationBarType.fixed,

            selectedItemColor: primaryYellow,

            unselectedItemColor: Colors.white,

            elevation: 0,

            iconSize: 32,

            selectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),

            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),

            items: const [

              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.map_outlined),
                label: 'Live Map',
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Reports',
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.manage_accounts_outlined),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SELECT SCREEN
  // ============================================================

  Widget _buildSelectedScreen() {
    switch (selectedBottomNavIndex) {

      case 0:
        return _buildHomeScreen();

      case 1:
        return _buildLiveMapScreen();

      case 2:
        return _buildReportsScreen();

      case 3:
        return _buildAccountScreen();

      default:
        return _buildHomeScreen();
    }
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

              _dashboardStatCard(
                icon: Icons.pending_actions,
                value: '24',
                title: 'Pending Requests',
                backgroundColor: orangeColor,
                iconColor: const Color(0xFF9A6400),
                textColor: const Color(0xFF9A6400),
              ),

              _dashboardStatCard(
                icon: Icons.person_outline_rounded,
                value: '08',
                title: 'Available Drivers',
                backgroundColor: blueColor,
                iconColor: const Color(0xFF145B99),
                textColor: const Color(0xFF145B99),
              ),

              _dashboardStatCard(
                icon: Icons.assignment_turned_in_outlined,
                value: '96',
                title: 'Completed Collections',
                backgroundColor: const Color(0xFFF0E9FF),
                iconColor: const Color(0xFF7042A5),
                textColor: const Color(0xFF7042A5),
              ),

              _dashboardStatCard(
                icon: Icons.local_shipping_outlined,
                value: '05',
                title: 'Available Trucks',
                backgroundColor: redColor,
                iconColor: const Color(0xFFB83232),
                textColor: const Color(0xFFB83232),
              ),

              _dashboardStatCard(
                icon: Icons.error_outline_rounded,
                value: '04',
                title: 'Complaints',
                backgroundColor: const Color(0xFFFFF7E8),
                iconColor: const Color(0xFFE58A00),
                textColor: const Color(0xFFE58A00),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // ======================================================
          // MANAGEMENT BUTTONS
          // ======================================================

          GridView.count(
            crossAxisCount: 2,

            crossAxisSpacing: 10,

            mainAxisSpacing: 10,

            childAspectRatio: 2.15,

            shrinkWrap: true,

            physics: const NeverScrollableScrollPhysics(),

            children: [

              _dashboardActionButton(
                icon: Icons.assignment_outlined,
                title: 'Manage Requests',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ManageRequestsScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.report_problem_outlined,
                title: 'Manage Complaints',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ManageComplaintsScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.add_task_rounded,
                title: 'Assign Collection',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const AssignCollectionScreen(),
                    ),
                  );
                },
              ),

               _dashboardActionButton(
                icon: Icons.calendar_month_outlined,
                title: 'Collection Schedule',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const CollectionScheduleScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.badge_outlined,
                title: 'Manage Drivers',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ManageDriversScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.local_shipping_outlined,
                title: 'Manage Trucks',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ManageTrucksScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.groups_outlined,
                title: 'Manage Residents',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ManageResidentsScreen(),
                    ),
                  );
                },
              ),

              _dashboardActionButton(
                icon: Icons.notifications_active_outlined,
                title: 'Manage Notifications',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const AdminNotificationsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 15),

        ],
      ),
    );
  }

  // ============================================================
  // DASHBOARD STATISTICS CARD
  // ============================================================

  Widget _dashboardStatCard({
    required IconData icon,
    required String value,
    required String title,
    required Color backgroundColor,
    required Color iconColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(7),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [

              Text(
                value,

                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              Icon(
                icon,
                color: iconColor,
                size: 30,
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            title,

            maxLines: 1,

            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DASHBOARD MANAGEMENT BUTTON
  // ============================================================

  Widget _dashboardActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: primaryYellow,

      borderRadius: BorderRadius.circular(9),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(9),

        child: Container(
          alignment: Alignment.center,

          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(
                icon,
                color: primaryGreen,
                size: 26,
              ),

              const SizedBox(height: 4),

              Text(
                title,

                textAlign: TextAlign.center,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}