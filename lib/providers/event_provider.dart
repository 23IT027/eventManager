// lib/providers/event_provider.dart
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/event_model.dart';
import '../models/participant_model.dart';

enum CheckInResult {
  success,
  alreadyCheckedIn,
  notFound,
  capacityFull,
  noEvent,
}

enum CrowdLevel {
  safe,
  moderate,
  full,
}

class EventProvider extends ChangeNotifier {
  static const String _eventsBoxName = 'events';
  static const String _participantsBoxName = 'participants';

  late Box<EventModel> _eventsBox;
  late Box<ParticipantModel> _participantsBox;

  EventModel? _currentEvent;
  String _searchQuery = '';
  bool _showCheckedInOnly = false;

  final _uuid = const Uuid();

  EventModel? get currentEvent => _currentEvent;
  String get searchQuery => _searchQuery;
  bool get showCheckedInOnly => _showCheckedInOnly;

  void init(Box<EventModel> eventsBox, Box<ParticipantModel> participantsBox) {
    _eventsBox = eventsBox;
    _participantsBox = participantsBox;

    // Load the most recently created event as the active event
    if (_eventsBox.isNotEmpty) {
      final allEvents = _eventsBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _currentEvent = allEvents.first;
    }
  }

  // ─── Events ────────────────────────────────────────────────────────────────

  List<EventModel> get allEvents {
    final events = _eventsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return events;
  }

  Future<void> createEvent({
    required String name,
    required DateTime dateTime,
    required int maxCapacity,
  }) async {
    final id = _uuid.v4();
    final event = EventModel(
      id: id,
      name: name,
      dateTime: dateTime,
      maxCapacity: maxCapacity,
      createdAt: DateTime.now(),
    );

    await _eventsBox.put(id, event);
    _currentEvent = event;

    // Auto-add 5 sample participants
    await _addSampleParticipants(id);

    notifyListeners();
  }

  Future<void> _addSampleParticipants(String eventId) async {
    final samples = [
      {'id': 'P001', 'name': 'Alice Johnson'},
      {'id': 'P002', 'name': 'Bob Martinez'},
      {'id': 'P003', 'name': 'Carol Williams'},
      {'id': 'P004', 'name': 'David Chen'},
      {'id': 'P005', 'name': 'Eva Rodriguez'},
    ];

    for (final sample in samples) {
      final participantKey = '${eventId}_${sample['id']}';
      if (!_participantsBox.containsKey(participantKey)) {
        final participant = ParticipantModel(
          id: sample['id']!,
          name: sample['name']!,
          eventId: eventId,
          isCheckedIn: false,
          registeredAt: DateTime.now(),
        );
        await _participantsBox.put(participantKey, participant);
      }
    }
  }

  void selectEvent(EventModel event) {
    _currentEvent = event;
    notifyListeners();
  }

  // ─── Participants ───────────────────────────────────────────────────────────

  List<ParticipantModel> get allParticipants {
    if (_currentEvent == null) return [];
    return _participantsBox.values
        .where((p) => p.eventId == _currentEvent!.id)
        .toList();
  }

  List<ParticipantModel> get checkedInParticipants {
    return allParticipants.where((p) => p.isCheckedIn).toList()
      ..sort((a, b) {
        if (a.checkedInAt == null && b.checkedInAt == null) return 0;
        if (a.checkedInAt == null) return 1;
        if (b.checkedInAt == null) return -1;
        return b.checkedInAt!.compareTo(a.checkedInAt!);
      });
  }

  List<ParticipantModel> get recentCheckIns {
    final checked = checkedInParticipants;
    return checked.take(5).toList();
  }

  List<ParticipantModel> searchParticipants(String query) {
    _searchQuery = query;
    notifyListeners();
    return filteredParticipants;
  }

  List<ParticipantModel> get filteredParticipants {
    var participants = allParticipants;

    if (_showCheckedInOnly) {
      participants = participants.where((p) => p.isCheckedIn).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      participants = participants
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.id.toLowerCase().contains(q))
          .toList();
    }

    participants.sort((a, b) {
      if (a.isCheckedIn && !b.isCheckedIn) return -1;
      if (!a.isCheckedIn && b.isCheckedIn) return 1;
      return a.name.compareTo(b.name);
    });

    return participants;
  }

  void toggleCheckedInFilter() {
    _showCheckedInOnly = !_showCheckedInOnly;
    notifyListeners();
  }

  void updateSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ─── Check-in ───────────────────────────────────────────────────────────────

  Future<CheckInResult> checkIn(String participantId) async {
    if (_currentEvent == null) {
      return CheckInResult.noEvent;
    }

    final eventId = _currentEvent!.id;
    final participantKey = '${eventId}_$participantId';
    final participant = _participantsBox.get(participantKey);

    if (participant == null) {
      return CheckInResult.notFound;
    }

    if (participant.isCheckedIn) {
      return CheckInResult.alreadyCheckedIn;
    }

    if (remainingCapacity <= 0) {
      return CheckInResult.capacityFull;
    }

    participant.isCheckedIn = true;
    participant.checkedInAt = DateTime.now();
    await participant.save();

    notifyListeners();
    return CheckInResult.success;
  }

  // ─── Stats ──────────────────────────────────────────────────────────────────

  int get totalRegistered => allParticipants.length;

  int get totalCheckedIn => allParticipants.where((p) => p.isCheckedIn).length;

  int get remainingCapacity {
    if (_currentEvent == null) return 0;
    return _currentEvent!.maxCapacity - totalCheckedIn;
  }

  double get capacityPercentage {
    if (_currentEvent == null || _currentEvent!.maxCapacity == 0) return 0.0;
    return totalCheckedIn / _currentEvent!.maxCapacity;
  }

  CrowdLevel get crowdLevel {
    final pct = capacityPercentage;
    if (pct > 0.90) return CrowdLevel.full;
    if (pct >= 0.70) return CrowdLevel.moderate;
    return CrowdLevel.safe;
  }
}
