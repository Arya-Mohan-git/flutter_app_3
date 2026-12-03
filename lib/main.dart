import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SimpleTasksApp());
}

/// Root widget for the Simple Tasks Flutter application.
class SimpleTasksApp extends StatelessWidget {
  const SimpleTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Tasks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TaskListPage(),
    );
  }
}

/// Data model representing a single checklist item.
class _TaskItem {
  _TaskItem({required this.id, required this.title});

  final int id;
  final String title;
  bool isDone = false;
}

/// Main screen displaying the task input bar and checklist.
class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final TextEditingController _controller = TextEditingController();
  final List<_TaskItem> _tasks = [];
  int _nextId = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _tasks.insert(0, _TaskItem(id: _nextId++, title: text));
      _controller.clear();
    });
  }

  void _toggleTask(int id) {
    setState(() {
      final task = _tasks.firstWhere((item) => item.id == id);
      task.isDone = !task.isDone;
    });
  }

  void _deleteTask(int id) {
    setState(() {
      _tasks.removeWhere((item) => item.id == id);
    });
  }

  void _clearCompleted() {
    setState(() {
      _tasks.removeWhere((item) => item.isDone);
    });
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _tasks.where((item) => item.isDone).length;
    final remainingCount = _tasks.length - completedCount;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Tasks'),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          if (completedCount > 0)
            TextButton(
              onPressed: _clearCompleted,
              child: const Text('Clear done'),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInputRow(),
                const SizedBox(height: 12),
                if (_tasks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '$remainingCount remaining · $completedCount done',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                Expanded(
                  child: _tasks.isEmpty
                      ? _buildEmptyState(context)
                      : _buildTaskList(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addTask(),
            decoration: const InputDecoration(
              hintText: 'Add a new task...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _addTask,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 56,
            color: colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Add a task above to get started.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView.separated(
      itemCount: _tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: Checkbox(
              value: task.isDone,
              onChanged: (_) => _toggleTask(task.id),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isDone ? TextDecoration.lineThrough : null,
                color: task.isDone ? colorScheme.onSurfaceVariant : null,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete task',
              onPressed: () => _deleteTask(task.id),
            ),
            onTap: () => _toggleTask(task.id),
          ),
        );
      },
    );
  }
}
