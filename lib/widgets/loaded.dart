
import 'package:flutter/material.dart';

import '../services/client_data.dart';
import '../themes/app_theme.dart';
import '../utils/app_constants.dart';
import 'action_button.dart';
import 'session_end.dart';

typedef PendingFrame = Widget Function(Widget status, bool hasFailed);

class Loaded<T> extends StatefulWidget {
  const Loaded({
    super.key,
    required this.load,
    required this.builder,
    this.pending,
    this.refreshable = false,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final PendingFrame? pending;
  final bool refreshable;

  @override
  State<Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<Loaded<T>> {
  _Phase _phase = _Phase.loading;
  late T _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _Phase.loaded) {
      final content = widget.builder(context, _data);

      if (widget.refreshable) {
        return RefreshIndicator(
          onRefresh: _refresh,
          child: content,
        );
      }

      return content;
    }

    final hasFailed = _phase == _Phase.failed;
    final status = hasFailed ? _LoadFailure(onRetry: _retry) : const _Loading();

    return widget.pending?.call(status, hasFailed) ?? status;
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (!mounted) return;

      setState(() {
        _data = data;
        _phase = _Phase.loaded;
      });
    } on SessionEnded {
      if (mounted) await endSession(context);
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  Future<void> _refresh() async {
    try {
      final data = await widget.load();
      if (!mounted) return;

      setState(() {
        _data = data;
        _phase = _Phase.loaded;
      });
    } on SessionEnded {
      if (mounted) await endSession(context);
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  void _retry() {
    setState(() => _phase = _Phase.loading);
    _load();
  }
}

enum _Phase { loading, failed, loaded }

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppConstants.loadFailed,
            textAlign: TextAlign.center,
            style: AppText.footnote,
          ),
          const SizedBox(height: 16),
          ActionButton.tinted(
            label: AppConstants.btnRetry,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
