import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/reply/reply.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/topic/topic.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Topics');

/// Page for creating a new forum topic (Issue #62).
class TopicCreatePage extends StatefulWidget {
  const TopicCreatePage({super.key});

  @override
  State<TopicCreatePage> createState() => _TopicCreatePageState();
}

class _TopicCreatePageState extends State<TopicCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  TopicCategory _category = TopicCategory.general;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final client = context.read<Client>();

    setState(() => _submitting = true);
    try {
      final state = await client.topics.useCreate().mutate((
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        categoryId: _category.id,
      ));
      if (!mounted) return;
      if (state.isError || state.data == null) {
        _logger.warn(
          'Topic creation failed',
          {'category': _category.id},
          state.error,
          switch (state) {
            MutationError(:final stackTrace) => stackTrace,
            _ => null,
          },
        );
        messenger.showSnackBar(SnackBar(content: Text(l10n.topicCreateFailed)));
        setState(() => _submitting = false);
        return;
      }
      final Topic created = state.data!;
      messenger.showSnackBar(
        SnackBar(
          duration: shortSnackBarDuration,
          content: Text(l10n.topicCreateSuccess),
        ),
      );
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => TopicRepliesPage(topic: created)),
      );
    } on Object catch (e, s) {
      if (!mounted) return;
      _logger.warn('Topic creation failed', {'category': _category.id}, e, s);
      messenger.showSnackBar(SnackBar(content: Text(l10n.topicCreateFailed)));
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: DefaultAppBar(
        title: Text(l10n.topicCreateTitle),
        actions: [
          IconButton(
            icon: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            tooltip: l10n.topicCreateTitle,
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              enabled: !_submitting,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.topicCreateFieldTitle,
                border: const OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.topicCreateTitleRequired
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TopicCategory>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: l10n.topicCreateFieldCategory,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final category in TopicCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(
                      TopicParams.categoryFilter.nameMapper?.call(category) ??
                          category.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) setState(() => _category = value);
                    },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              enabled: !_submitting,
              minLines: 8,
              maxLines: 16,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                labelText: l10n.topicCreateFieldBody,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                helperText: 'DText',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.topicCreateBodyRequired
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
