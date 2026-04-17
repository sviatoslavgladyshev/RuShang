import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

import '../../../../constants.dart';

class InchesSizeTable extends StatelessWidget {
  const InchesSizeTable({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius:
            const BorderRadius.all(Radius.circular(defaultBorderRadious)),
        child: DataTable(
          border: TableBorder(
            verticalInside: BorderSide(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black12
                    : Colors.white10),
          ),
          columns: <DataColumn>[
            const DataColumn(label: Text('')),
            DataColumn(label: Text(AppLocalizations.of(context)!.size)),
            DataColumn(label: Text(AppLocalizations.of(context)!.bust)),
            DataColumn(label: Text(AppLocalizations.of(context)!.waist)),
            DataColumn(label: Text(AppLocalizations.of(context)!.hips)),
          ],
          rows: const <DataRow>[
            DataRow(
              cells: <DataCell>[
                DataCell(Text('S')),
                DataCell(Text('2-4')),
                DataCell(Text('32')),
                DataCell(Text('23-25')),
                DataCell(Text('34-35')),
              ],
            ),
            DataRow(
              cells: <DataCell>[
                DataCell(Text('M')),
                DataCell(Text('6-8')),
                DataCell(Text('34')),
                DataCell(Text('26-27')),
                DataCell(Text('36-39')),
              ],
            ),
            DataRow(
              cells: <DataCell>[
                DataCell(Text('L')),
                DataCell(Text('9-10')),
                DataCell(Text('36')),
                DataCell(Text('28-30')),
                DataCell(Text('40-42')),
              ],
            ),
            DataRow(
              cells: <DataCell>[
                DataCell(Text('XL')),
                DataCell(Text('11-12')),
                DataCell(Text('38')),
                DataCell(Text('31-33')),
                DataCell(Text('40-44')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
