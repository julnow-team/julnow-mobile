import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import 'profile_provider.dart';

// Name card on top of Settings, opens Edit profile
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, required this.session});

  final String session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);

    return ref
        .watch(profileProvider(session))
        .when(
          skipLoadingOnReload: true,
          loading: () => const SizedBox(height: 80, child: LoadingView()),
          error: (error, stack) => ErrorView(
            compact: true,
            error: error,
            onRetry: () => ref.invalidate(profileProvider(session)),
          ),
          data: (profile) {
            final avatar = profile.avatarUrl;
            // White on the picture in both themes
            return Material(
              borderRadius: BorderRadius.circular(27),
              clipBehavior: Clip.antiAlias,
              child: Ink.image(
                image: const AssetImage('assets/images/settings_banner.png'),
                fit: BoxFit.cover,
                colorFilter: const ColorFilter.mode(
                  Colors.black38,
                  BlendMode.darken,
                ),
                child: InkWell(
                  onTap: () => context.push('/profile/edit'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 80),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            foregroundImage:
                                avatar != null && avatar.startsWith('http')
                                ? NetworkImage(avatar)
                                : null,
                            child: const Icon(
                              CupertinoIcons.person_fill,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  t.viewAccount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            CupertinoIcons.chevron_right,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
  }
}
