import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';

void main() {
  group('ShellViewModel', () {
    test('starts on Home, with only Home opened', () {
      final vm = ShellViewModel();
      expect(vm.currentTab, ShellTab.home);
      expect(vm.currentIndex, 0);
      expect(vm.isOpened(ShellTab.home), isTrue);
      for (final tab in ShellTab.values.skip(1)) {
        expect(vm.isOpened(tab), isFalse);
      }
    });

    test('switchTo changes tab, opens it and notifies', () {
      final vm = ShellViewModel();
      var notified = 0;
      vm.addListener(() => notified++);

      vm.switchTo(ShellTab.maps);

      expect(vm.currentTab, ShellTab.maps);
      expect(vm.currentIndex, ShellTab.maps.index);
      expect(vm.isOpened(ShellTab.maps), isTrue);
      expect(notified, 1);
    });

    test('switchTo the current tab does nothing', () {
      final vm = ShellViewModel();
      var notified = 0;
      vm.addListener(() => notified++);

      vm.switchTo(ShellTab.home);

      expect(notified, 0);
    });

    test('opened tabs stay opened', () {
      final vm = ShellViewModel()
        ..switchTo(ShellTab.explore)
        ..switchTo(ShellTab.home);
      expect(vm.isOpened(ShellTab.explore), isTrue);
    });

    group('backAction', () {
      test('pops the tab when it has a page above its root', () {
        final vm = ShellViewModel()..switchTo(ShellTab.ebook);
        expect(vm.backAction(tabCanPop: true), ShellBackAction.popTab);
      });

      test('goes Home from another tab root', () {
        final vm = ShellViewModel()..switchTo(ShellTab.passport);
        expect(vm.backAction(tabCanPop: false), ShellBackAction.goHome);
      });

      test('exits from Home root', () {
        expect(
          ShellViewModel().backAction(tabCanPop: false),
          ShellBackAction.exitApp,
        );
      });
    });
  });

  test('tab order and route names match the design', () {
    expect(ShellTab.values.map((t) => t.label),
        ['Home', 'Explore', 'Maps', 'E-Book', 'Passport']);
    expect(ShellTab.maps.routeName, '/maps');
  });
}
