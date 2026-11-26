import 'package:flutter/material.dart';

import '../contracts/review.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.view, required this.commands});

  final ReviewView view;
  final ReviewCommands commands;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

enum _FindingFilter { all, none, expired, outsideRole, both }

class _ReviewScreenState extends State<ReviewScreen> {
  final _comment = TextEditingController();
  String? _selectedId;
  ReviewStatus? _status;
  _FindingFilter _findings = _FindingFilter.all;
  Verdict? _verdict;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool _matches(ReviewRow row) {
    if (_status != null && row.status != _status) return false;
    final expired = row.findings.contains(FindingCode.expired);
    final outsideRole = row.findings.contains(FindingCode.outsideRole);
    return switch (_findings) {
      _FindingFilter.all => true,
      _FindingFilter.none => row.findings.isEmpty,
      _FindingFilter.expired => expired,
      _FindingFilter.outsideRole => outsideRole,
      _FindingFilter.both => expired && outsideRole,
    };
  }

  void _clearDraft() {
    _comment.clear();
    _verdict = null;
  }

  Future<void> _run(
    Future<void> Function() command,
    String failure, {
    VoidCallback? onSuccess,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await command();
      if (mounted) setState(() => onSuccess?.call());
    } catch (error) {
      if (mounted) setState(() => _error = '$failure. $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmReset() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset review?'),
        content: const Text('This removes all saved decisions and history.'),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset review'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(
      widget.commands.reset,
      'Could not reset the review',
      onSuccess: () {
        _status = null;
        _findings = _FindingFilter.all;
        _selectedId = null;
        _clearDraft();
      },
    );
  }

  void _showReport() {
    final summary = widget.view.summary;
    final total = summary.pending + summary.approved + summary.rejected;
    final completed = summary.approved + summary.rejected;
    final percentage = total == 0 ? 0 : (100 * completed / total).round();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review report'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pending: ${summary.pending}'),
            Text('Approved: ${summary.approved}'),
            Text('Rejected: ${summary.rejected}'),
            Text('Completed: $completed of $total ($percentage%)'),
            const Divider(),
            for (final row in widget.view.rows)
              Text(
                '${row.employee.name} · ${row.assignment.resource} · '
                '${row.assignment.right} · ${_statusLabel(row.status)}',
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _run(widget.commands.downloadCsv, 'Could not download CSV');
            },
            icon: const Icon(Icons.download),
            label: const Text('Download CSV'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final selected = _selectedId == null
        ? view.rows.firstOrNull
        : view.rows
              .where((row) => row.assignment.id == _selectedId)
              .firstOrNull;
    final visibleRows = view.rows.where(_matches);
    return Scaffold(
      appBar: AppBar(title: const Text('Access Review')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              children: [
                if (_busy)
                  const LinearProgressIndicator(semanticsLabel: 'Working'),
                if (_error case final error?)
                  Material(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Semantics(liveRegion: true, child: Text(error)),
                      trailing: IconButton(
                        tooltip: 'Dismiss error',
                        onPressed: () => setState(() => _error = null),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('Review date: ${view.reviewDate}'),
                      Text('Reviewer: ${view.reviewer}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('report'),
                            onPressed: _busy ? null : _showReport,
                            icon: const Icon(Icons.summarize_outlined),
                            label: const Text('Report'),
                          ),
                          TextButton(
                            key: const Key('reset'),
                            onPressed: _busy ? null : _confirmReset,
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final queue = _queue(visibleRows, selected);
                          final details = selected == null
                              ? const Text('Select an assignment to review.')
                              : _details(selected);
                          if (constraints.maxWidth < 720) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                queue,
                                const SizedBox(height: 16),
                                details,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: queue),
                              const SizedBox(width: 24),
                              Expanded(flex: 2, child: details),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _queue(Iterable<ReviewRow> rows, ReviewRow? selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading('Assignment queue'),
        const SizedBox(height: 12),
        InputDecorator(
          decoration: const InputDecoration(labelText: 'Status'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ReviewStatus?>(
              value: _status,
              isExpanded: true,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All statuses'),
                ),
                for (final status in ReviewStatus.values)
                  DropdownMenuItem(
                    value: status,
                    child: Text(_statusLabel(status)),
                  ),
              ],
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _status = value),
            ),
          ),
        ),
        const SizedBox(height: 12),
        InputDecorator(
          decoration: const InputDecoration(labelText: 'Findings'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<_FindingFilter>(
              value: _findings,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: _FindingFilter.all,
                  child: Text('All findings'),
                ),
                DropdownMenuItem(
                  value: _FindingFilter.none,
                  child: Text('No findings'),
                ),
                DropdownMenuItem(
                  value: _FindingFilter.expired,
                  child: Text('Expired'),
                ),
                DropdownMenuItem(
                  value: _FindingFilter.outsideRole,
                  child: Text('Outside role'),
                ),
                DropdownMenuItem(
                  value: _FindingFilter.both,
                  child: Text('Both findings'),
                ),
              ],
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) setState(() => _findings = value);
                    },
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty) const Text('No assignments match these filters.'),
        for (final row in rows)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: Key('assignment-${row.assignment.id}'),
              selected: row.assignment.id == selected?.assignment.id,
              selectedTileColor: Theme.of(
                context,
              ).colorScheme.secondaryContainer,
              enabled: !_busy,
              title: Text(row.employee.name),
              subtitle: Text(
                '${row.assignment.resource} · ${row.assignment.right}\n'
                '${_statusLabel(row.status)} · '
                '${row.findings.isEmpty ? 'No findings' : row.findings.map(_findingLabel).join(' · ')}',
              ),
              onTap: () {
                if (row.assignment.id == selected?.assignment.id) return;
                setState(() {
                  _selectedId = row.assignment.id;
                  _clearDraft();
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _details(ReviewRow row) {
    final assignment = row.assignment;
    final verdict = _verdict;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading('Assignment details'),
            Text('${assignment.resource} · ${assignment.right}'),
            Text('${row.employee.name} · ${row.employee.role}'),
            Text('Expiry: ${assignment.expiresOn ?? 'No expiry'}'),
            Text('Status: ${_statusLabel(row.status)}'),
            const SizedBox(height: 16),
            _heading('Findings'),
            if (row.findings.isEmpty) const Text('No findings.'),
            for (final finding in row.findings)
              Text(switch (finding) {
                FindingCode.expired =>
                  'Expired: This access expired on ${assignment.expiresOn}, before the review date of ${widget.view.reviewDate}.',
                FindingCode.outsideRole =>
                  'Outside role: The ${row.employee.role} role does not allow the ${assignment.right} right.',
              }),
            const SizedBox(height: 16),
            _heading('Decision'),
            Wrap(
              spacing: 8,
              children: [
                for (final choice in Verdict.values)
                  ChoiceChip(
                    key: Key(choice == Verdict.approved ? 'approve' : 'reject'),
                    label: Text(
                      choice == Verdict.approved ? 'Approve' : 'Reject',
                    ),
                    selected: verdict == choice,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _verdict = choice),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('decision-comment'),
              controller: _comment,
              enabled: !_busy,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: verdict == Verdict.rejected
                    ? 'Comment (required)'
                    : 'Comment (optional)',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('save-decision'),
              onPressed: _busy || verdict == null
                  ? null
                  : () => _run(
                      () => widget.commands.decide(
                        assignment.id,
                        verdict,
                        _comment.text,
                      ),
                      'Could not save the decision',
                      onSuccess: _clearDraft,
                    ),
              child: const Text('Save decision'),
            ),
            const SizedBox(height: 16),
            _heading('Decision history'),
            if (row.history.isEmpty) const Text('No decisions yet.'),
            for (final decision in row.history)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${decision.verdict == Verdict.approved ? 'Approved' : 'Rejected'}'
                  ' by ${decision.reviewer} · ${decision.decidedAt.toUtc().toIso8601String()}'
                  '${decision.comment.isEmpty ? '' : '\n${decision.comment}'}',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String label) => Semantics(
    header: true,
    child: Text(label, style: Theme.of(context).textTheme.titleLarge),
  );
}

String _statusLabel(ReviewStatus status) => switch (status) {
  ReviewStatus.pending => 'Pending',
  ReviewStatus.approved => 'Approved',
  ReviewStatus.rejected => 'Rejected',
};

String _findingLabel(FindingCode finding) => switch (finding) {
  FindingCode.expired => 'Expired',
  FindingCode.outsideRole => 'Outside role',
};
