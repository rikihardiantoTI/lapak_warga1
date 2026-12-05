import '../../domain/models/community_info.dart';
import '../../domain/models/community_task.dart';
import '../../domain/models/lapak_item.dart';
import '../repositories/community_info_repository.dart';
import '../repositories/community_task_repository.dart';
import '../repositories/lapak_repository.dart';

class LapakWargaService {
  LapakWargaService({
    required this.lapakRepository,
    required this.taskRepository,
    required this.communityInfoRepository,
    this.responseDelay = const Duration(milliseconds: 500),
  });

  final LapakRepository lapakRepository;
  final CommunityTaskRepository taskRepository;
  final CommunityInfoRepository communityInfoRepository;
  final Duration responseDelay;

  Future<List<LapakItem>> loadMainData() async {
    await Future.delayed(responseDelay);
    return lapakRepository.getAll();
  }

  Future<List<LapakItem>> updateLapak(LapakItem item) async {
    await Future.delayed(responseDelay);
    await lapakRepository.update(item);
    return lapakRepository.getAll();
  }

  Future<List<CommunityTask>> loadTasks() async {
    await Future.delayed(responseDelay);
    await taskRepository.load();
    if (taskRepository.error != null) throw taskRepository.error!;
    return taskRepository.tasks;
  }

  Future<void> setTaskCompleted(String id, bool isCompleted) async {
    await Future.delayed(responseDelay);
    await taskRepository.setCompleted(id, isCompleted);
  }

  Future<CommunityTask> addTask({
    required String title,
    required String description,
    required String category,
  }) async {
    await Future.delayed(responseDelay);
    return taskRepository.addTask(
      title: title,
      description: description,
      category: category,
    );
  }

  Future<void> deleteTask(String id) async {
    await Future.delayed(responseDelay);
    await taskRepository.deleteTask(id);
  }

  Future<List<CommunityInfo>> loadInformationData() async {
    await Future.delayed(responseDelay);
    final stored = await communityInfoRepository.getAll();
    if (stored.isNotEmpty) return stored;

    final sample = _sampleCommunityInfo();
    await communityInfoRepository.saveAll(sample);
    return sample;
  }

  Future<void> addInformation(CommunityInfo request) async {
    await Future.delayed(responseDelay);
    final existing = await communityInfoRepository.getAll();
    await communityInfoRepository.saveAll([request, ...existing]);
  }

  List<CommunityInfo> _sampleCommunityInfo() {
    final now = DateTime.now();
    return [
      CommunityInfo(
        id: 'info-1',
        title: 'Kerja bakti lingkungan',
        description: 'Warga berkumpul di pos ronda hari Minggu pukul 07.00.',
        category: 'Info RW',
        publisher: 'Pengurus RW 05',
        publishedAt: now,
      ),
      CommunityInfo(
        id: 'info-2',
        title: 'Sayur segar tersedia',
        description: 'Panen sayur warga tersedia di Lapak Bu Siti pagi ini.',
        category: 'Lapak warga',
        publisher: 'Siti Aminah',
        publishedAt: now,
      ),
      CommunityInfo(
        id: 'info-3',
        title: 'Jadwal servis motor',
        description: 'Bengkel Mas Budi menerima servis sampai pukul 17.00.',
        category: 'Layanan',
        publisher: 'Budi Santoso',
        publishedAt: now,
      ),
      CommunityInfo(
        id: 'info-4',
        title: 'Jalan Melati ditutup sementara',
        description: 'Ada perbaikan saluran air sampai sore hari.',
        category: 'Info RW',
        publisher: 'Pengurus RW 05',
        publishedAt: now,
      ),
      CommunityInfo(
        id: 'info-5',
        title: 'Jajanan pasar untuk acara',
        description: 'Pemesanan untuk akhir pekan dapat dilakukan lebih awal.',
        category: 'Lapak warga',
        publisher: 'Sri Wahyuni',
        publishedAt: now,
      ),
    ];
  }
}
