// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/auth/firebase_auth/auth_util.dart'; // gives currentUserReference

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────────────────────────────────────

class CorrectionCluster {
  final String label; // canonical (shortest normalised) phrasing
  final int count; // number of notes that fell into this cluster

  const CorrectionCluster({required this.label, required this.count});
}

// ─────────────────────────────────────────────────────────────────────────────
// PURE CLUSTERING LOGIC  (no Flutter dependencies — easy to unit-test)
// ─────────────────────────────────────────────────────────────────────────────

/// Lowercase · strip punctuation · collapse whitespace · trim.
String _normalize(String raw) => raw
    .toLowerCase()
    .replaceAll(RegExp(r'[^\w\s]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Word token set — words shorter than 2 chars are noise and excluded.
Set<String> _tokenise(String normalised) =>
    normalised.split(' ').where((w) => w.length >= 2).toSet();

/// Jaccard similarity: |A ∩ B| / |A ∪ B|  →  0.0 (no overlap) … 1.0 (identical).
double _jaccard(Set<String> a, Set<String> b) {
  if (a.isEmpty && b.isEmpty) return 1.0;
  final union = a.union(b).length;
  return union == 0 ? 0.0 : a.intersection(b).length / union;
}

/// Cluster [notes] by Jaccard similarity and return the top-[topN] repeated
/// clusters, sorted by frequency descending.
///
/// [threshold] — minimum Jaccard score to merge two notes into one cluster.
///               0.40 is a balanced default for 5–10 word corrections.
List<CorrectionCluster> findTopCorrections(
  List<String> notes, {
  double threshold = 0.25,
  int topN = 5,
}) {
  if (notes.isEmpty) return [];

  final normalised = notes.map(_normalize).toList();
  final tokens = normalised.map(_tokenise).toList();

  // Union-Find with path compression.
  final parent = List<int>.generate(notes.length, (i) => i);

  int root(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  void union(int i, int j) {
    final ri = root(i), rj = root(j);
    if (ri != rj) parent[ri] = rj;
  }

  for (int i = 0; i < notes.length; i++) {
    for (int j = i + 1; j < notes.length; j++) {
      if (_jaccard(tokens[i], tokens[j]) >= threshold) union(i, j);
    }
  }

  // Tally cluster sizes and pick the shortest normalised form as the label.
  final clusterCount = <int, int>{};
  final clusterLabel = <int, String>{};

  for (int i = 0; i < notes.length; i++) {
    final r = root(i);
    clusterCount[r] = (clusterCount[r] ?? 0) + 1;
    final candidate = normalised[i];
    if (!clusterLabel.containsKey(r) ||
        candidate.length < clusterLabel[r]!.length) {
      clusterLabel[r] = candidate.isEmpty
          ? notes[i]
          : candidate[0].toUpperCase() + candidate.substring(1);
    }
  }

  // Only surface genuine repeats (count > 1); sort by frequency desc.
  final ranked = clusterCount.entries
      .where((e) => e.value >= 1)
      .map(
          (e) => CorrectionCluster(label: clusterLabel[e.key]!, count: e.value))
      .toList()
    ..sort((a, b) => b.count.compareTo(a.count));

  return ranked.take(topN).toList();
}

// Private alias so the widget calls a private function rather than the public one.
List<CorrectionCluster> _topCorrections(
  List<String> notes, {
  double threshold = 0.40,
  int topN = 5,
}) =>
    findTopCorrections(notes, threshold: threshold, topN: topN);

// ─────────────────────────────────────────────────────────────────────────────
// CUSTOM WIDGET
// ─────────────────────────────────────────────────────────────────────────────

/// Displays the top recurring corrections across ALL routines the signed-in
/// user is part of (either as creator or as an invitedUser).
///
/// FlutterFlow parameters: width      double   required height     double
/// required threshold  double   optional – Jaccard threshold (default 0.40)
/// topN       int      optional – max clusters to show (default 5)
class TopCorrectionsWidget extends StatefulWidget {
  const TopCorrectionsWidget({
    super.key,
    required this.width,
    required this.height,
    this.threshold = 0.40,
    this.topN = 5,
  });

  final double width;
  final double height;
  final double threshold;
  final int topN;

  @override
  State<TopCorrectionsWidget> createState() => _TopCorrectionsWidgetState();
}

class _TopCorrectionsWidgetState extends State<TopCorrectionsWidget> {
  late Future<List<CorrectionCluster>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadAndCluster();
  }

  /// Two-step Firestore fetch:
  ///   1. Get every routineRef where currentUser is an invitedUser.
  ///   2. For each routine, get all correctionItem docs.
  ///   Then cluster across the full combined note pool.
  Future<List<CorrectionCluster>> _loadAndCluster() async {
    final userRef = currentUserReference;
    if (userRef == null) return [];

    // ── Step 1: find all routines this user belongs to ─────────────────────
    // Firestore "array-contains" finds routines where the user appears in the
    // invitedUsers array (which includes the creator in your schema).
    final routineSnap = await FirebaseFirestore.instance
        .collection('routines') // ← adjust if your collection name differs
        .where('invitedUsers', arrayContains: userRef)
        .get();

    if (routineSnap.docs.isEmpty) return [];

    final routineRefs = routineSnap.docs.map((d) => d.reference).toList();

    // ── Step 2: fetch all correctionItems across those routines ─────────────
    // Firestore "whereIn" supports up to 30 values per query.
    // For most dance studios this is fine; if a user has >30 routines we
    // chunk the list and merge results.
    final List<String> allNotes = [];

    const chunkSize = 30;
    for (int i = 0; i < routineRefs.length; i += chunkSize) {
      final chunk = routineRefs.sublist(
        i,
        (i + chunkSize) > routineRefs.length
            ? routineRefs.length
            : i + chunkSize,
      );

      final corrSnap = await FirebaseFirestore.instance
          .collection(
              'correctionItem') // ← adjust if your collection name differs
          .where('routineRef', whereIn: chunk)
          .get();

      for (final doc in corrSnap.docs) {
        final text = (doc.data()['correctionText'] as String?) ?? '';
        if (text.isNotEmpty) allNotes.add(text);
      }
    }

    return _topCorrections(
      allNotes,
      threshold: widget.threshold,
      topN: widget.topN,
    );
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);

    return SizedBox(
      width: widget.width,
      child: FutureBuilder<List<CorrectionCluster>>(
        future: _future,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              height: 56,
              child: Center(
                child: LinearProgressIndicator(
                  color: theme.primary,
                  backgroundColor: theme.primary.withOpacity(0.12),
                ),
              ),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Could not load corrections.',
                style: TextStyle(
                    fontFamily: 'Garet',
                    fontSize: 13,
                    color: theme.secondaryText),
              ),
            );
          }

          final clusters = snapshot.data ?? [];

          // Empty — no repeats yet
          if (clusters.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      color: theme.success, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No repeated corrections yet — great progress!',
                      style: TextStyle(
                          fontFamily: 'Garet',
                          fontSize: 13,
                          color: theme.secondaryText),
                    ),
                  ),
                ],
              ),
            );
          }

          // Ranked results
          final maxCount = clusters.first.count;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: clusters.asMap().entries.map((entry) {
              final idx = entry.key;
              final cluster = entry.value;

              // #1 = red/urgent, #2 = amber, rest = muted primary
              final rankColor = idx == 0
                  ? theme.error
                  : idx == 1
                      ? const Color(0xFFF59E0B)
                      : theme.primary.withOpacity(0.70);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Rank badge
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: rankColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                                fontFamily: 'Garet',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: rankColor),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Correction label
                        Expanded(
                          child: Text(
                            cluster.label,
                            style: TextStyle(
                              fontFamily: 'Garet',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.primaryText,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Frequency chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: rankColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '×${cluster.count}',
                            style: TextStyle(
                                fontFamily: 'Garet',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: rankColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    // Proportional frequency bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: cluster.count / maxCount,
                        minHeight: 4,
                        backgroundColor: theme.primaryText.withOpacity(0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(rankColor),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the `</>` button on the right!
