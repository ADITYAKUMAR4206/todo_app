import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/todo_model.dart';
import '../models/user_model.dart';
import 'package:intl/intl.dart';

class AddTodoPage extends StatefulWidget {
  const AddTodoPage({Key? key}) : super(key: key);

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController titleController = TextEditingController();
  DateTime? selectedDate;
  bool isDone = false;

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

    final currentUser = await DBHelper.getLoggedInUser();
    if (currentUser == null) return;

    Todo todo = Todo(
      title: titleController.text.trim(),
      isDone: isDone,
      dueDate: selectedDate,
      userId: currentUser.id,
    );

    await DBHelper().insertTodo(todo, currentUser.id!);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Todo'),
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
          ],
        ),
      ),
    );
  }
}
