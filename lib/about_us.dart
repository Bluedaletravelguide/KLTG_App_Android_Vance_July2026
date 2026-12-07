import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:kltheguide/theme/app_icons.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'generated/l10n.dart';
import 'services/api_service.dart';
import 'widgets/api_future_view.dart';
import 'widgets/content_safe_area.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final theme = Theme.of(context);
    final cards = theme.extension<AppComponentColors>() ??
        (theme.brightness == Brightness.dark
            ? AppComponentColors.dark
            : AppComponentColors.light);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          S.of(context).aboutUs,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [AppBarMore(iconColor: palette.accent)],
      ),
      body: ContentSafeArea(child: ApiFutureView<Map<String, dynamic>>(
        load: fetchSiteInfo,
        builder: (context, info) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo + tagline
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/Logo_100x50.png',
                        height: 50,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'KL The Guide',
                      style: TextStyle(
                        fontFamily: 'Raleway',
                        fontWeight: FontWeight.w900,
                        fontSize: 28,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      field(info, 'tagline'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Raleway',
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Company Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    _buildSectionHeader(
                      icon: Icons.business_rounded,
                      title: S.of(context).ourCompany,
                      palette: palette,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        S.of(context).ourCompanyDescription,
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Social Media Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    _buildSectionHeader(
                      icon: Icons.share_rounded,
                      title: S.of(context).findUs,
                      palette: palette,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _buildSocialMediaButton(
                          icon: Icons.facebook_sharp,
                          colors: cards.facebook,
                          label: 'Facebook',
                          url: field(info, 'facebook_url'),
                        ),
                        _buildSocialMediaButton(
                          icon: MyFlutterApp.instagram_1,
                          colors: cards.instagram,
                          label: 'Instagram',
                          url: field(info, 'instagram_url'),
                        ),
                        _buildSocialMediaButton(
                          icon: Icons.tiktok,
                          colors: cards.tiktok,
                          label: 'TikTok',
                          url: field(info, 'tiktok_url'),
                        ),
                        _buildSocialMediaButton(
                          icon: Icons.public,
                          colors: cards.website,
                          label: 'Website',
                          url: field(info, 'website_url'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Version Section
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                // Same blue card as the Find Us cards: no shadow; the
                // border (dark mode only) is drawn on top, adding no size.
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cards.appVersion.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cards.appVersion.border),
                  ),
                  child: FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cards.appVersion.label,
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.red.shade400),
                            const SizedBox(width: 8),
                            Text(
                              S.of(context).errorLoadingVersion,
                              style: TextStyle(color: Colors.red.shade400),
                            ),
                          ],
                        );
                      } else {
                        String appVersion = snapshot.data!.version;
                        String buildNumber = snapshot.data!.buildNumber;

                        return Column(
                          children: [
                            // 32px icon in a white circle. The circle's
                            // padding comes out of the gap below, so the
                            // card keeps its height.
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: cards.appVersion.iconCircle,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.info_outline_rounded,
                                color: cards.appVersion.icon,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              S.of(context).appVersion(appVersion, buildNumber),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: cards.appVersion.label,
                              ),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Text(
                      '© ${DateTime.now().year} KL The Guide',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'All Rights Reserved',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required HomePalette palette,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: palette.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: palette.accent,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  /// Find Us card: same blue card colors as Home's quick access cards
  /// (from [AppComponentColors]); sizes unchanged. No shadow; the border
  /// (dark mode only) is stroked on the shape, so it adds no size.
  Widget _buildSocialMediaButton({
    required IconData icon,
    required ActionCardColors colors,
    required String label,
    required String url,
  }) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border, width: 1),
      ),
      child: InkWell(
        onTap: url.isEmpty ? null : () => UrlService.launchURL(url),
        borderRadius: radius,
        child: Container(
          width: 140,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.iconCircle,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: colors.icon,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
