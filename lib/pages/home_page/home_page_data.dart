import 'dart:convert';

import 'package:flutter/services.dart';

import '/backend/backend.dart';

class PerformanceQuote {
  const PerformanceQuote({required this.quote, this.author});

  final String quote;
  final String? author;
}

Future<void> saveCompModePreference({
  required DocumentReference userRef,
  required bool enabled,
}) => userRef.update({'isCompMode': enabled});

List<PerformanceQuote> parseCompQuotes(String contents) {
  final decoded = jsonDecode(contents);
  if (decoded is! List) {
    throw const FormatException('Comp quotes must be a JSON list.');
  }

  final quotes = decoded.map((entry) {
    if (entry is! Map<String, dynamic> || entry['quote'] is! String) {
      throw const FormatException('Each comp quote needs quote text.');
    }

    final author = entry['author'];
    if (author != null && author is! String) {
      throw const FormatException('A comp quote author must be text.');
    }

    return PerformanceQuote(
      quote: entry['quote'] as String,
      author: author as String?,
    );
  }).toList();

  if (quotes.isEmpty) {
    throw const FormatException('The comp quotes list is empty.');
  }
  return quotes;
}

PerformanceQuote chooseRandomCompQuote(
  List<PerformanceQuote> quotes, {
  String? previousQuote,
}) {
  if (quotes.isEmpty) {
    throw const FormatException('The comp quotes list is empty.');
  }

  final alternatives = previousQuote == null
      ? quotes
      : quotes.where((quote) => quote.quote != previousQuote).toList();
  final choices = alternatives.isEmpty ? quotes : alternatives;
  choices.shuffle();
  return choices.first;
}

String chooseDifferentDanceQuote({
  required String previousQuote,
  required String? Function() generateQuote,
}) {
  var quote =
      generateQuote() ??
      (throw StateError('The dance quote source returned no quote.'));
  while (quote == previousQuote) {
    quote =
        generateQuote() ??
        (throw StateError('The dance quote source returned no quote.'));
  }
  return quote;
}

Future<PerformanceQuote> loadRandomCompQuote({String? previousQuote}) async {
  final contents = await rootBundle.loadString('assets/jsons/comp_quotes.json');
  return chooseRandomCompQuote(
    parseCompQuotes(contents),
    previousQuote: previousQuote,
  );
}

Future<FilesRecord?> loadLatestHomeFile({
  required DocumentReference userRef,
  required bool isAdmin,
  DocumentReference? teamRef,
}) async {
  final queries = <Future<List<FilesRecord>>>[
    queryFilesRecordOnce(
      queryBuilder: (query) => query
          .where('uploadedBy', isEqualTo: userRef)
          .orderBy('createdAt', descending: true),
      limit: 1,
    ),
    queryFilesRecordOnce(
      queryBuilder: (query) => query
          .where('sharedWith', arrayContains: userRef)
          .orderBy('createdAt', descending: true),
      limit: 1,
    ),
  ];

  if (isAdmin && teamRef != null) {
    queries.add(
      queryFilesRecordOnce(
        queryBuilder: (query) => query
            .where('teamRef', isEqualTo: teamRef)
            .orderBy('createdAt', descending: true),
        limit: 1,
      ),
    );
  }

  final results = await Future.wait(queries);
  final files = results
      .expand((result) => result)
      .where((file) => file.createdAt != null);
  FilesRecord? latest;
  for (final file in files) {
    if (latest == null || file.createdAt!.isAfter(latest.createdAt!)) {
      latest = file;
    }
  }
  return latest;
}

Future<FeedbackSessionRecord?> loadLatestAccessibleCorrection({
  required DocumentReference userRef,
  required bool isAdmin,
  DocumentReference? teamRef,
}) async {
  final routineQueries = <Future<List<RoutinesRecord>>>[
    queryRoutinesRecordOnce(
      queryBuilder: (query) =>
          query.where('invitedUsers', arrayContains: userRef),
    ),
    queryRoutinesRecordOnce(
      queryBuilder: (query) => query.where('createdBy', isEqualTo: userRef),
    ),
  ];

  if (isAdmin && teamRef != null) {
    routineQueries.add(
      queryRoutinesRecordOnce(
        queryBuilder: (query) => query.where('teamRef', isEqualTo: teamRef),
      ),
    );
  }

  final routineResults = await Future.wait(routineQueries);
  final routineRefs = routineResults
      .expand((routines) => routines)
      .where((routine) => !routine.isArchive)
      .map((routine) => routine.reference)
      .toSet()
      .toList();
  if (routineRefs.isEmpty) return null;

  const queryChunkSize = 30;
  final sessionQueries = <Future<List<FeedbackSessionRecord>>>[];
  for (var start = 0; start < routineRefs.length; start += queryChunkSize) {
    final end = (start + queryChunkSize).clamp(0, routineRefs.length).toInt();
    final routineRefChunk = routineRefs.sublist(start, end);
    sessionQueries.add(
      queryFeedbackSessionRecordOnce(
        queryBuilder: (query) => query
            .where('routineRef', whereIn: routineRefChunk)
            .orderBy('sessionDate', descending: true),
        limit: 1,
      ),
    );
  }

  final sessionResults = await Future.wait(sessionQueries);
  FeedbackSessionRecord? latest;
  for (final session in sessionResults.expand((result) => result)) {
    final sessionDate = session.sessionDate;
    if (sessionDate != null &&
        (latest?.sessionDate == null ||
            sessionDate.isAfter(latest!.sessionDate!))) {
      latest = session;
    }
  }
  return latest;
}
