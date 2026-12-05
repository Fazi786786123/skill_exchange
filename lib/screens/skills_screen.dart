import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/app_state.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Programming',
    'Database',
    'Design',
    'Web',
  ];

  void _showEditProfileDialog(BuildContext context, AppState appState) {
    final nameController =
    TextEditingController(text: appState.currentUserName);
    final deptController =
    TextEditingController(text: appState.currentUserDepartment);
    final bioController = TextEditingController(text: appState.currentUserBio);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Student Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Your Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: deptController,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(labelText: 'Short Bio'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.updateProfile(
                name: nameController.text,
                department: deptController.text,
                bio: bioController.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddSkillDialog(BuildContext context, AppState appState) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedCategory = 'Programming';
    String selectedLevel = 'Beginner';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Offer a New Skill'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Skill Title (e.g. Python Basics)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ['Programming', 'Database', 'Design', 'Web']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedCategory = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedLevel,
                  decoration: const InputDecoration(labelText: 'Level'),
                  items: ['Beginner', 'Intermediate', 'Advanced']
                      .map((lvl) =>
                      DropdownMenuItem(value: lvl, child: Text(lvl)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedLevel = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Short Description',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                appState.addSkill(
                  title: titleController.text,
                  category: selectedCategory,
                  level: selectedLevel,
                  description: descController.text.trim().isEmpty
                      ? 'Peer learning session offered by ${appState.currentUserName}.'
                      : descController.text,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Add Skill'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final filteredSkills =
    appState.searchSkills(_searchQuery, _selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Skill Exchange'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.person),
            onPressed: () => _showEditProfileDialog(context, appState),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSkillDialog(context, appState),
        icon: const Icon(Icons.add),
        label: const Text('Add Skill'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.school)),
                title: Text(
                  appState.currentUserName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${appState.currentUserDepartment}\n${appState.currentUserBio}',
                ),
                isThreeLine: true,
                trailing: TextButton(
                  onPressed: () => _showEditProfileDialog(context, appState),
                  child: const Text('Edit'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                hintText: 'Search skills or provider name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filteredSkills.isEmpty
                  ? const Center(child: Text('No matching skills found.'))
                  : ListView.builder(
                itemCount: filteredSkills.length,
                itemBuilder: (context, index) {
                  final StudentSkill skill = filteredSkills[index];
                  final isOwnSkill =
                      skill.providerName == appState.currentUserName;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  skill.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(skill.level),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          Text(
                            '${skill.category} • Offered by ${skill.providerName}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(skill.description),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: isOwnSkill
                                ? const Chip(label: Text('Your Skill'))
                                : ElevatedButton(
                              onPressed: () {
                                appState.sendRequest(skill);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Request sent for ${skill.title}',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Request to Learn'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}