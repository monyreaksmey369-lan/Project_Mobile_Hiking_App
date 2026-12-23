import 'package:lms_layered_architecture_example/model/checkpoint.dart';
import 'package:lms_layered_architecture_example/model/destination.dart';
import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';

class HikingData {
  static void seedService(HikingService service) {
    if (service.getAllHiking().isNotEmpty) return;

    // 1. Phnom Kulen Trail (Siem Reap)
    service.addHiking(
      hikingId: 'plan_kulen',
      hikingName: 'Phnom Kulen Waterfall Trail',
      hikingDate: DateTime.now(),
      difficulty: HikingDifficulty.medium,
      destination: Destination(
        id: 'dest_kulen',
        name: 'Phnom Kulen National Park',
        province: 'Siem Reap',
        latitude: 13.5681,
        longitude: 104.1047,
        elevationMeters: 487,
      ),
      checkpoint: Checkpoint(
        id: 'cp_1',
        name: 'Trailhead Entrance',
        description: 'Park gate and trail start',
        latitude: 13.5590,
        longitude: 104.0985,
        order: 1,
        
      ),
    );

    service.addCheckpoint(
      hikingId: 'plan_kulen',
      checkPointId: 'cp_2',
      checkPointName: '1000 Lingas Riverbed',
      description: 'Historic river carvings',
      latitude: 13.5635,
      longitude: 104.1012,
    );

    service.addCheckpoint(
      hikingId: 'plan_kulen',
      checkPointId: 'cp_3',
      checkPointName: 'Kulen Main Waterfall',
      description: 'Final destination waterfall',
      latitude: 13.5681,
      longitude: 104.1047,
    );

    // 2. Bokor Hill Station Loop (Kampot)
    service.addHiking(
      hikingId: 'plan_bokor',
      hikingName: 'Bokor Hill Station Loop',
      hikingDate: DateTime.now().add(const Duration(days: 2)),
      difficulty: HikingDifficulty.hard,

      destination: Destination(
        id: 'dest_bokor',
        name: 'Preah Monivong Bokor',
        province: 'Kampot',
        latitude: 10.6258,
        longitude: 104.0253,
        elevationMeters: 1081,
      ),
      checkpoint: Checkpoint(
        id: 'cp_b1',
        name: 'Popokvil Waterfall Start',
        description: 'Upper trail entry',
        latitude: 10.6512,
        longitude: 104.0411,
        order: 1,
      ),
    );

    service.addCheckpoint(
      hikingId: 'plan_bokor',
      checkPointId: 'cp_b2',
      checkPointName: 'Old Casino Summit',
      description: 'Panoramic coastal viewpoint',
      latitude: 10.6258,
      longitude: 104.0253,
    );
  }
}
