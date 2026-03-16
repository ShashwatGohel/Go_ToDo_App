import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/assignment.dart';
import '../providers/assignment_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AssignmentProvider>(context);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Go ToDo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Show search bar
            },
          ),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationRail(
              extended: true,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.assignment),
                  label: Text('Tasks'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_today),
                  label: Text('Calendar'),
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (value) {},
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  const _FilterBar(),
                  Expanded(
                    child: provider.assignments.isEmpty
                        ? const _EmptyState()
                        : ListView.builder(
                            itemCount: provider.assignments.length,
                            itemBuilder: (context, index) {
                              return _AssignmentCard(assignment: provider.assignments[index]);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: !isDesktop
          ? BottomNavigationBar(
              currentIndex: 0,
              onTap: (value) {},
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
              ],
            )
          : null,
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddAssignmentDialog(),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChip(
              label: const Text('All'),
              selected: true,
              onSelected: (val) {},
            ),
            const SizedBox(width: 8),
            // Dynamic subjects would go here
            FilterChip(
              label: const Text('High Priority'),
              onSelected: (val) {},
            ),
          ],
        ),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  const _AssignmentCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AssignmentProvider>(context, listen: false);
    final priorityColor = AppTheme.getPriorityColor(assignment.priority);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: priorityColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          assignment.title,
          style: TextStyle(
            decoration: assignment.isCompleted ? TextDecoration.lineThrough : null,
            color: assignment.isCompleted ? Colors.grey : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('${assignment.subject} • ${DateFormat('MMM d').format(assignment.dueDate)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                assignment.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: assignment.isCompleted ? Colors.greenAccent : Colors.grey,
              ),
              onPressed: () => provider.toggleCompletion(assignment),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => provider.deleteAssignment(assignment),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.assignment_turned_in, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('No assignments yet!', style: TextStyle(fontSize: 18, color: Colors.grey)),
          Text('Tap + to add one', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _AddAssignmentDialog extends StatefulWidget {
  const _AddAssignmentDialog();

  @override
  State<_AddAssignmentDialog> createState() => _AddAssignmentDialogState();
}

class _AddAssignmentDialogState extends State<_AddAssignmentDialog> {
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _priority = 'Medium';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Assignment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: _subjectController, decoration: const InputDecoration(labelText: 'Subject')),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            DropdownButton<String>(
              value: _priority,
              isExpanded: true,
              items: ['High', 'Medium', 'Low'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (val) => setState(() => _priority = val!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty) {
              final provider = Provider.of<AssignmentProvider>(context, listen: false);
              provider.addAssignment(Assignment(
                title: _titleController.text,
                subject: _subjectController.text,
                dueDate: _selectedDate,
                priority: _priority,
              ));
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
