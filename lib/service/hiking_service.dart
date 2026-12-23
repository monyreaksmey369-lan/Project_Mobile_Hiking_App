import 'package:latlong2/latlong.dart';
import 'package:lms_layered_architecture_example/model/destination.dart';

import '../model/checkpoint.dart';
import '../model/hiking_plane.dart';

class HikingService {
  final List<HikingPlane> hikingPlans = [];

  // Used to calculate distance between two locations
  final Distance distanceCalculator = const Distance();

  // Add a new hiking plan
  void addHiking({
    required String hikingId,
    required String hikingName,
    required DateTime hikingDate,
    HikingDifficulty difficulty = HikingDifficulty.medium,
    required Destination destination,
    HikingStatus hikingStatus = HikingStatus.upcoming,
    required Checkpoint checkpoint,
  }) {
    if (_findHikingOrNull(hikingId) != null) {
      throw Exception('Hiking plan already exists');
    }

    if (hikingName.trim().isEmpty) {
      throw Exception('Hiking name cannot be empty');
    }

    hikingPlans.add(
      HikingPlane(
        id: hikingId,
        name: hikingName,
        hikingDate: hikingDate,
        destination: destination,
        difficulty: difficulty,
        status: hikingStatus,
        checkpoints: [checkpoint],
      ),
    );
  }

  // Add a checkpoint to a hiking plan
  void addCheckpoint({
    required String hikingId,
    required String checkPointId,
    required String checkPointName,
    String? description = '',
    required double latitude,
    required double longitude,
    int? order,
    String? photoPath,
    String? notes,
    bool isCompleted = false,
  }) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    if (checkPointName.trim().isEmpty) {
      throw Exception('Checkpoint name cannot be empty');
    }

    // Check whether coordinates are valid
    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw Exception('Invalid GPS coordinates');
    }

    // Check for duplicate checkpoint ID
    for (final plan in hikingPlans) {
      for (final checkpoint in plan.checkpoints) {
        if (checkpoint.id == checkPointId) {
          throw Exception('Checkpoint ID already exists');
        }
      }
    }

    // Find the next checkpoint order
    int nextOrder = 1;

    for (final checkpoint in hiking.checkpoints) {
      if (checkpoint.order >= nextOrder) {
        nextOrder = checkpoint.order + 1;
      }
    }

    // Create the new checkpoint
    final newCheckpoint = Checkpoint(
      id: checkPointId,
      name: checkPointName,
      description: description,
      latitude: latitude,
      longitude: longitude,
      order: order ?? nextOrder,
      photoPath: photoPath,
      notes: notes,
      isCompleted: isCompleted,
      completedAt: isCompleted ? DateTime.now() : null,
    );

    hiking.checkpoints.add(newCheckpoint);
  }

  // Get all hiking plans
  List<HikingPlane> getAllHiking() {
    return List.unmodifiable(hikingPlans);
  }

  // Start a hiking plan
  void startHiking(String hikingId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    if (hiking.status != HikingStatus.upcoming) {
      throw Exception('Hiking plan cannot be started');
    }

    hiking.status = HikingStatus.inProgress;
  }

  //  Complete a checkpoint
  void completeCheckPoint(String hikingId, String checkPointId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    if (hiking.status != HikingStatus.inProgress) {
      throw Exception('Start hiking first');
    }

    Checkpoint? checkpoint;

    // Find the checkpoint
    for (final item in hiking.checkpoints) {
      if (item.id == checkPointId) {
        checkpoint = item;
        break;
      }
    }

    if (checkpoint == null) {
      throw Exception('Checkpoint not found');
    }

    if (checkpoint.isCompleted) {
      throw Exception('Checkpoint already completed');
    }

    // Mark checkpoint as completed
    checkpoint.isCompleted = true;
    checkpoint.completedAt = DateTime.now();

    // Complete the hiking plan when all checkpoints are done
    if (hiking.checkpoints.isNotEmpty &&
        hiking.checkpoints.every((c) => c.isCompleted)) {
      hiking.status = HikingStatus.completed;
    }
  }

  //  Delete a hiking plan
  void deleteHiking(String hikingId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }
    hikingPlans.remove(hiking);
  }

  // Get checkpoints in order
  List<Checkpoint> getOrderedCheckpoints(String hikingId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    final checkpoints = List<Checkpoint>.from(hiking.checkpoints);
    checkpoints.sort((a, b) => a.order.compareTo(b.order));
    return checkpoints;
  }

  // Calculate distance between two locations in meters
  double computeDistanceMeters(LatLng start, LatLng end) {
    return distanceCalculator.as(LengthUnit.Meter, start, end);
  }

  // Calculate total trail distance
  double computedTotalTraikDistance(String hikingId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    final checkpoints = getOrderedCheckpoints(hikingId);

    if (checkpoints.isEmpty) {
      return 0.0;
    }

    double totalDistance = 0.0;

    // Start from the first checkpoint
    LatLng previousLocation = checkpoints.first.latLng;

    // Calculate distance from one checkpoint to the next
    for (final checkpoint in checkpoints) {
      totalDistance += computeDistanceMeters(
        previousLocation,
        checkpoint.latLng,
      );

      previousLocation = checkpoint.latLng;
    }

    return totalDistance;
  }

  // Calculate hiking progress
  double computeProgressPercentage(String hikingId) {
    final hiking = _findHikingOrNull(hikingId);

    if (hiking == null) {
      throw Exception('Hiking plan not found');
    }

    if (hiking.checkpoints.isEmpty) {
      return 0.0;
    }

    int completedCount = 0;

    for (final checkpoint in hiking.checkpoints) {
      if (checkpoint.isCompleted) {
        completedCount++;
      }
    }

    return completedCount / hiking.checkpoints.length;
  }

  // Get the next unfinished checkpoint
  Checkpoint? getNextCheckpoint(String hikingId) {
    final checkpoints = getOrderedCheckpoints(hikingId);

    for (final checkpoint in checkpoints) {
      if (!checkpoint.isCompleted) {
        return checkpoint;
      }
    }

    return null;
  }

  // Find a hiking plan using its ID
  HikingPlane? _findHikingOrNull(String hikingId) {
    for (final hiking in hikingPlans) {
      if (hiking.id == hikingId) {
        return hiking;
      }
    }
    return null;
  }
}