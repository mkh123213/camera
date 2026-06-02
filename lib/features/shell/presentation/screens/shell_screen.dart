import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';

class ShellScreen extends StatefulWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final navItems = _getNavItems(authState);
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isWide ? null : _buildDrawer(context, navItems, location, authState),
      body: Row(
        children: [
          if (isWide) _buildSidebar(context, navItems, location, authState),
          Expanded(
            child: Column(
              children: [
                _buildHeader(context, isWide),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, List<_NavItem> items,
      String location, AuthState authState) {
    final theme = Theme.of(context);
    return Container(
      width: 256,
      color: theme.colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          _buildLogo(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: items.map((item) {
                final active = location == item.path ||
                    (item.path != '/' && location.startsWith(item.path));
                return _NavTile(item: item, active: active);
              }).toList(),
            ),
          ),
          _buildUserFooter(context, authState),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, List<_NavItem> items,
      String location, AuthState authState) {
    return Drawer(
      child: Column(
        children: [
          _buildLogo(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: items.map((item) {
                final active = location == item.path ||
                    (item.path != '/' && location.startsWith(item.path));
                return _NavTile(
                  item: item,
                  active: active,
                  onTap: () {
                    Navigator.pop(context);
                    context.go(item.path);
                  },
                );
              }).toList(),
            ),
          ),
          _buildUserFooter(context, authState),
        ],
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.construction, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('app_name'.tr(),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text('construction_portal'.tr(),
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    final theme = Theme.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          if (!isWide)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          const Spacer(),
          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(
                color: Colors.green, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text('system_online'.tr(),
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildUserFooter(BuildContext context, AuthState authState) {
    final theme = Theme.of(context);
    final user = authState.user;
    if (user == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.primary,
            child: Text(user.displayInitial,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName ?? 'User',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(user.role,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 18),
            tooltip: 'logout'.tr(),
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),
    );
  }

  List<_NavItem> _getNavItems(AuthState authState) {
    if (authState.isOwner) {
      return [_NavItem(Icons.home, 'owner_portal'.tr(), '/owner-portal')];
    }
    if (authState.isManager) {
      return [
        _NavItem(Icons.dashboard, 'dashboard'.tr(), '/'),
        _NavItem(Icons.business, 'projects'.tr(), '/projects'),
        _NavItem(Icons.home, 'apartments'.tr(), '/apartments'),
      ];
    }
    return [
      _NavItem(Icons.dashboard, 'dashboard'.tr(), '/'),
      _NavItem(Icons.business, 'projects'.tr(), '/projects'),
      _NavItem(Icons.home, 'apartments'.tr(), '/apartments'),
      _NavItem(Icons.videocam, 'cameras'.tr(), '/cameras'),
      _NavItem(Icons.description, 'audit_log'.tr(), '/audit-log'),
    ];
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String path;
  _NavItem(this.icon, this.label, this.path);
}

class _NavTile extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final VoidCallback? onTap;

  const _NavTile({required this.item, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        selected: active,
        selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.1),
        leading: Icon(item.icon, size: 20,
            color: active ? theme.colorScheme.primary : null),
        title: Text(item.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              color: active ? theme.colorScheme.primary : null,
            )),
        onTap: onTap ?? () => context.go(item.path),
      ),
    );
  }
}
