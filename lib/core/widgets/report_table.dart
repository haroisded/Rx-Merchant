import 'dart:io';
import 'dart:math' as math;

import 'package:csv/csv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import 'child_table.dart';
import 'figures.dart';
import 'spacing.dart';
import 'window_size.dart';

/// The CSV text of a report: the [preamble] lines (such as the filters),
/// a header line, then one line per row.
String toCsv(
  List<String> columns,
  List<List<Object?>> rows, [
  List<List<Object?>> preamble = const [],
]) => csv.encode([...preamble, columns, ...rows]);

/// The export of [t]: raw values, but [ReportTable.exportAsShown] columns
/// as [ReportTable.cell] shows them.
String reportCsv(ReportTable t) => toCsv(t.columns, [
  for (final r in t.rows)
    [
      for (final (c, v) in r.take(t.columns.length).indexed)
        t.exportAsShown.contains(c) ? t.cell?.call(c, v) ?? '$v' : v,
    ],
], t.exportPreamble);

const double _rowHeight = 48;
const double _minWidth = 72;

/// A report (00-overview, section 7.1): a filter bar, a table, a totals row
/// and a CSV export action.
///
/// Each row holds one value per column; values beyond the last column are
/// carried for [onRowTap] and are neither shown nor exported. Rows are built
/// as they scroll into view, so thousands stay smooth. The first column stays
/// put while the others scroll sideways. Each column is as wide as its
/// widest text and rows grow with the text size (bug report 6 #1). Columns
/// whose values are all numbers are right-aligned. [cell] gives the text
/// shown for a value; the export keeps the raw value, except in the
/// [exportAsShown] columns, whose stored values are written in the app's
/// words (P-23). Needs a bounded
/// height, e.g. the body of a Scaffold.
class ReportTable extends StatefulWidget {
  const ReportTable({
    super.key,
    required this.columns,
    required this.rows,
    this.filters,
    required this.exportName,
    this.totals,
    this.cell,
    this.onRowTap,
    this.emptyText,
    this.exportPreamble = const [],
    this.exportAsShown = const {},
  });

  final List<String> columns;
  final List<List<Object?>> rows;
  final Widget? filters;

  /// File name of the export, without `.csv`.
  final String exportName;

  /// One value per column (null where nothing is totalled).
  final List<Object?>? totals;
  final String Function(int column, Object? value)? cell;
  final ValueChanged<List<Object?>>? onRowTap;
  final String? emptyText;

  /// Lines written above the header of the export, such as the filters.
  final List<List<Object?>> exportPreamble;

  /// Columns exported as [cell] shows them, such as a stored status.
  final Set<int> exportAsShown;

  @override
  State<ReportTable> createState() => _ReportTableState();
}

class _ReportTableState extends State<ReportTable> {
  final _pinned = ScrollController();
  final _body = ScrollController();
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    // The pinned column and the body scroll up and down together.
    void follow(ScrollController from, ScrollController to) =>
        from.addListener(() {
          if (_syncing || !to.hasClients) return;
          _syncing = true;
          to.jumpTo(from.offset);
          _syncing = false;
        });
    follow(_pinned, _body);
    follow(_body, _pinned);
  }

  @override
  void dispose() {
    _pinned.dispose();
    _body.dispose();
    super.dispose();
  }

  // Writes the CSV to the cache folder and hands it to Android's share sheet.
  Future<void> _export() async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/${widget.exportName}.csv');
    await file.writeAsString(reportCsv(widget));
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'text/csv')]),
    );
  }

  bool _isNumeric(int column) =>
      widget.rows.any((row) => row[column] is num) &&
      widget.rows.every((row) => row[column] == null || row[column] is num);

  String _text(int column, Object? value) =>
      widget.cell?.call(column, value) ?? value?.toString() ?? '';

  /// [text] laid out on one line in the cells' style merged with [style], at
  /// the device text size; the caller disposes it.
  TextPainter _painter(BuildContext context, String text, TextStyle? style) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();

  /// The width that shows [column] on one line (header, cells and totals,
  /// at the device text size), at least [_minWidth] and at most [cap].
  // ponytail: measures the longest text by characters, on every build; cache
  // per rows if a large report rebuilds often.
  double _fit(BuildContext context, int column, TextStyle? header, double cap) {
    double width(String text, TextStyle? style) {
      final painter = _painter(context, text, style);
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final longest = widget.rows
        .map((r) => _text(column, r[column]))
        .fold('', (a, b) => b.length > a.length ? b : a);
    final totals = widget.totals;
    // Measured as drawn: number cells in tabular figures.
    final numeric = _isNumeric(column);
    TextStyle? cells(TextStyle? s) => numeric ? tabular(s) : s;
    final w = [
      width(widget.columns[column], header),
      width(longest, cells(null)),
      if (totals != null) width(_text(column, totals[column]), cells(header)),
    ].reduce(math.max);
    return (w + 2 * AppSpacing.sm + 1).clamp(
      _minWidth,
      math.max(_minWidth, cap),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final columns = widget.columns;
    final numeric = [for (var i = 0; i < columns.length; i++) _isNumeric(i)];
    final header = theme.textTheme.titleSmall;
    // Room for the two lines a cell wraps to, at the device text size. Not a
    // scaled 48: Android grows large sizes less than small ones.
    final line = _painter(context, 'X', header);
    final rowHeight = math.max(_rowHeight, 2 * line.height + AppSpacing.sm);
    line.dispose();
    final divider = BorderSide(color: theme.colorScheme.outlineVariant);

    // The pinned first column takes at most 40% of the table, any other
    // column at most what is left beside it.
    Widget table(double tableWidth) {
      final first = _fit(context, 0, header, tableWidth * 0.4);
      final widths = [
        first,
        for (var c = 1; c < columns.length; c++)
          _fit(context, c, header, tableWidth - first - 1),
      ];
      // Room left over is shared by the scrolling columns, so the table
      // reaches the edge (bug report 7 #3).
      final spare =
          tableWidth - first - 1 - widths.skip(1).fold(0.0, (s, w) => s + w);
      for (var c = 1; spare > 0 && c < columns.length; c++) {
        widths[c] += spare / (columns.length - 1);
      }
      final restWidth = widths.skip(1).fold(0.0, (s, w) => s + w);

      Widget cellBox(int column, String text, {TextStyle? style}) => Container(
        width: widths[column],
        height: rowHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        alignment: numeric[column]
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(border: Border(bottom: divider)),
        child: Text(
          text,
          // Numbers line up digit for digit (finding 23).
          style: numeric[column] ? tabular(style) : style,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );

      Widget line(List<Object?> row, {required bool first, TextStyle? style}) =>
          Row(
            children: [
              for (var c = first ? 0 : 1; c < (first ? 1 : columns.length); c++)
                cellBox(c, _text(c, row[c]), style: style),
            ],
          );

      Widget rows({required bool first}) => ListView.builder(
        controller: first ? _pinned : _body,
        itemExtent: rowHeight,
        itemCount: widget.rows.length,
        itemBuilder: (context, i) => InkWell(
          onTap: widget.onRowTap == null
              ? null
              : () => widget.onRowTap!(widget.rows[i]),
          child: line(widget.rows[i], first: first),
        ),
      );

      Widget part({required bool first}) => Column(
        children: [
          Row(
            children: [
              for (var c = first ? 0 : 1; c < (first ? 1 : columns.length); c++)
                cellBox(c, columns[c], style: header),
            ],
          ),
          Expanded(child: rows(first: first)),
          if (widget.totals case final totals?)
            line(totals, first: first, style: header),
        ],
      );

      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: first, child: part(first: true)),
          VerticalDivider(width: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: restWidth, child: part(first: false)),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(child: widget.filters ?? const SizedBox.shrink()),
              IconButton(
                tooltip: AppLocalizations.of(context).exportCsv,
                icon: const Icon(Icons.download_rounded),
                onPressed: _export,
              ),
            ],
          ),
        ),
        Expanded(
          child: widget.rows.isEmpty && widget.emptyText != null
              ? Center(child: Text(widget.emptyText!))
              : LayoutBuilder(builder: (_, box) => table(box.maxWidth)),
        ),
      ],
    );
  }
}

/// A report's filter fields: in place, or on a phone a Filters chip that
/// opens them in a sheet (00-overview, section 7.2). [fields] gets a
/// callback to call after a filter changes, so an open sheet shows it.
class ReportFilters extends StatelessWidget {
  const ReportFilters({super.key, required this.fields});

  final Widget Function(VoidCallback changed) fields;

  /// One filter field: 200dp in the filter bar, the sheet's full width on a
  /// phone (bug report 7 #1).
  static Widget field(BuildContext context, Widget child) => SizedBox(
    width: WindowSize.of(context) == WindowSize.compact ? double.infinity : 200,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    if (WindowSize.of(context) != WindowSize.compact) return fields(() {});
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ActionChip(
        avatar: const Icon(Icons.filter_list_rounded),
        label: Text(AppLocalizations.of(context).filters),
        onPressed: () => showRowEditor<void>(
          context,
          (_) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: StatefulBuilder(
              builder: (context, setSheet) => fields(() => setSheet(() {})),
            ),
          ),
        ),
      ),
    );
  }
}
