import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';

void main() {
  test('image map: object or one-element list, empty images dropped', () {
    expect(
      ContentRepository.parseImageMap(
          {'lrt': 'a.jpg', 'mrt': '', 'ktm': null}, 'x'),
      {'lrt': 'a.jpg'},
    );
    expect(
      ContentRepository.parseImageMap([
        {'glance': 'g.jpg'}
      ], 'x'),
      {'glance': 'g.jpg'},
    );
  });

  test('empty or wrong shape throws, so fallbacks apply', () {
    expect(() => ContentRepository.parseImageMap(<String, dynamic>{}, 'x'),
        throwsFormatException);
    expect(() => ContentRepository.parseImageMap('nope', 'x'),
        throwsFormatException);
  });

  test('travel tips', () {
    final tips = ContentRepository.parseTravelTips({
      'visa': {'image': 'v.jpg', 'link': 'https://x'},
      'bad': 'skip',
    });
    expect(tips.keys, ['visa']);
    expect(tips['visa']!.image, 'v.jpg');
    expect(tips['visa']!.link, 'https://x');
  });
}
