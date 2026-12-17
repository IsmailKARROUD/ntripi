// A person's photo opens their profile (2026-12-14). Before it, a trip's owner
// on a feed card or a trip page, a notification's sender and a follow request
// opened nothing; and rows that did open a profile pushed /profile/<own id>
// for the viewer's own row — a stranger's view of yourself, with a Follow
// button the server refuses. Your own photo opens your Profile tab.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/features/itineraries/domain/ratings_page.dart';
import 'package:ntripi/features/itineraries/presentation/ratings_page_screen.dart';
import 'package:ntripi/features/notifications/domain/app_notification.dart';
import 'package:ntripi/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/moderation_status.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/user_avatar.dart';

const _me = 'me-1';
const _anna = 'anna-2';

class _FakeMyProfile extends MyProfileNotifier {
  @override
  Future<User> build() async => User(
        id: _me,
        username: 'myself',
        isPrivate: false,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime(2024),
      );
}

/// [page] on a router with the two ways out a photo can take: someone's
/// profile, or the Profile tab.
Future<void> _pump(WidgetTester tester, Widget page) async {
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (_, _) => Scaffold(
          body: Column(
            children: [
              // As the shell's Profile tab does: the signed-in profile is
              // loaded whenever a photo is on screen.
              Consumer(builder: (_, ref, _) {
                ref.watch(myProfileProvider);
                return const SizedBox.shrink();
              }),
              page,
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/profile/me',
        builder: (_, _) => const Scaffold(body: Text('my profile tab')),
      ),
      GoRoute(
        path: '/profile/:userId',
        builder: (_, s) =>
            Scaffold(body: Text('profile of ${s.pathParameters['userId']}')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [myProfileProvider.overrideWith(_FakeMyProfile.new)],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppNotification _rated({String? actorId = _anna}) => AppNotification(
      id: 'n1',
      type: NotificationType.itineraryRated,
      subtype: null,
      createdAt: DateTime.now(),
      read: false,
      actorId: actorId,
      actorUsername: 'anna',
      actorDisplayName: 'Anna',
      actorAvatarUrl: null,
      entityType: 'itinerary',
      entityId: 'trip-1',
      entityTitle: 'Lisbon',
    );

RatingWithUser _review(String authorId) => RatingWithUser(
      score: 4,
      note: null,
      updatedAt: DateTime.utc(2026, 1, 1),
      id: 'rating-1',
      moderationStatus: ModerationStatus.approved,
      user: RaterInfo(
        userId: authorId,
        username: 'someone',
        displayName: 'Someone',
        avatarUrl: null,
      ),
    );

void main() {
  group("a trip owner's photo and name", () {
    testWidgets("Given someone else's trip, When the photo is tapped, Then "
        'their profile opens', (tester) async {
      await _pump(
        tester,
        const OwnerAttributionRow(
            displayName: 'Anna', username: 'anna', userId: _anna),
      );

      await tester.tap(find.byType(AvatarInitials));
      await tester.pumpAndSettle();

      expect(find.text('profile of $_anna'), findsOneWidget);
    });

    testWidgets('When the name is tapped, Then the same profile opens',
        (tester) async {
      await _pump(
        tester,
        const OwnerAttributionRow(
            displayName: 'Anna', username: 'anna', userId: _anna),
      );

      await tester.tap(find.text('@anna'));
      await tester.pumpAndSettle();

      expect(find.text('profile of $_anna'), findsOneWidget);
    });

    testWidgets('Given my own trip, When my photo is tapped, Then my Profile '
        'tab opens, not a stranger\'s view of me', (tester) async {
      await _pump(
        tester,
        const OwnerAttributionRow(
            displayName: 'Me', username: 'myself', userId: _me),
      );

      await tester.tap(find.byType(AvatarInitials));
      await tester.pumpAndSettle();

      expect(find.text('my profile tab'), findsOneWidget);
      expect(find.text('profile of $_me'), findsNothing);
    });

    testWidgets('Given an owner whose account is gone, Then nothing in the '
        'row opens', (tester) async {
      await _pump(
        tester,
        const OwnerAttributionRow(
            displayName: 'Gone', username: 'gone', userId: null),
      );

      expect(
        find.descendant(
            of: find.byType(OwnerAttributionRow),
            matching: find.byType(InkWell)),
        findsNothing,
      );
      await tester.tap(find.byType(AvatarInitials));
      await tester.pumpAndSettle();
      expect(find.byType(OwnerAttributionRow), findsOneWidget);
    });
  });

  group("a photo's own tap target", () {
    testWidgets('a photo that opens a profile is a button saying so',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        const UserAvatar(avatarUrl: null, radius: 20, userId: _anna),
      );

      expect(
        find.bySemanticsLabel('View profile'),
        findsOneWidget,
      );
      await tester.tap(find.byType(UserAvatar));
      await tester.pumpAndSettle();
      expect(find.text('profile of $_anna'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a photo given no userId opens nothing', (tester) async {
      await _pump(
        tester,
        const UserAvatar(avatarUrl: null, radius: 20, userId: null),
      );

      expect(find.byType(InkWell), findsNothing);
    });
  });

  group('a notification', () {
    testWidgets("When the sender's photo is tapped, Then the sender's profile "
        'opens, not what the notification is about', (tester) async {
      var rowTaps = 0;
      await _pump(
        tester,
        NotificationTile(
          notification: _rated(),
          isLast: true,
          onTap: () => rowTaps++,
        ),
      );

      await tester.tap(find.byType(AvatarInitials));
      await tester.pumpAndSettle();

      expect(find.text('profile of $_anna'), findsOneWidget);
      expect(rowTaps, 0);
    });

    testWidgets('When the rest of the row is tapped, Then it still opens what '
        'the notification is about', (tester) async {
      var rowTaps = 0;
      await _pump(
        tester,
        NotificationTile(
          notification: _rated(),
          isLast: true,
          onTap: () => rowTaps++,
        ),
      );

      await tester.tap(find.textContaining('Anna'));
      await tester.pumpAndSettle();

      expect(rowTaps, 1);
      expect(find.text('profile of $_anna'), findsNothing);
    });
  });

  group('a review', () {
    testWidgets("Given someone else's review, When it is tapped, Then their "
        'profile opens', (tester) async {
      await _pump(tester, RatingListTile(rating: _review(_anna), viewerId: _me));

      await tester.tap(find.text('Someone'));
      await tester.pumpAndSettle();

      expect(find.text('profile of $_anna'), findsOneWidget);
    });

    testWidgets('Given my own review, When it is tapped, Then my Profile tab '
        'opens — no Follow button aimed at myself', (tester) async {
      await _pump(tester, RatingListTile(rating: _review(_me), viewerId: _me));

      await tester.tap(find.text('Someone'));
      await tester.pumpAndSettle();

      expect(find.text('my profile tab'), findsOneWidget);
      expect(find.text('profile of $_me'), findsNothing);
    });
  });
}
