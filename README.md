# time_tracker - Tugas 5

Aplikasi Time Tracking dengan Flutter + Provider + local storage.

Versi ini pakai **Hive** (untuk absen 11-20). Data disimpan di 3 box: `projects`, `tasks`, `timeEntries`.

> Hive bisa jalan di Android, Chrome/Web, dan Windows.

## Cara menjalankan

```bash
flutter pub get
flutter run
```

## Struktur folder

```
lib/
  main.dart                              -> setup Provider & tema
  models/        project.dart, task.dart, time_entry.dart
  providers/     time_entry_provider.dart (TimeEntryProvider + ChangeNotifier)
  services/      storage_service.dart     (akses local storage)
  screens/       home_screen.dart, add_time_entry_screen.dart,
                 project_task_management_screen.dart
  widgets/       empty_state.dart, time_entry_tile.dart
```

## Fitur
- Tab **All Entries** dan **Grouped by Projects** (pakai `groupBy` dari package collection)
- Tambah entri waktu (project, task, tanggal, total jam, catatan)
- Hapus entri (geser ke kiri atau tombol hapus)
- Kelola Projects & Tasks lewat menu drawer (tambah & hapus)
- Data tetap ada setelah aplikasi ditutup lalu dibuka lagi
