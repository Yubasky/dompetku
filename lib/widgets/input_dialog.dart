import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog satu input teks. Mengembalikan teks (sudah di-trim) atau null jika batal.
Future<String?> showInputDialog(
  BuildContext context, {
  required String title,
  required String label,
  String initialValue = '',
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  String? prefixText,
  String? Function(String?)? validator,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _InputDialog(
      title: title,
      label: label,
      initialValue: initialValue,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      prefixText: prefixText,
      validator: validator,
    ),
  );
}

class _InputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String initialValue;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final String? Function(String?)? validator;

  const _InputDialog({
    required this.title,
    required this.label,
    required this.initialValue,
    required this.keyboardType,
    required this.inputFormatters,
    required this.prefixText,
    required this.validator,
  });

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          validator: widget.validator,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixText: widget.prefixText,
          ),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

