import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:test/test.dart';

import '../service/hiking_service.dart';
import '../model/destination.dart';
import '../model/checkpoint.dart';

void main() {
  // normal testing to add hiking and checkpoint
  test('add hiking plan and add checkpoint successful', () {
    final hikingService = HikingService();

    hikingService.addHiking(
      hikingId: 'H001',
      hikingName: 'Kulen Mountain Hiking',
      hikingDate: DateTime(2026, 12, 10),
      destination: Destination(
        id: 'D001',
        name: 'Pnhom Kulen',
        latitude: 13.6000,
        longitude: 104.1000,
        province: 'Siem Reap',
      ),
      checkpoint: Checkpoint(
        id: 'C001',
        name: 'start',
        latitude: 13.5590,
        longitude: 104.0985,
        order: 1,
      ),
    );
    hikingService.addCheckpoint(
      hikingId: 'H001',
      checkPointId: 'C002',
      checkPointName: 'Waterfall',
      latitude: 13.5635,
      longitude: 104.1012,
    );
    hikingService.addCheckpoint(
      hikingId: 'H001',
      checkPointId: 'C003',
      checkPointName: 'Mountain Viewer',
      latitude: 13.5681,
      longitude: 104.1047,
    );

    expect(hikingService.getAllHiking().length, 1);

    final hiking = hikingService.getAllHiking().first;

    expect(hiking.checkpoints[0].name, 'start');
    expect(hiking.checkpoints[1].name, 'Waterfall');
    expect(hiking.checkpoints[2].name, 'Mountain Viewer');
  });

  test('can not add hiking plan duplicate', () {
    final hikingService = HikingService();

    hikingService.addHiking(
      hikingId: 'H001',
      hikingName: 'Pnhom Kulen Hiking',
      hikingDate: DateTime(2026, 12, 10),
      destination: Destination(
        id: 'D001',
        name: 'Pnhom Kulen',
        latitude: 13.6000,
        longitude: 104.1000,
        province: 'Siem Reap',
      ),
      checkpoint: Checkpoint(
        id: 'C001',
        name: 'start',
        latitude: 13.6000,
        longitude: 104.1000,
        order: 1,
      ),
    );
    expect(
      () => hikingService.addHiking(
        hikingId: 'H001',
        hikingName: 'Banon Mountain Hiking',
        hikingDate: DateTime(2026, 12, 11),
        destination: Destination(
          id: 'D002',
          name: 'Banon Mountain',
          latitude: 13.5,
          longitude: 104.0,
          province: 'Battambang',
        ),
        checkpoint: Checkpoint(
          id: 'C002',
          name: 'lory',
          latitude: 13.5,
          longitude: 104.0,
          order: 1,
        ),
      ),
      throwsException,
    );

    expect(hikingService.getAllHiking().length, 1);
    final hiking = hikingService.getAllHiking().first;
    expect(hiking.checkpoints[0].name, 'start');
  });

  test('complete hiking when all checkpoint are completed', () {
    final hikingService = HikingService();

    hikingService.addHiking(
      hikingId: 'H001',
      hikingName: 'Kulen Mountain Hiking',
      hikingDate: DateTime(2026, 12, 10),
      destination: Destination(
        id: 'D001',
        name: 'Pnhom Kulen',
        latitude: 13.6000,
        longitude: 104.1000,
        province: 'Siem Reap',
      ),
      checkpoint: Checkpoint(
        id: 'C001',
        name: 'start',
        latitude: 13.5590,
        longitude: 104.0985,
        order: 1,
      ),
    );
    hikingService.addCheckpoint(
      hikingId: 'H001',
      checkPointId: 'C002',
      checkPointName: 'Waterfall',
      latitude: 13.5681,
      longitude: 104.1047,
    );

    hikingService.startHiking('H001');
    hikingService.completeCheckPoint('H001', 'C001');
    hikingService.completeCheckPoint('H001', 'C002');

    expect(hikingService.getAllHiking().first.status, HikingStatus.completed);
  });

  test('Cannot add hiking with empty name', () {
    final hikingService = HikingService();

    expect(
      () => hikingService.addHiking(
        hikingId: 'H001',
        hikingName: '',
        hikingDate: DateTime(2026, 12, 10),
        destination: Destination(
          id: 'D001',
          name: 'Pnhom Kulen',
          province: 'Siem Reap',
          latitude: 13.6000,
          longitude: 104.1000,
        ),
        checkpoint: Checkpoint(
          id: 'C001',
          name: 'start',
          latitude: 13.6000,
          longitude: 104.1000,
          order: 1,
        ),
      ),
      throwsException,
    );
  });

  test('Delete hiking plan successfully', () {
    final hikingService = HikingService();

    hikingService.addHiking(
      hikingId: 'H001',
      hikingName: 'Kulen Mountain Hiking',
      hikingDate: DateTime(2026, 12, 10),
      destination: Destination(
        id: 'D001',
        name: 'Pnhom Kulen',
        province: 'Siem Reap',
        latitude: 13.6000,
        longitude: 104.1000,
      ),
      checkpoint: Checkpoint(
        id: 'C001',
        name: 'start',
        latitude: 13.5590,
        longitude: 104.0985,
        order: 1,
      ),
    );
    hikingService.addCheckpoint(
      hikingId: 'H001',
      checkPointId: 'C002',
      checkPointName: 'Waterfall',
      latitude: 13.5681,
      longitude: 104.1047,
    );

    hikingService.deleteHiking('H001');
    expect(hikingService.getAllHiking().isEmpty, true);
  });

  // Computation tests: Distance, Progress Percentage, and GPS Auto-Arrival
  test('Computes trail distance, remaining GPS distance, and progress percentage', () {
    final hikingService = HikingService();

    hikingService.addHiking(
      hikingId: 'H002',
      hikingName: 'Phnom Penh Walk',
      hikingDate: DateTime(2026, 12, 20),
      destination: Destination(
        id: 'D002',
        name: 'Wat Phnom',
        province: 'Phnom Penh',
        latitude: 11.5761,
        longitude: 104.9230,
      ),
      checkpoint: Checkpoint(
        id: 'C1',
        name: 'Start',
        latitude: 11.5564,
        longitude: 104.9282,
        order: 1,
      ),
    );
    hikingService.addCheckpoint(
      hikingId: 'H002',
      checkPointId: 'C2',
      checkPointName: 'End',
      latitude: 11.5664,
      longitude: 104.9282,
    );

    // ~0.01 degree latitude = ~1,111 meters
    expect(hikingService.computedTotalTraikDistance('H002'), closeTo(1111, 20));
    expect(hikingService.computeProgressPercentage('H002'), 0.0);

    expect(hikingService.computeProgressPercentage('H002'), 0.5);
  });
}
