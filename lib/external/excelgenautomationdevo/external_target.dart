// ignore_for_file: prefer_const_constructors, prefer_const_constructors_in_immutables
// ui_builder:runtime_text_overrides=true
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum DispatcherNavItem { dashboard, master, pivot }

double dispatcherPageBottomSpacing(BuildContext context) {
  return MediaQuery.of(context).size.width < 700 ? 88 : 24;
}

void navigateWithDispatcherTransition(BuildContext context, Widget page) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offsetAnimation, child: child),
        );
      },
    ),
  );
}

class DispatcherScaffold extends StatelessWidget {
  const DispatcherScaffold({
    super.key,
    required this.currentItem,
    required this.onItemSelected,
    required this.body,
  });

  final DispatcherNavItem currentItem;
  final ValueChanged<DispatcherNavItem> onItemSelected;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 700;

    if (isCompact) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),
        body: SafeArea(child: body),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentItem.index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.dataset_outlined),
              selectedIcon: Icon(Icons.dataset_rounded),
              label: 'Master Data',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Pivot',
            ),
          ],
          onDestinationSelected: (index) {
            onItemSelected(DispatcherNavItem.values[index]);
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Row(
          children: [
            Container(
              width: 96,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0B2A5B),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.local_shipping_rounded,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  for (final item in DispatcherNavItem.values) ...[
                    _DispatcherRailButton(
                      item: item,
                      selected: item == currentItem,
                      onTap: () => onItemSelected(item),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const Spacer(),
                  const Icon(Icons.settings_outlined, color: Colors.white70),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class DispatcherDashboard extends StatelessWidget {
  DispatcherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return DispatcherScaffold(
      currentItem: DispatcherNavItem.dashboard,
      onItemSelected: (item) => _handleNavigation(context, item),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 700;
          final isMedium =
              constraints.maxWidth >= 700 && constraints.maxWidth < 1100;
          final isWide = constraints.maxWidth >= 1100;
          final bottomSpacing = dispatcherPageBottomSpacing(context);

          return Padding(
            padding: EdgeInsets.all(isWide
                ? 10
                : isCompact
                    ? 10
                    : 12),
            child: Column(
              children: [
                _TopBar(isWide: isWide, isCompact: isCompact),
                SizedBox(height: 8),
                Expanded(
                  child: _DashboardViewport(
                    isWide: isWide,
                    isMedium: isMedium,
                    isCompact: isCompact,
                    bottomSpacing: bottomSpacing,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleNavigation(BuildContext context, DispatcherNavItem item) {
    if (item == DispatcherNavItem.dashboard) return;

    final page = switch (item) {
      DispatcherNavItem.master => MasterData(),
      DispatcherNavItem.dashboard => DispatcherDashboard(),
      DispatcherNavItem.pivot => PivotEngine(),
    };

    navigateWithDispatcherTransition(context, page);
  }
}

class _DispatcherRailButton extends StatelessWidget {
  const _DispatcherRailButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final DispatcherNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (item) {
      DispatcherNavItem.dashboard =>
        (Icons.dashboard_outlined, uiBuilderDraftText('Dashboard')),
      DispatcherNavItem.master =>
        (Icons.dataset_outlined, uiBuilderDraftText('Master')),
      DispatcherNavItem.pivot =>
        (Icons.grid_view_outlined, uiBuilderDraftText('Pivot')),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Colors.white.withValues(alpha: 0.18) : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardViewport extends StatelessWidget {
  _DashboardViewport({
    required this.isWide,
    required this.isMedium,
    required this.isCompact,
    required this.bottomSpacing,
  });

  final bool isWide;
  final bool isMedium;
  final bool isCompact;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTightDesktop =
            kIsWeb && !isCompact && constraints.maxHeight < 980;
        final showWelcomeHeader = isCompact || !isTightDesktop;
        final showWelcomeDate = !isTightDesktop && constraints.maxHeight >= 920;
        final sectionGap = isTightDesktop ? 6.0 : 8.0;

        final content = SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showWelcomeHeader) ...[
                _WelcomeHeader(
                  isWide: isWide,
                  isCompact: isCompact,
                  showDateChip: showWelcomeDate,
                ),
                SizedBox(height: sectionGap),
              ],
              _StatsRow(isWide: isWide, isCompact: isCompact),
              SizedBox(height: sectionGap),
              _OverviewGrid(
                isWide: isWide,
                isMedium: isMedium,
                isCompact: isCompact,
                isTightDesktop: isTightDesktop,
              ),
              SizedBox(height: sectionGap),
              _BottomGrid(
                isWide: isWide,
                isMedium: isMedium,
                isTightDesktop: isTightDesktop,
              ),
            ],
          ),
        );

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomSpacing),
          child: content,
        );
      },
    );
  }
}

// ignore: unused_element
class _Sidebar extends StatelessWidget {
  _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B2A5B), Color(0xFF071A3A)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(top: 18, bottom: 18),
        child: Column(
          children: [
            _BrandRow(),
            SizedBox(height: 18),
            _ProfileCard(),
            SizedBox(height: 18),
            ...[
              _SidebarItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  selected: true),
              _SidebarItem(
                  icon: Icons.upload_file_outlined, label: 'File Upload'),
              _SidebarItem(
                  icon: Icons.apartment_outlined, label: 'Plant Update'),
              _SidebarItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Schedule Update'),
              _SidebarItem(
                  icon: Icons.dataset_outlined, label: 'Master Data'),
              _SidebarItem(
                  icon: Icons.grid_view_outlined, label: 'Pivot List'),
              _SidebarItem(
                  icon: Icons.local_shipping_outlined,
                  label: 'Dispatch Update'),
              _SidebarItem(
                  icon: Icons.dashboard_customize_outlined,
                  label: 'Dedicated Dashboard'),
            ].map((item) => Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: item,
                )),
            SizedBox(height: 18),
            Divider(color: Color(0x33FFFFFF), height: 1),
            SizedBox(height: 12),
            _SidebarFooter(),
          ],
        ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _BrandIcon(),
          SizedBox(width: 10),
          Text(uiBuilderDraftText('SupplyTrack'),
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandIcon extends StatelessWidget {
  _BrandIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Color(0xFF2F80ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0x552F80ED)),
      ),
      child:
          Icon(Icons.inventory_2_rounded, color: Colors.white, size: 20),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: Color(0xFF94A3B8)),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(uiBuilderDraftText('Dispatch User'),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(uiBuilderDraftText('Dispatcher'),
                  style: TextStyle(
                    color: Color(0xFFB7C6E3),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  _SidebarItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final background = selected ? Color(0xFF1E66D1) : Colors.transparent;
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: Colors.white, size: 20),
        title: Text(
          label,
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
        onTap: () {},
      ),
    );
  }
}

class _SidebarFooter extends StatelessWidget {
  _SidebarFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.notifications_none_rounded,
                  color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text(uiBuilderDraftText('Notifications'), style: TextStyle(color: Colors.white)),
              Spacer(),
              _Badge('8'),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text(uiBuilderDraftText('Logout'), style: TextStyle(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Color(0xFFE74C3C),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  _TopBar({required this.isWide, required this.isCompact});

  final bool isWide;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final title = Text(uiBuilderDraftText('Dashboard'),
      style: TextStyle(
        fontSize: isCompact ? 18 : 22,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0F172A),
      ),
    );

    final searchField = Expanded(
      child: Container(
        height: 46,
        margin: EdgeInsets.only(left: 16),
        padding: EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Color(0xFFF9FBFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Color(0xFFD7E1F0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(uiBuilderDraftText('Search PR No, Dispatch No, Vendor, Plant...'),
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 12),
            Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 26),
          ],
        ),
      ),
    );

    final userRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconCircle(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.notifications_none_rounded,
                  color: Color(0xFF1E293B)),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Color(0xFFE74C3C),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(uiBuilderDraftText('8'),
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        CircleAvatar(
          radius: 17,
          backgroundColor: Color(0xFF0F2F6F),
          child: Text(uiBuilderDraftText('DU'),
            style: TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
        if (!isCompact) ...[
          SizedBox(width: 10),
          Text(uiBuilderDraftText('Dispatch User'),
            style: TextStyle(
                fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
          ),
          SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF64748B)),
        ],
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFFE5EAF2)),
      ),
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
                    SizedBox(width: 12),
                    Expanded(child: title),
                    userRow,
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
                SizedBox(width: 14),
                title,
                if (!isCompact) searchField,
                SizedBox(width: 16),
                userRow,
              ],
            ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  _IconCircle({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Color(0xFFD7DEEA)),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  _WelcomeHeader({
    required this.isWide,
    required this.isCompact,
    required this.showDateChip,
  });

  final bool isWide;
  final bool isCompact;
  final bool showDateChip;

  @override
  Widget build(BuildContext context) {
    final headline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(uiBuilderDraftText('Welcome back, Dispatch User!'),
          style: TextStyle(
            fontSize: isCompact ? 21 : 25,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        SizedBox(height: 6),
        Text(uiBuilderDraftText("Here's what's happening with your dispatch operations today."),
          style: TextStyle(
            fontSize: isCompact ? 14 : 15,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );

    final dateChip = Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFE1E7F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_month_outlined,
              size: 18, color: Color(0xFF334155)),
          SizedBox(width: 10),
          Text(uiBuilderDraftText('22 May 2025, Thursday'),
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headline,
          if (!isCompact && showDateChip) ...[
            SizedBox(height: 12),
            dateChip,
          ],
        ],
      );
    }

    if (!showDateChip) {
      return headline;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: headline),
        dateChip,
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  _StatsRow({required this.isWide, required this.isCompact});

  final bool isWide;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final cards = <_StatCard>[
      _StatCard(
        title: 'Total PRs',
        value: '1,250',
        subtitle: 'All time',
        icon: Icons.description_outlined,
        color: Color(0xFF2F80ED),
      ),
      _StatCard(
        title: 'Dispatched',
        value: '950',
        subtitle: '76%',
        icon: Icons.local_shipping_outlined,
        color: Color(0xFF4CAF50),
      ),
      _StatCard(
        title: 'Pending',
        value: '200',
        subtitle: '16%',
        icon: Icons.schedule_outlined,
        color: Color(0xFFF59E0B),
      ),
      _StatCard(
        title: 'Delayed',
        value: '100',
        subtitle: '8%',
        icon: Icons.warning_amber_outlined,
        color: Color(0xFFEF4444),
      ),
      _StatCard(
        title: 'Billing Completed',
        value: '800',
        subtitle: '64%',
        icon: Icons.receipt_long_outlined,
        color: Color(0xFF6B5DD3),
      ),
      _StatCard(
        title: 'Billing Not Completed',
        value: '150',
        subtitle: '12%',
        icon: Icons.receipt_outlined,
        color: Color(0xFFA77A45),
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            Expanded(child: cards[i]),
            if (i != cards.length - 1) SizedBox(width: 12),
          ],
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: cards
          .map(
            (card) => SizedBox(
              width: isWide
                  ? 216
                  : isCompact
                      ? double.infinity
                      : 260,
              child: card,
            ),
          )
          .toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFFE5EAF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: Color(0xFF334155), fontSize: 12)),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  _OverviewGrid({
    required this.isWide,
    required this.isMedium,
    required this.isCompact,
    required this.isTightDesktop,
  });

  final bool isWide;
  final bool isMedium;
  final bool isCompact;
  final bool isTightDesktop;

  @override
  Widget build(BuildContext context) {
    final desktopChartPanelHeight = isTightDesktop ? 236.0 : 258.0;

    final children = [
      _ChartPanel(
        title: 'Dispatch Overview',
        footerLink: 'View all dispatches',
        chart: _RingChart(
          total: '1,250',
          centerLabel: 'Total PRs',
          segments: [
            _RingSegment(
                color: Color(0xFF4CAF50),
                label: 'Delivered',
                value: '950 (76%)',
                flex: 76),
            _RingSegment(
                color: Color(0xFF2F80ED),
                label: 'In Transit',
                value: '70 (6%)',
                flex: 6),
            _RingSegment(
                color: Color(0xFFF59E0B),
                label: 'Pending',
                value: '200 (16%)',
                flex: 16),
            _RingSegment(
                color: Color(0xFFEF4444),
                label: 'Delayed',
                value: '100 (8%)',
                flex: 8),
          ],
        ),
      ),
      _ChartPanel(
        title: 'Plant-wise Performance',
        footerLink: 'View full report',
        chart: _BarChart(),
      ),
      _ChartPanel(
        title: 'Billing Overview',
        footerLink: 'View billing',
        chart: _BillingRingChart(),
      ),
    ];

    if (isCompact) {
      return Column(
        children: [
          ...children.map((child) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: child,
              )),
        ],
      );
    }

    if (isMedium) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[0]),
              SizedBox(width: 12),
              Expanded(child: children[1]),
            ],
          ),
          SizedBox(height: 12),
          children[2],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SizedBox(
            height: desktopChartPanelHeight,
            child: children[0],
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: desktopChartPanelHeight,
            child: children[1],
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: desktopChartPanelHeight,
            child: children[2],
          ),
        ),
      ],
    );
  }
}

class _ChartPanel extends StatelessWidget {
  _ChartPanel({
    required this.title,
    required this.footerLink,
    required this.chart,
  });

  final String title;
  final String footerLink;
  final Widget chart;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                footerLink,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          chart,
        ],
      ),
    );
  }
}

class _RingSegment {
  _RingSegment({
    required this.color,
    required this.label,
    required this.value,
    required this.flex,
  });

  final Color color;
  final String label;
  final String value;
  final int flex;
}

class _RingChart extends StatelessWidget {
  _RingChart({
    required this.total,
    required this.centerLabel,
    required this.segments,
  });

  final String total;
  final String centerLabel;
  final List<_RingSegment> segments;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 360;

        final chart = _SegmentedDonutChart(
          segments: segments,
          total: total,
          centerLabel: centerLabel,
        );

        final legend = Column(
          children: segments
              .map(
                (segment) => Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: segment.color, shape: BoxShape.circle),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          segment.label,
                          style: TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        segment.value,
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );

        if (stacked) {
          return Column(
            children: [
              Center(child: chart),
              SizedBox(height: 12),
              legend,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            chart,
            SizedBox(width: 12),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _BarChart extends StatelessWidget {
  _BarChart();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _BarGroup(label: 'Plant 1', dispatched: 0.78, pending: 0.52),
                _BarGroup(label: 'Plant 2', dispatched: 0.63, pending: 0.38),
                _BarGroup(label: 'Plant 3', dispatched: 0.50, pending: 0.34),
                _BarGroup(label: 'Plant 4', dispatched: 0.40, pending: 0.28),
              ],
            ),
          ),
          SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Legend(color: Color(0xFF4CAF50), label: 'Dispatched'),
              _Legend(color: Color(0xFF2F80ED), label: 'Pending'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarGroup extends StatelessWidget {
  _BarGroup({
    required this.label,
    required this.dispatched,
    required this.pending,
  });

  final String label;
  final double dispatched;
  final double pending;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 112,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Bar(heightFactor: dispatched, color: Color(0xFF4CAF50)),
                SizedBox(width: 4),
                _Bar(heightFactor: pending, color: Color(0xFF2F80ED)),
              ],
            ),
          ),
          SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(color: Color(0xFF475569), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  _Bar({required this.heightFactor, required this.color});

  final double heightFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 102 * heightFactor,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        SizedBox(width: 8),
        Text(label, style: TextStyle(color: Color(0xFF334155))),
      ],
    );
  }
}

class _BillingRingChart extends StatelessWidget {
  _BillingRingChart();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 320;

        final segments = [
          _RingSegment(
            color: Color(0xFF6B5DD3),
            label: 'Billing Completed',
            value: '800 (84%)',
            flex: 84,
          ),
          _RingSegment(
            color: Color(0xFFA77A45),
            label: 'Billing Not Completed',
            value: '150 (16%)',
            flex: 16,
          ),
        ];

        final legend = Column(
          mainAxisSize: MainAxisSize.min,
          children: segments
              .map(
                (segment) => Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: segment.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(uiBuilderDraftText('${segment.label}  ${segment.value}'),
                        style: TextStyle(
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );

        if (stacked) {
          return Column(
            children: [
              _BillingRingVisual(segments: segments),
              SizedBox(height: 16),
              legend,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _BillingRingVisual(segments: segments),
            SizedBox(width: 16),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _BillingRingVisual extends StatelessWidget {
  _BillingRingVisual({required this.segments});

  final List<_RingSegment> segments;

  @override
  Widget build(BuildContext context) {
    return _SegmentedDonutChart(
      segments: segments,
      total: '950',
      centerLabel: 'Total',
    );
  }
}

class _SegmentedDonutChart extends StatelessWidget {
  _SegmentedDonutChart({
    required this.segments,
    required this.total,
    required this.centerLabel,
  });

  final List<_RingSegment> segments;
  final String total;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(156),
            painter: _DonutChartPainter(segments: segments),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total,
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              Text(
                centerLabel,
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({required this.segments});

  final List<_RingSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 18.0;
    const gapRadians = 0.08;
    final center = size.center(Offset.zero);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final totalFlex =
        segments.fold<int>(0, (sum, segment) => sum + segment.flex);

    final basePaint = Paint()
      ..color = Color(0xFFF1F5F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, basePaint);

    var startAngle = -math.pi / 2;
    for (final segment in segments) {
      final sweepAngle = (segment.flex / totalFlex) * math.pi * 2;
      final adjustedSweep = math.max(
          0.0, sweepAngle - (segment.flex == totalFlex ? 0 : gapRadians));
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, adjustedSweep, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.segments != segments;
  }
}

class _BottomGrid extends StatelessWidget {
  _BottomGrid({
    required this.isWide,
    required this.isMedium,
    required this.isTightDesktop,
  });

  final bool isWide;
  final bool isMedium;
  final bool isTightDesktop;

  @override
  Widget build(BuildContext context) {
    final desktopPanelHeight = isTightDesktop ? 374.0 : 414.0;

    final widgets = [
      _ListPanel(
        title: 'Critical Alerts',
        footer: 'View all alerts',
        items: [
          _AlertItem(
            icon: Icons.warning_amber_outlined,
            color: Color(0xFFEF4444),
            title: '100 PRs are delayed',
            subtitle: 'These PRs are past the expected delivery date.',
            time: '10 min ago',
          ),
          _AlertItem(
            icon: Icons.schedule_outlined,
            color: Color(0xFFF59E0B),
            title: '200 PRs are pending',
            subtitle: 'These PRs are pending for dispatch.',
            time: '25 min ago',
          ),
          _AlertItem(
            icon: Icons.description_outlined,
            color: Color(0xFF6B5DD3),
            title: '150 PRs are pending billing',
            subtitle: 'Dispatch completed but billing not done.',
            time: '1 hr ago',
          ),
          _AlertItem(
            icon: Icons.info_outline,
            color: Color(0xFF2F80ED),
            title: 'Schedule updated for Plant 2',
            subtitle: 'New schedule has been uploaded.',
            time: '2 hrs ago',
          ),
        ],
      ),
      _QuickNavPanel(),
      _ListPanel(
        title: 'Recent Activity',
        footer: 'View all activity',
        items: [
          _ActivityItem(
            color: Color(0xFF4CAF50),
            title: 'Dispatch DISP1001 marked as Delivered',
            subtitle: 'Plant 1',
            time: '5 min ago',
          ),
          _ActivityItem(
            color: Color(0xFF2F80ED),
            title: 'Dispatch DISP1002 updated to In Transit',
            subtitle: 'Plant 2',
            time: '20 min ago',
          ),
          _ActivityItem(
            color: Color(0xFFF59E0B),
            title: 'Schedule uploaded for May 2025',
            subtitle: 'Plant 3',
            time: '1 hr ago',
          ),
          _ActivityItem(
            color: Color(0xFF6B5DD3),
            title: 'Billing updated for PR10001',
            subtitle: 'Vendor A',
            time: '2 hrs ago',
          ),
        ],
      ),
    ];

    if (!isWide && !isMedium) {
      return Column(
        children: [
          ...widgets.map((widget) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: widget,
              )),
        ],
      );
    }

    if (isMedium) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: widgets[0]),
              SizedBox(width: 12),
              Expanded(child: widgets[1]),
            ],
          ),
          SizedBox(height: 12),
          widgets[2],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SizedBox(height: desktopPanelHeight, child: widgets[0]),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(height: desktopPanelHeight, child: widgets[1]),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(height: desktopPanelHeight, child: widgets[2]),
        ),
      ],
    );
  }
}

class _ListPanel extends StatelessWidget {
  _ListPanel({
    required this.title,
    required this.footer,
    required this.items,
  });

  final String title;
  final String footer;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                footer,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Divider(height: 1),
          SizedBox(height: 8),
          Expanded(
            child: ClipRect(
              child: SingleChildScrollView(
                physics: ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertItem extends StatelessWidget {
  _AlertItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(subtitle,
                    style: TextStyle(
                        color: Color(0xFF64748B), fontSize: 13)),
              ],
            ),
          ),
          SizedBox(width: 10),
          Text(time,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  _ActivityItem({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final Color color;
  final String title;
  final String subtitle;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                  width: 10,
                  height: 10,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
              Container(width: 1, height: 44, color: Color(0xFFD7DEEA)),
            ],
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(subtitle,
                    style: TextStyle(
                        color: Color(0xFF64748B), fontSize: 13)),
              ],
            ),
          ),
          SizedBox(width: 10),
          Text(time,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        ],
      ),
    );
  }
}

class _QuickNavPanel extends StatelessWidget {
  _QuickNavPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(uiBuilderDraftText('Quick Navigation'),
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tiles = [
                  (
                    'File Upload',
                    Icons.cloud_upload_outlined,
                    Color(0xFF2F80ED)
                  ),
                  ('Plant Update', Icons.apartment_outlined, Color(0xFF4CAF50)),
                  (
                    'Schedule Update',
                    Icons.calendar_month_outlined,
                    Color(0xFF6B5DD3)
                  ),
                  ('Master Data', Icons.storage_outlined, Color(0xFFF59E0B)),
                  (
                    'Pivot Summary',
                    Icons.table_chart_outlined,
                    Color(0xFF38BDF8)
                  ),
                  (
                    'Dispatch Update',
                    Icons.local_shipping_outlined,
                    Color(0xFF2F80ED)
                  ),
                ];

                final availableWidth = constraints.maxWidth;
                final tileHeight = constraints.maxHeight > 320 ? 92.0 : 82.0;
                final tileWidth = (availableWidth - 10) / 2;

                return ClipRect(
                  child: SingleChildScrollView(
                    physics: ClampingScrollPhysics(),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final tile in tiles)
                          SizedBox(
                            width: tileWidth,
                            height: tileHeight,
                            child: _QuickNavTile(
                              icon: tile.$2,
                              label: tile.$1,
                              color: tile.$3,
                              compact: true,
                              onTap: switch (tile.$1) {
                                'File Upload' => () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ScheduleUpload(),
                                      ),
                                    );
                                  },
                                'Schedule Update' => () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ScheduleSheet(),
                                      ),
                                    );
                                  },
                                'Master Data' => () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => MasterData(),
                                      ),
                                    );
                                  },
                                'Pivot Summary' => () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => PivotEngine(),
                                      ),
                                    );
                                  },
                                _ => null,
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickNavTile extends StatelessWidget {
  _QuickNavTile({
    required this.icon,
    required this.label,
    required this.color,
    this.compact = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: EdgeInsets.all(compact ? 8 : 10),
          decoration: BoxDecoration(
            color: Color(0xFFFBFDFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFDCE4F2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: compact ? 28 : 34, color: color),
              SizedBox(height: compact ? 4 : 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: compact
                    ? TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      )
                    : TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MasterData extends StatelessWidget {
  MasterData({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(uiBuilderDraftText('MasterData (stub)'))));
  }
}

class PivotEngine extends StatelessWidget {
  PivotEngine({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(uiBuilderDraftText('PivotEngine (stub)'))));
  }
}

class ScheduleSheet extends StatelessWidget {
  ScheduleSheet({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(uiBuilderDraftText('ScheduleSheet (stub)'))));
  }
}

class ScheduleUpload extends StatelessWidget {
  ScheduleUpload({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(uiBuilderDraftText('ScheduleUpload (stub)'))));
  }
}



final ValueNotifier<Map<String, String>> uiBuilderDraftTextOverrides =
    ValueNotifier(<String, String>{});

String uiBuilderDraftText(String original) {
  return uiBuilderDraftTextOverrides.value[original] ?? original;
}

void updateUiBuilderDraftTextOverrides(Map<String, String> overrides) {
  uiBuilderDraftTextOverrides.value = Map<String, String>.from(overrides);
}

void clearUiBuilderDraftTextOverrides() {
  uiBuilderDraftTextOverrides.value = <String, String>{};
}

class UiBuilderDraftOverrideScope extends StatelessWidget {
  const UiBuilderDraftOverrideScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, String>>(
      valueListenable: uiBuilderDraftTextOverrides,
      builder: (context, value, child) => child!,
      child: child,
    );
  }
}
