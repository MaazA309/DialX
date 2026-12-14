import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/contact_repository.dart';
import '../theme/app_theme.dart';

/// Opens the add/edit form. Pass [existing] to edit a contact.
Future<void> showContactForm(
  BuildContext context,
  ContactRepository repo, {
  Contact? existing,
  String? initialNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ContactForm(
      repo: repo,
      existing: existing,
      initialNumber: initialNumber,
    ),
  );
}

class _ContactForm extends StatefulWidget {
  final ContactRepository repo;
  final Contact? existing;
  final String? initialNumber;

  const _ContactForm({
    required this.repo,
    this.existing,
    this.initialNumber,
  });

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  late final TextEditingController _name;
  late final TextEditingController _number;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _number = TextEditingController(
      text: widget.existing?.number ?? widget.initialNumber ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  void _save() {
    final error = _isEdit
        ? widget.repo.updateContact(widget.existing!, _name.text, _number.text)
        : widget.repo.addContact(_name.text, _number.text);

    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + keyboard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEdit ? 'Edit contact' : 'New contact',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _number,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              child: Text(_isEdit ? 'Save changes' : 'Save contact'),
            ),
          ),
        ],
      ),
    );
  }
}