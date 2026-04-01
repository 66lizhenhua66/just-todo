import 'package:just_todo/data/repositories/task_repository.dart';
import 'package:just_todo/domain/entities/task.dart';
import 'package:just_todo/domain/entities/repeat_rule.dart';

class RepeatTaskService {
  final TaskRepository _taskRepo;

  RepeatTaskService(this._taskRepo);

  Future<void> handleCompletedTask(Task task) async {
    if (task.repeatRule == null) return;
    final nextDate =
        task.repeatRule!.nextDate(task.dueDate ?? DateTime.now());

    // 检查是否超过结束日期
    if (task.repeatRule!.hasEndDate &&
        nextDate.isAfter(task.repeatRule!.endDate!)) return;

    // 创建新的重复任务
    await _taskRepo.createTask(listId: task.listId, title: task.title);
    // 后续补充完整属性复制
  }
}
