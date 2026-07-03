import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the real on-device SQLite database, stored in the app's documents
/// directory. Kept separate from [AppDatabase] so the database class stays
/// free of platform dependencies and can be constructed with an in-memory
/// executor in tests.
QueryExecutor openConnection() => driftDatabase(name: 'tally');
