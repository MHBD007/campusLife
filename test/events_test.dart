import 'package:campuslife/data/models.dart';
import 'package:campuslife/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('save adds, then replaces by id', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(eventsProvider.notifier);
    final count = container.read(eventsProvider).length;
    final id = controller.nextId;

    CampusEvent event(String title) =>
        CampusEvent(id: id, title: title, date: DateTime(2030), location: 'x');
    controller.save(event('a'));
    controller.save(event('b'));

    expect(container.read(eventsProvider), hasLength(count + 1));
    expect(container.read(eventsProvider).last.title, 'b');
    controller.remove(id);
    expect(container.read(eventsProvider), hasLength(count));
  });
}
