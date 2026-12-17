// A person's photo opens their profile (since 2026-12-14): UserAvatar,
// AvatarInitials and OwnerAttributionRow take a required, nullable userId, so
// the compiler makes every photo drawn through them decide — whose it is, or
// a null with the reason it opens nothing.
//
// A photo drawn by hand skips that decision: the trip page's owner row was a
// bare CircleAvatar with the owner's picture, and opened nothing. This holds
// it for code nobody has written yet: no CircleAvatar in lib/ carries an image
// except the one inside UserAvatar.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _avatar = 'lib/shared/widgets/user_avatar.dart';

/// The argument list of every `CircleAvatar(` call in [source].
Iterable<String> _circleAvatarCalls(String source) sync* {
  const open = 'CircleAvatar(';
  var from = 0;
  while (true) {
    final start = source.indexOf(open, from);
    if (start < 0) return;
    var depth = 0;
    var i = start + open.length - 1;
    for (; i < source.length; i++) {
      final c = source[i];
      if (c == '(') depth++;
      if (c == ')' && --depth == 0) break;
    }
    yield source.substring(start, i);
    from = start + open.length;
  }
}

void main() {
  test('only $_avatar draws a CircleAvatar with a picture', () {
    final offenders = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (file.path == _avatar) continue;
      for (final call in _circleAvatarCalls(file.readAsStringSync())) {
        if (call.contains('backgroundImage:') ||
            call.contains('foregroundImage:')) {
          offenders.add(file.path);
        }
      }
    }
    expect(offenders, isEmpty,
        reason: "draw a person's photo with UserAvatar or AvatarInitials, "
            'and give it the userId whose profile a tap opens.');
  });

  test('the guard finds a hand-drawn photo', () {
    expect(
      _circleAvatarCalls('''
        CircleAvatar(
          radius: 18,
          backgroundImage: provider(url, other(x)),
          child: Text(name),
        )
      ''').single,
      contains('backgroundImage:'),
    );
  });
}
