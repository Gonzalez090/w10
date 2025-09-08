import 'package:flutter/material.dart';
import 'package:w10/database/tasks_database.dart';
import 'package:w10/models/task.dart';

final _formKey = GlobalKey<FormState>();

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _albumController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _artistController = TextEditingController();
    _albumController = TextEditingController();

    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _artistController.text = widget.task!.artist;
      _albumController.text = widget.task!.album;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _albumController.dispose(); // ✅ แก้ให้ dispose ด้วย
    super.dispose();
  }

  Future<void> addTask() async {
    final task = Task(
      title: _titleController.text,
      artist: _artistController.text,
      album: _albumController.text,
    );

    await TasksDatabase.instance.createTask(task);
  }

  Future<void> updateTask() async {
    final task = widget.task!.copy(
      title: _titleController.text,
      artist: _artistController.text,
      album: _albumController.text,
    );

    await TasksDatabase.instance.updateTask(task);
  }

  Future<void> addUpdateTask() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final isUpdating = widget.task != null;

      if (isUpdating) {
        await updateTask();
      } else {
        await addTask();
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Song' : 'Add Song'),
        actions: [
          if (isEditing)
            IconButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Confirm Delete'),
                    content: const Text(
                      'Are you sure you want to delete this song?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await TasksDatabase.instance.deleteTask(widget.task!.id!);
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please provide a title'
                    : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _artistController,
                maxLines: 1, // ✅ ปรับเป็นบรรทัดเดียว
                decoration: const InputDecoration(labelText: 'Artist'),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please provide an artist'
                    : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _albumController,
                maxLines: 1, // ✅ ปรับเป็นบรรทัดเดียว
                decoration: const InputDecoration(labelText: 'Album'),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please provide an album'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: addUpdateTask,
                child: Text(isEditing ? 'Update Song' : 'Add Song'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
