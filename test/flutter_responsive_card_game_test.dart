import 'package:flutter/material.dart';
import 'package:flutter_responsive_card_game/flutter_responsive_card_game.dart';
import 'package:flutter_test/flutter_test.dart';

/// This file used to be the unmodified `flutter create --template=package`
/// stub: a test for a `Calculator` class that does not exist in this package.
/// It did not fail — it did not *compile*, so the entire suite was unrunnable
/// and `flutter test` reported an analysis error rather than a red test. The
/// package shipped with the appearance of tests and none of the substance.
///
/// These exercise the real surface: scaling is clamped at both ends, device
/// categorisation holds at its documented breakpoints, and cards keep their
/// 2:3 ratio on every device class.

/// Pumps a widget at a fixed screen size and hands back its BuildContext,
/// since every method here reads MediaQuery.
Future<BuildContext> contextAt(WidgetTester tester, Size size) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return captured;
}

// Real devices, so a breakpoint change reads as "iPhone SE moved category"
// rather than as an abstract number changing.
const iPhoneSE = Size(375, 667);
const iPhone16 = Size(393, 852);
const iPhone16ProMax = Size(440, 956);

void main() {
  group('scale factors are clamped', () {
    testWidgets('baseline device scales at 1.0', (tester) async {
      final context = await contextAt(tester, iPhone16);
      expect(ResponsiveUtils.getScaleFactor(context), closeTo(1.0, 0.001));
      expect(ResponsiveUtils.getHeightScaleFactor(context), closeTo(1.0, 0.001));
    });

    testWidgets('an absurdly narrow screen cannot scale below the floor',
        (tester) async {
      // The clamp is the point: unclamped, a 100px-wide window would shrink
      // cards to a quarter size and the layout would collapse rather than
      // degrade.
      final context = await contextAt(tester, const Size(100, 400));
      expect(ResponsiveUtils.getScaleFactor(context), 0.8);
      expect(ResponsiveUtils.getHeightScaleFactor(context), 0.85);
    });

    testWidgets('a tablet-sized screen cannot scale above the ceiling',
        (tester) async {
      final context = await contextAt(tester, const Size(2000, 3000));
      expect(ResponsiveUtils.getScaleFactor(context), 1.2);
      expect(ResponsiveUtils.getHeightScaleFactor(context), 1.15);
    });

    testWidgets('width, font and padding all follow the width scale',
        (tester) async {
      final context = await contextAt(tester, const Size(2000, 3000));
      expect(ResponsiveUtils.scaleWidth(context, 100), closeTo(120, 0.001));
      expect(ResponsiveUtils.scaleFont(context, 10), closeTo(12, 0.001));
      final padding = ResponsiveUtils.scalePadding(
        context,
        const EdgeInsets.fromLTRB(10, 20, 30, 40),
      );
      expect(padding.left, closeTo(12, 0.001));
      expect(padding.top, closeTo(24, 0.001));
      expect(padding.right, closeTo(36, 0.001));
      expect(padding.bottom, closeTo(48, 0.001));
    });

    testWidgets('height scaling uses the height factor, not the width one',
        (tester) async {
      // These clamp differently (0.85–1.15 vs 0.8–1.2). Reaching for the wrong
      // one is an easy edit to make and produces a subtly stretched layout.
      final context = await contextAt(tester, const Size(2000, 3000));
      expect(ResponsiveUtils.scaleHeight(context, 100), closeTo(115, 0.001));
    });
  });

  group('device categories', () {
    testWidgets('real devices land in the documented buckets', (tester) async {
      for (final entry in {
        iPhoneSE: DeviceSize.compact,
        iPhone16: DeviceSize.standard,
        iPhone16ProMax: DeviceSize.large,
      }.entries) {
        final context = await contextAt(tester, entry.key);
        expect(ResponsiveUtils.getDeviceSize(context), entry.value,
            reason: '${entry.key} should be ${entry.value}');
      }
    });

    testWidgets('the breakpoints are inclusive exactly where documented',
        (tester) async {
      // 750 and 920 are the boundaries in the doc comment; an off-by-one here
      // silently moves whole device families between layouts.
      expect(
          ResponsiveUtils.getDeviceSize(
              await contextAt(tester, const Size(393, 750))),
          DeviceSize.compact);
      expect(
          ResponsiveUtils.getDeviceSize(
              await contextAt(tester, const Size(393, 751))),
          DeviceSize.standard);
      expect(
          ResponsiveUtils.getDeviceSize(
              await contextAt(tester, const Size(393, 920))),
          DeviceSize.standard);
      expect(
          ResponsiveUtils.getDeviceSize(
              await contextAt(tester, const Size(393, 921))),
          DeviceSize.large);
    });

    testWidgets('only the baseline device reports as baseline', (tester) async {
      expect(ResponsiveUtils.isBaselineDevice(await contextAt(tester, iPhone16)),
          isTrue);
      expect(ResponsiveUtils.isBaselineDevice(await contextAt(tester, iPhoneSE)),
          isFalse);
      expect(
          ResponsiveUtils.isBaselineDevice(
              await contextAt(tester, iPhone16ProMax)),
          isFalse);
    });
  });

  group('card dimensions', () {
    testWidgets('battlefield and full cards both hold the 2:3 ratio',
        (tester) async {
      for (final size in [iPhoneSE, iPhone16, iPhone16ProMax]) {
        final context = await contextAt(tester, size);
        for (final dims in [
          ResponsiveUtils.getBattlefieldCardDimensions(context),
          ResponsiveUtils.getFullCardDimensions(context),
        ]) {
          expect(dims.isStandardRatio, isTrue,
              reason: 'ratio ${dims.aspectRatio} on $size is not 2:3');
        }
      }
    });

    testWidgets('cards grow with device category', (tester) async {
      final compact = ResponsiveUtils.getBattlefieldCardDimensions(
          await contextAt(tester, iPhoneSE));
      final large = ResponsiveUtils.getBattlefieldCardDimensions(
          await contextAt(tester, iPhone16ProMax));
      expect(large.width, greaterThan(compact.width));
    });

    testWidgets('full cards are larger than battlefield cards', (tester) async {
      final context = await contextAt(tester, iPhone16);
      expect(
        ResponsiveUtils.getFullCardDimensions(context).width,
        greaterThan(
            ResponsiveUtils.getBattlefieldCardDimensions(context).width),
      );
    });

    test('CardDimensions reports its own ratio honestly', () {
      expect(const CardDimensions(width: 2, height: 3).isStandardRatio, isTrue);
      expect(const CardDimensions(width: 3, height: 3).isStandardRatio, isFalse);
      expect(const CardDimensions(width: 2, height: 3).aspectRatio,
          closeTo(2 / 3, 0.0001));
    });
  });

  group('grid layout helpers return usable values', () {
    testWidgets('column counts, spacing and padding are all positive',
        (tester) async {
      for (final size in [iPhoneSE, iPhone16, iPhone16ProMax]) {
        final context = await contextAt(tester, size);
        expect(ResponsiveUtils.getDeckGridColumnCount(context), greaterThan(0));
        expect(
            ResponsiveUtils.getCollectionGridColumnCount(context),
            greaterThan(0));
        expect(ResponsiveUtils.getDeckGridAspectRatio(context), greaterThan(0));
        expect(ResponsiveUtils.getCollectionGridAspectRatio(context),
            greaterThan(0));
        expect(ResponsiveUtils.getDeckGridSpacing(context),
            greaterThanOrEqualTo(0));
        expect(ResponsiveUtils.getDeckGridPadding(context),
            greaterThanOrEqualTo(0));
        expect(ResponsiveUtils.getDeckAreaHeight(context), greaterThan(0));
        expect(ResponsiveUtils.getCollectionCardScale(context), greaterThan(0));
      }
    });

    testWidgets('the deck area never eats the whole screen', (tester) async {
      for (final size in [iPhoneSE, iPhone16, iPhone16ProMax]) {
        final context = await contextAt(tester, size);
        expect(ResponsiveUtils.getDeckAreaHeight(context),
            lessThan(size.height));
      }
    });
  });
}
