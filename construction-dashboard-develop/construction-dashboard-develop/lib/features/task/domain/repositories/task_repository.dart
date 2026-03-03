import '../entities/task.dart';
import '../entities/task_control.dart';

abstract class TaskRepository {
  // Task methods
  Future<List<Task>> getTasks();
  Future<Task?> getTask(int id);
  Future<Task?> createTask(Task task);
  Future<bool> updateTask(Task task);
  Future<bool> deleteTask(int id);
  
  // Task Control methods
  Future<List<TaskControl>> getTaskControls();
  Future<TaskControl?> getTaskControl(int id);
  Future<TaskControl?> createTaskControl(TaskControl taskControl);
  Future<bool> updateTaskControl(TaskControl taskControl);
  Future<bool> deleteTaskControl(int id);
}
