import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

class AdminDataTable extends StatelessWidget {
  const AdminDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.height = 480,
    this.minWidth = 720,
    this.dataRowHeight,
    this.horizontalScrollController,
    this.fixedLeftColumns = 1,
    this.columnSpacing = 20,
    this.horizontalMargin = 16,
  });

  final List<DataColumn> columns;
  final List<DataRow> rows;
  final double height;
  final double minWidth;
  final double? dataRowHeight;
  final ScrollController? horizontalScrollController;
  final int fixedLeftColumns;
  final double columnSpacing;
  final double horizontalMargin;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: DataTable2(
      columns: columns,
      rows: rows,
      minWidth: minWidth,
      fixedTopRows: 1,
      fixedLeftColumns: fixedLeftColumns,
      horizontalScrollController: horizontalScrollController,
      isHorizontalScrollBarVisible: true,
      isVerticalScrollBarVisible: true,
      dataRowHeight: dataRowHeight,
      columnSpacing: columnSpacing,
      horizontalMargin: horizontalMargin,
    ),
  );
}
