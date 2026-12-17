import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

@JS('window.getVercountCounts')
external JSString? _getVercountCounts();

class VisitorCounter extends StatefulWidget {
  const VisitorCounter({super.key});

  @override
  State<VisitorCounter> createState() => _VisitorCounterState();
}

class _VisitorCounterState extends State<VisitorCounter> {
  _VisitorCounts? _counts;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) unawaited(_loadCounts());
  }

  Future<void> _loadCounts() async {
    try {
      final stopwatch = Stopwatch()..start();
      while (mounted && stopwatch.elapsed < const Duration(seconds: 5)) {
        final counts = _readCounts();
        if (counts != null) {
          setState(() => _counts = counts);
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    } on Object {
      if (mounted) setState(() => _counts = null);
    }
  }

  _VisitorCounts? _readCounts() {
    final rawCounts = _getVercountCounts();
    if (rawCounts == null) return null;

    final decoded = jsonDecode(rawCounts.toDart);
    if (decoded is! Map<String, Object?>) return null;

    final pageViews = decoded['pv'];
    if (pageViews is! String || !_isCount(pageViews)) return null;

    final uniqueVisitors = decoded['uv'];
    return _VisitorCounts(
      pageViews: pageViews,
      uniqueVisitors: uniqueVisitors is String && _isCount(uniqueVisitors)
          ? uniqueVisitors
          : null,
    );
  }

  bool _isCount(String value) => RegExp(r'^\d+$').hasMatch(value);

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();
    final counts = _counts;
    if (counts == null) return const SizedBox.shrink();

    final uniqueVisitors = counts.uniqueVisitors;
    final label = uniqueVisitors == null
        ? 'Site visits: ${counts.pageViews}'
        : 'Site visits: ${counts.pageViews} | Unique visitors: $uniqueVisitors';
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Colors.green.shade700,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _VisitorCounts {
  const _VisitorCounts({required this.pageViews, required this.uniqueVisitors});

  final String pageViews;
  final String? uniqueVisitors;
}
