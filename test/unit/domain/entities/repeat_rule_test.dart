import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/entities/repeat_rule.dart';

void main() {
  test('每日重复 nextDate 正确', () {
    final rule = RepeatRule(type: RepeatType.daily, interval: 1);
    final current = DateTime(2026, 1, 15);
    expect(rule.nextDate(current), DateTime(2026, 1, 16));
  });

  test('每周重复 nextDate 正确', () {
    final rule = RepeatRule(type: RepeatType.weekly, interval: 2);
    final current = DateTime(2026, 1, 6);
    expect(rule.nextDate(current), DateTime(2026, 1, 20));
  });

  test('JSON 序列化/反序列化往返', () {
    final rule = RepeatRule(
      type: RepeatType.monthly,
      interval: 3,
      endDate: DateTime(2026, 12, 31),
    );
    final json = rule.toJson();
    final restored = RepeatRule.fromJson(json);
    expect(restored.type, RepeatType.monthly);
    expect(restored.interval, 3);
    expect(restored.endDate, DateTime(2026, 12, 31));
  });
}
