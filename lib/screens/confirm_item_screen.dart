import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/item_service.dart';
import '../theme/app_theme.dart';

class ConfirmItemScreen extends StatefulWidget {
  final Map<String, dynamic> extractedData;

  const ConfirmItemScreen({super.key, required this.extractedData});

  @override
  State<ConfirmItemScreen> createState() => _ConfirmItemScreenState();
}

class _ConfirmItemScreenState extends State<ConfirmItemScreen> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _selectedDate;
  List<dynamic> _candidates = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _parseCandidates();
  }

  void _parseCandidates() {
    final candidates = widget.extractedData['candidates'] as List? ?? [];
    setState(() {
      _candidates = candidates;

      if (candidates.isNotEmpty) {
        final best = candidates[0];
        try {
          _selectedDate = DateTime.parse(best['dateISO']);
        } catch (e) {
          // ignore
        }
      } else {
        _selectedDate = DateTime.now().add(const Duration(days: 365));
      }

      _titleController.text = "New Item";
      _categoryController.text = "General";
      _notesController.text = widget.extractedData['textSnippet'] ?? '';
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveItem() async {
    if (_titleController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Title and Expiry Date are required'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final service = Provider.of<ItemService>(context, listen: false);
    final success = await service.createItem({
      'title': _titleController.text,
      'category': _categoryController.text,
      'expiryDate': _selectedDate!.toIso8601String(),
      'notes': _notesController.text,
      'extractedTextSnippet': widget.extractedData['textSnippet'],
    });

    if (mounted) {
      setState(() => _isLoading = false);
    }

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item saved successfully!')));
      Navigator.of(context).pop();
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save item'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Candidates Scroller
              if (_candidates.isNotEmpty) ...[
                Text(
                  'Detected Dates',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _candidates.length,
                    itemBuilder: (context, index) {
                      final cand = _candidates[index];
                      final dateStr = cand['dateISO'];
                      final date = DateTime.tryParse(dateStr);
                      final label = cand['label'] ?? 'Date';
                      final isSelected = _selectedDate == date;

                      return GestureDetector(
                        onTap: () {
                          if (date != null) {
                            setState(() => _selectedDate = date);
                          }
                        },
                        child: Container(
                          width: 140,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primary
                                  : Colors.grey.withValues(alpha: 0.2),
                            ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: AppTheme.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                label,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                date != null
                                    ? DateFormat('MMM dd').format(date)
                                    : dateStr,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // Form
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Item Title',
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                  hintText: 'e.g., Food, Medicine, Warranty',
                ),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Expiry Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('EEE, MMM dd, yyyy').format(_selectedDate!)
                        : 'Select Date',
                    style: TextStyle(
                      color: _selectedDate != null
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveItem,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('SAVE ITEM'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
