import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/todo_model.dart';
import '../models/user_model.dart';
import 'add_todo_page.dart';
import 'edit_todo_page.dart';
import '../widgets/todo_item.dart';
import 'package:todo_app/auth/login_page.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:todo_app/auth/signup_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

enum Filter { all, completed, pending }

class _HomePageState extends State<HomePage> {
  List<Todo> todos = [];
  List<Todo> filteredTodos = [];
  Filter currentFilter = Filter.all;
  TextEditingController searchController = TextEditingController();
  User? loggedInUser;

  void fetchTodos() async {
    // 1️⃣ Get current logged-in user
    final currentUser = await DBHelper.getLoggedInUser();
    if (currentUser == null) return; // user not logged-in

    // 2️⃣ Fetch todos for current user
    final data = await DBHelper().getTodos(currentUser.id!);
    setState(() {
      todos = data;
      applyFilters();
    });
  }

  void fetchUser() async {
    final user = await DBHelper.getLoggedInUser();
    setState(() {
      loggedInUser = user;
    });
  }

  void applyFilters() {
    List<Todo> temp = todos;

    if (currentFilter == Filter.completed) {
      temp = temp.where((t) => t.isDone).toList();
    } else if (currentFilter == Filter.pending) {
      temp = temp.where((t) => !t.isDone).toList();
    }

    if (searchController.text.isNotEmpty) {
      temp = temp
          .where(
            (t) => t.title.toLowerCase().contains(
              searchController.text.toLowerCase(),
            ),
          )
          .toList();
    }

    filteredTodos = temp;
  }

  @override
  void initState() {
    super.initState();
    fetchTodos();
    fetchUser(); // fetch logged-in user
    searchController.addListener(() {
      setState(() {
        applyFilters();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todo List'),
        automaticallyImplyLeading: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: TextButton(onPressed: (){},child:Text(loggedInUser?.name ?? 'User',) ,),
              accountEmail: Text(loggedInUser?.email ?? ''),
              currentAccountPicture: GestureDetector(
                onTap: () async {
                  // Show modal bottom sheet with options
                  showModalBottomSheet(
                    context: context,
                    builder: (context) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.photo),
                            title: const Text("Change Profile Picture"),
                            onTap: () async {
                              final picker = ImagePicker();
                              final XFile? image = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (image != null) {
                                final db = await DBHelper().database;
                                await db.update(
                                  'users',
                                  {'profilePic': image.path},
                                  where: 'id = ?',
                                  whereArgs: [loggedInUser!.id],
                                );
                                fetchUser();
                              }
                              Navigator.pop(context);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.delete),
                            title: const Text("Remove Profile Picture"),
                            onTap: () async {
                              final db = await DBHelper().database;
                              await db.update(
                                'users',
                                {'profilePic': null},
                                where: 'id = ?',
                                whereArgs: [loggedInUser!.id],
                              );
                              fetchUser();
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: loggedInUser?.profilePic != null
                      ? FileImage(File(loggedInUser!.profilePic!))
                      : null,
                  child: loggedInUser?.profilePic == null
                      ? Text(
                          (loggedInUser?.name.isNotEmpty ?? false)
                              ? loggedInUser!.name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.indigo,
                          ),
                        )
                      : null,
                ),
              ),
              decoration: const BoxDecoration(color: Colors.indigo),
            ),
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text("Add User"),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignupPage()),
                );
                fetchUser();
                fetchTodos();
              },
            ),
            ListTile(
              leading: Icon(Icons.switch_account),
              title: Text("Switch User"),
              onTap: () async {
                final db = await DBHelper().database;
                final allUsers = await db.query('users');
                if (allUsers.length == 0)
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => SignupPage()),
                    (Route<dynamic> route) =>
                        false, // sab previous pages remove
                  );
                showModalBottomSheet(
                  context: context,
                  builder: (_) {
                    return ListView(
                      children: allUsers.map((u) {
                        return Card(
                          child: ListTile(
                            title: Text(u['name'].toString()),
                            subtitle: Text(u['email'].toString()),
                            trailing: IconButton(
                              onPressed: () async {
                                await DBHelper().deleteUser(
                                  u['email'] as String,
                                );
                                Navigator.pop(context);
                              },
                              icon: Icon(Icons.delete, color: Colors.red),
                            ),
                            onTap: () async {
                              await DBHelper.switchUser(u['id'] as int);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => HomePage()),
                              );
                              fetchUser(); // update Drawer info
                              fetchTodos(); // reload todos for new user
                            },
                          ),
                        );
                      }).toList(),
                    );
                  },
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () async {
                await DBHelper.logoutUser();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search todos...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Filter buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilterButton(
                  text: 'All',
                  selected: currentFilter == Filter.all,
                  onTap: () {
                    setState(() {
                      currentFilter = Filter.all;
                      applyFilters();
                    });
                  },
                ),
                FilterButton(
                  text: 'Completed',
                  selected: currentFilter == Filter.completed,
                  onTap: () {
                    setState(() {
                      currentFilter = Filter.completed;
                      applyFilters();
                    });
                  },
                ),
                FilterButton(
                  text: 'Pending',
                  selected: currentFilter == Filter.pending,
                  onTap: () {
                    setState(() {
                      currentFilter = Filter.pending;
                      applyFilters();
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Todo list
          Expanded(
            child: filteredTodos.isEmpty
                ? const Center(
                    child: Text(
                      'No todos found!',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = filteredTodos[index];
                      return Dismissible(
                        key: Key(todo.id.toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          color: Colors.redAccent,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) async {
                          await DBHelper().deleteTodo(todo.id!);
                          fetchTodos();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Deleted "${todo.title}"')),
                          );
                        },
                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditTodoPage(todo: todo),
                              ),
                            );
                            fetchTodos();
                          },
                          child: TodoItem(
                            todo: todo,
                            onChanged: (val) {
                              todo.isDone = val;
                              DBHelper().updateTodo(todo);
                              fetchTodos();
                            },
                            onDelete: () {
                              DBHelper().deleteTodo(todo.id!);
                              fetchTodos();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTodoPage()),
          );
          fetchTodos();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Filter button widget
class FilterButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const FilterButton({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? Colors.deepPurple : Colors.grey[300],
        foregroundColor: selected ? Colors.white : Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text),
    );
  }
}
