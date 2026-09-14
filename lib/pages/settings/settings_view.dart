// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../widgets/mxc_image_viewer.dart';
import '../../widgets/qr_code_viewer.dart';
import 'settings.dart';

class SettingsView extends StatelessWidget {
  final SettingsController controller;

  const SettingsView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = L10n.of(context);
    final activeRoute = GoRouter.of(
      context,
    ).routeInformationProvider.value.uri.path;

    // WhatsApp paints its settings list on the plain surface instead of the
    // beige `scaffoldBackgroundColor` the chat timeline uses, and the app bar
    // shares that surface so the header does not cut the page in two.
    final surface = isDark ? FluffyThemes.whatsappDarkSurface : Colors.white;
    final onSurface = isDark ? Colors.white : FluffyThemes.whatsappLightText;
    final accent = isDark
        ? FluffyThemes.whatsappSecondaryGreen
        : FluffyThemes.whatsappPrimaryGreen;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: FluffyThemes.isColumnMode(context)
            ? null
            : BackButton(onPressed: () => context.go('/rooms')),
        title: Text(
          l10n.settings,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
        ),
      ),
      body: ListTileTheme(
        iconColor: isDark
            ? FluffyThemes.whatsappDarkIcon
            : FluffyThemes.whatsappLightIcon,
        child: ListView(
          key: const Key('SettingsListViewContent'),
          padding: const EdgeInsets.only(bottom: 24),
          children: <Widget>[
            _ProfileHeader(controller: controller, surface: surface),
            _SettingsDivider(),
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(l10n.account),
              subtitle: Text(l10n.settingsAccountSubtitle),
              onTap: () => context.go('/rooms/settings/security'),
            ),
            _SettingsDivider(),
            ListTile(
              leading: const Icon(Icons.chat_outlined),
              title: Text(l10n.chat),
              subtitle: Text(l10n.settingsChatSubtitle),
              tileColor: _selectedTileColor(theme, activeRoute, 'chat'),
              onTap: () => context.go('/rooms/settings/chat'),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(l10n.notifications),
              subtitle: Text(l10n.settingsNotificationsSubtitle),
              tileColor: _selectedTileColor(
                theme,
                activeRoute,
                'notifications',
              ),
              onTap: () => context.go('/rooms/settings/notifications'),
            ),
            ListTile(
              leading: const Icon(Icons.devices_outlined),
              title: Text(l10n.devices),
              subtitle: Text(l10n.settingsDevicesSubtitle),
              tileColor: _selectedTileColor(theme, activeRoute, 'devices'),
              onTap: () => context.go('/rooms/settings/devices'),
            ),
            _SettingsDivider(),
            SwitchListTile.adaptive(
              controlAffinity: ListTileControlAffinity.trailing,
              value: controller.cryptoIdentityConnected == true,
              secondary: const Icon(Icons.backup_outlined),
              title: Text(l10n.chatBackup),
              subtitle: Text(l10n.settingsChatBackupSubtitle),
              onChanged: controller.firstRunBootstrapAction,
              contentPadding: const EdgeInsets.only(left: 16, right: 8),
              activeThumbColor: Colors.white,
              activeTrackColor: accent,
            ),
            _SettingsDivider(),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(l10n.settingsHelpPrivacy),
              subtitle: Text(l10n.settingsHelpPrivacySubtitle),
              onTap: () => launchUrlString(AppSettings.privacyPolicy.value),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.about),
              subtitle: Text(l10n.settingsAboutSubtitle),
              onTap: () => PlatformInfos.showDialog(context),
            ),
            _SettingsDivider(),
            ListTile(
              leading: const Icon(
                Icons.logout_outlined,
                color: Colors.redAccent,
              ),
              title: Text(
                l10n.logout,
                style: const TextStyle(color: Colors.redAccent),
              ),
              onTap: controller.logoutAction,
            ),
          ],
        ),
      ),
    );
  }

  /// Highlights the settings branch the user is currently inside.
  Color? _selectedTileColor(
    ThemeData theme,
    String activeRoute,
    String branch,
  ) {
    if (!activeRoute.startsWith('/rooms/settings/$branch')) return null;
    return theme.brightness == Brightness.dark
        ? FluffyThemes.whatsappDarkSelected
        : FluffyThemes.whatsappLightSelected;
  }
}

/// Hairline rule that keeps the WhatsApp group rhythm without boxing every
/// row, inset so it lines up with the row titles rather than the icons.
class _SettingsDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, indent: 72, color: Theme.of(context).dividerColor);
}

/// The tappable profile row at the top of the settings list.
class _ProfileHeader extends StatelessWidget {
  final SettingsController controller;
  final Color surface;

  const _ProfileHeader({required this.controller, required this.surface});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = L10n.of(context);
    final accent = isDark
        ? FluffyThemes.whatsappSecondaryGreen
        : FluffyThemes.whatsappPrimaryGreen;

    return FutureBuilder<Profile>(
      future: controller.profileFuture,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final avatar = profile?.avatarUrl;
        final mxid = Matrix.of(context).client.userID ?? l10n.user;
        final displayname = profile?.displayName ?? mxid.localpart ?? mxid;
        return InkWell(
          onTap: controller.setDisplaynameAction,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Stack(
                  children: [
                    Avatar(
                      mxContent: avatar,
                      name: displayname,
                      size: 64,
                      onTap: avatar != null
                          ? () => showDialog(
                              context: context,
                              builder: (_) => MxcImageViewer(avatar),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: surface, width: 2),
                        ),
                        child: Material(
                          color: accent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: controller.setAvatarAction,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.camera_alt,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : FluffyThemes.whatsappLightText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mxid,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.settingsProfileHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant.withAlpha(
                            160,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.qr_code_2, size: 24, color: accent),
                  tooltip: l10n.settingsMyQrCode,
                  onPressed: () => showQrCodeViewer(context, mxid),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
