import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class SchemaScreen extends StatefulWidget {
  final Database db;
  const SchemaScreen({super.key, required this.db});

  @override
  State<SchemaScreen> createState() => _SchemaScreenState();
}

class _SchemaScreenState extends State<SchemaScreen> {
  List<Map<String, dynamic>> _tableSchemas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchema();
  }

  Future<void> _loadSchema() async {
    setState(() => _isLoading = true);
    final tables = await widget.db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%';",
    );

    List<Map<String, dynamic>> schemas = [];
    for (var tableMap in tables) {
      final tableName = tableMap['name'] as String;
      final columns = await widget.db.rawQuery("PRAGMA table_info('$tableName');");
      final countResult = await widget.db.rawQuery("SELECT COUNT(*) FROM '$tableName';");
      final rowCount = Sqflite.firstIntValue(countResult) ?? 0;

      schemas.add({
        'name': tableName,
        'columns': columns,
        'rowCount': rowCount,
      });
    }

    setState(() {
      _tableSchemas = schemas;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Schema'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _tableSchemas.length,
              itemBuilder: (context, index) {
                final table = _tableSchemas[index];
                final tableName = table['name'] as String;
                final columns = table['columns'] as List<Map<String, dynamic>>;
                final rowCount = table['rowCount'] as int;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tableName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                        Text(
                          'Rows: $rowCount',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Divider(),
                        ...columns.map((col) {
                          final colName = col['name'];
                          final colType = col['type'];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Text('$colName ($colType)'),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
