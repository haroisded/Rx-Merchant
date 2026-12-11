import 'package:material_ui/material_ui.dart';

import '../../../core/numbers/format.dart';
import '../../../core/numbers/formats.dart';
import '../../../core/widgets/figures.dart';
import '../../../core/widgets/spacing.dart';
import '../../../core/widgets/window_size.dart';
import '../../../l10n/app_localizations.dart';

// Small pieces the Cash Register screens share.

/// A number field that shows [value] and reports each valid edit. While it
/// has focus it keeps what is being typed; otherwise it follows [value], so
/// a change made elsewhere (another field, the number pad) shows here. Text
/// that is not a number, or a number [check] refuses, shows its error under
/// the field and is not reported.
///
/// A refused entry changes nothing, so the keystrokes before it must not
/// count either (NI-04). With [undo], for a value in use as it is typed (a
/// cart line), they are undone, and leaving the field shows the value again.
/// Without it the text and its error stay, and the [Form] around the field
/// is not valid until they are corrected.
class LiveNumberField extends StatefulWidget {
  const LiveNumberField({
    super.key,
    required this.label,
    required this.value,
    required this.formats,
    required this.onChanged,
    this.precision,
    this.enabled = true,
    this.check,
    this.undo,
  });

  final String label;
  final double value;
  final Formats formats;
  final ValueChanged<double> onChanged;
  final int? precision;
  final bool enabled;

  /// The error for a typed value, or null when it is accepted.
  final String? Function(double)? check;

  /// Called before an entry's first report; what it returns undoes them all.
  final VoidCallback Function()? undo;

  @override
  State<LiveNumberField> createState() => _LiveNumberFieldState();
}

class _LiveNumberFieldState extends State<LiveNumberField>
    with AutomaticKeepAliveClientMixin {
  late final _text = TextEditingController(text: _shown);
  final _focus = FocusNode();
  String? _error;
  VoidCallback? _undoEntry;

  String get _shown => widget.formats.number(widget.value, widget.precision);

  bool get _keepsError => _error != null && widget.undo == null;

  /// A field in error is not dropped when its list scrolls it away.
  @override
  bool get wantKeepAlive => _keepsError;

  @override
  void initState() {
    super.initState();
    // Focus can leave as the field is being disposed (a sheet closing).
    _focus.addListener(() {
      if (!mounted || _focus.hasFocus) return;
      _undoEntry = null;
      if (_keepsError) return;
      _text.text = _shown;
      _setError(null);
    });
  }

  @override
  void didUpdateWidget(LiveNumberField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && !_keepsError && widget.value != old.value) {
      _text.text = _shown;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _setError(String? error) {
    setState(() => _error = error);
    updateKeepAlive();
  }

  /// The typed number and its error.
  (double?, String?) _read() {
    final v = widget.formats.parse(_text.text);
    return (
      v,
      v == null
          ? AppLocalizations.of(context).notANumber
          : widget.check?.call(v),
    );
  }

  void _typed() {
    final (v, error) = _read();
    _setError(error);
    if (error != null) {
      _undoEntry?.call();
    } else {
      _undoEntry ??= widget.undo?.call();
      widget.onChanged(v!);
    }
  }

  String? _validate() {
    if (!widget.enabled) return null;
    final (v, error) = _read();
    if (error != _error) {
      // Right after all, because [check] changed: it was not reported yet.
      if (error == null) widget.onChanged(v!);
      _setError(error);
    }
    return error;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FormField<void>(
      validator: (_) => _validate(),
      builder: (_) => TextField(
        controller: _text,
        focusNode: _focus,
        enabled: widget.enabled,
        // Material draws disabled text at 38%; label 2 stays readable (P-21).
        style: widget.enabled
            ? null
            : TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: widget.label, errorText: _error),
        onChanged: (_) => _typed(),
      ),
    );
  }
}

/// One label and amount of a totals block.
class TotalRow extends StatelessWidget {
  const TotalRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    final figures = tabular(style);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      // At large text the label goes above the amount, not beside it.
      child: largeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: style),
                Text(value, style: figures, textAlign: TextAlign.end),
              ],
            )
          : Row(
              children: [
                Expanded(child: Text(label, style: style)),
                Text(value, style: figures),
              ],
            ),
    );
  }
}

/// The number pad of ERPNext's POS: digits, a decimal point and backspace.
/// [onKey] gets '0'-'9', '.' or '⌫'.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.onKey, this.enabled = true});

  final ValueChanged<String> onKey;
  final bool enabled;

  static final _keys = '123456789.0⌫'.split('');

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    // Keys stay above 48dp high in a 360dp-wide pane or sheet.
    childAspectRatio: 2,
    mainAxisSpacing: AppSpacing.xs,
    crossAxisSpacing: AppSpacing.xs,
    children: [
      for (final k in _keys)
        FilledButton.tonal(
          onPressed: enabled ? () => onKey(k) : null,
          child: k == '⌫'
              ? Icon(
                  Icons.backspace_rounded,
                  semanticLabel: AppLocalizations.of(context).remove,
                )
              : Text(k),
        ),
    ],
  );
}

/// [typed] after pad key [key]. A digit that would reach [maxNumber] is
/// ignored, as typed fields refuse it (RG-11).
String padInput(String typed, String key) => switch (key) {
  '⌫' => typed.isEmpty ? typed : typed.substring(0, typed.length - 1),
  '.' when typed.contains('.') => typed,
  '.' when typed.isEmpty => '0.',
  _ when parseNumber(typed + key) == null => typed,
  _ => typed + key,
};
