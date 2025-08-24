import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/todo_model.dart';
import 'package:intl/intl.dart';

class EditTodoPage extends StatefulWidget {
  final Todo todo;
  const EditTodoPage({Key? key, required this.todo}) : super(key: key);

  @override
  State<EditTodoPage> createState() => _EditTodoPageState();
}

class _EditTodoPageState extends State<EditTodoPage> {
  late TextEditingController titleController;
  DateTime? selectedDate;
  bool isDone = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.todo.title);
    selectedDate = widget.todo.dueDate;
    isDone = widget.todo.isDone;
  }

  Future<void> pickDueDate() async {
    DateTime now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: now.subtract(Duration(days: 365)),
      lastDate: now.add(Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void saveTodo() async {
    if (titleController.text.isEmpty) return;

    widget.todo.title = titleController.text.trim();
    widget.todo.isDone = isDone;
    widget.todo.dueDate = selectedDate;

    await DBHelper().updateTodo(widget.todo);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Todo'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: saveTodo,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: titleController,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Text(
                  selectedDate != null
                      ? 'Due: ${DateFormat('yyyy-MM-dd').format(selectedDate!)}'
                      : 'No due date',
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: pickDueDate,
                  child: Text('Select Date'),
                ),
              ],
            ),
            SizedBox(height: 16),
            CheckboxListTile(
              title: Text('Completed'),
              value: isDone,
              onChanged: (val) {
                setState(() {
                  isDone = val ?? false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
