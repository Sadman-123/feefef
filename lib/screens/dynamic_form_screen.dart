import 'package:flutter/material.dart';
import '../models/form_field_model.dart';
import '../services/json_schema_parser.dart';
import '../widgets/dynamic_form_widget.dart';

class DynamicFormScreen extends StatefulWidget {
  final String schemaName;
  final Map<String, dynamic>? initialData;
  final bool isEditMode;

  const DynamicFormScreen({
    super.key,
    required this.schemaName,
    this.initialData,
    this.isEditMode = false,
  });

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  FormSchema? _schema;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSchema();
  }

  Future<void> _loadSchema() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final schema = await JsonSchemaParser.parseSchemaFromFile('${widget.schemaName}.json');
      
      setState(() {
        _schema = schema;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.isEditMode 
            ? 'Edit ${_getDisplayName(widget.schemaName)}'
            : 'Add ${_getDisplayName(widget.schemaName)}',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[800],
        centerTitle: true,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading schema',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSchema,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_schema == null) {
      return const Center(
        child: Text('No schema found'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Form Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.edit_note,
                    size: 32,
                    color: Colors.blue[600],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _getDisplayName(widget.schemaName),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fill in the details below to ${widget.isEditMode ? 'update' : 'create'} this content',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Form Content
          DynamicFormWidget(
            fields: _schema!.fields,
            initialData: widget.initialData,
            collectionName: widget.schemaName,
            onFormChanged: (data) {
              // Form data changed - could be used for auto-save functionality
            },
            onFormSubmitted: _handleFormSubmission,
          ),
        ],
      ),
    );
  }

  String _getDisplayName(String schemaName) {
    // Convert schema name to display name
    return schemaName
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  void _handleFormSubmission(Map<String, dynamic> data) {
    // Here you would typically save the data to your backend
    // For now, we'll just show a success message
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(
          widget.isEditMode
              ? '${_getDisplayName(widget.schemaName)} updated successfully!'
              : '${_getDisplayName(widget.schemaName)} created successfully!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to previous screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );

    // Print the form data for debugging
    print('Form submitted with data: $data');
  }
}

class SchemaSelectionScreen extends StatelessWidget {
  const SchemaSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final availableSchemas = JsonSchemaParser.getAvailableSchemas();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Content Type'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: availableSchemas.length,
        itemBuilder: (context, index) {
          final schemaName = availableSchemas[index].replaceAll('.json', '');
          final displayName = _getDisplayName(schemaName);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              title: Text(displayName),
              subtitle: Text('Manage $displayName content'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DynamicFormScreen(
                      schemaName: schemaName,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _getDisplayName(String schemaName) {
    return schemaName
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
