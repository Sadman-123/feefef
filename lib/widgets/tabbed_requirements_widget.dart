import 'package:flutter/material.dart';

class TabbedRequirementsWidget extends StatefulWidget {
  final Map<String, List<String>> categorizedRequirements;
  final Function(Map<String, List<String>>) onRequirementsChanged;

  const TabbedRequirementsWidget({
    super.key,
    required this.categorizedRequirements,
    required this.onRequirementsChanged,
  });

  @override
  State<TabbedRequirementsWidget> createState() => _TabbedRequirementsWidgetState();
}

class _TabbedRequirementsWidgetState extends State<TabbedRequirementsWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, TextEditingController> _requirementControllers = {};
  
  // Define the requirement categories
  final List<String> _categories = [
    'Job Holder',
    'Business Person',
    'Student',
    'Other Documents',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _initializeControllers();
  }

  void _initializeControllers() {
    for (String category in _categories) {
      _requirementControllers[category] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var controller in _requirementControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addRequirement(String category) {
    final controller = _requirementControllers[category]!;
    final requirement = controller.text.trim();
    
    if (requirement.isNotEmpty) {
      setState(() {
        final currentRequirements = List<String>.from(
          widget.categorizedRequirements[category] ?? []
        );
        currentRequirements.add(requirement);
        
        final updatedRequirements = Map<String, List<String>>.from(
          widget.categorizedRequirements
        );
        updatedRequirements[category] = currentRequirements;
        
        widget.onRequirementsChanged(updatedRequirements);
        controller.clear();
      });
    }
  }

  void _removeRequirement(String category, int index) {
    setState(() {
      final currentRequirements = List<String>.from(
        widget.categorizedRequirements[category] ?? []
      );
      currentRequirements.removeAt(index);
      
      final updatedRequirements = Map<String, List<String>>.from(
        widget.categorizedRequirements
      );
      updatedRequirements[category] = currentRequirements;
      
      widget.onRequirementsChanged(updatedRequirements);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab Bar
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicator: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey[600],
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            tabs: _categories.map((category) => Tab(text: category)).toList(),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Tab Content
        SizedBox(
          height: 400,
          child: TabBarView(
            controller: _tabController,
            children: _categories.map((category) {
              return _buildCategoryContent(category);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryContent(String category) {
    final requirements = widget.categorizedRequirements[category] ?? [];
    final controller = _requirementControllers[category]!;
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add requirement input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: 'Add ${category.toLowerCase()} requirement',
                    hintText: 'e.g., Employment certificate',
                    prefixIcon: const Icon(Icons.add),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.orange, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withValues(alpha: 0.05),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _addRequirement(category),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          
          if (requirements.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            ...requirements.asMap().entries.map((entry) {
              int index = entry.key;
              String requirement = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.orange[700],
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        requirement,
                        style: TextStyle(
                          color: Colors.grey[800],
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeRequirement(category, index),
                      icon: const Icon(Icons.remove_circle_outline, size: 18),
                      color: Colors.red,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            }).toList(),
          ] else ...[
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.list_alt_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No ${category.toLowerCase()} requirements added yet',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add requirements specific to $category',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
