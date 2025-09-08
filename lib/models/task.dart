import 'package:flutter/foundation.dart';

const String tasksTable = 'tasks';

class TasksFields {
  static final List<String> values = [id, title, artist, album, isCompleted];

  static const String id = '_id';
  static const String title = 'title';
  static const String artist = 'artist';
  static const String album = 'album';
  static const String isCompleted = 'isCompleted';
}

@immutable
class Task {
  final int? id;
  final String title;
  final String artist;
  final String album;
  final bool isCompleted;

  const Task({
    this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.isCompleted = false,
  });

  Task copy({
    int? id,
    String? title,
    String? artist,
    String? album,
    bool? isCompleted,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    album: album ?? this.album,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  factory Task.fromMap(Map<String, Object?> json) => Task(
    id: json[TasksFields.id] as int?,
    title: json[TasksFields.title] as String,
    artist: json[TasksFields.artist] as String,
    album: json[TasksFields.album] as String,
    isCompleted: (json[TasksFields.isCompleted] as int) == 1,
  );

  Map<String, Object?> toMap() => {
    TasksFields.id: id,
    TasksFields.title: title,
    TasksFields.artist: artist,
    TasksFields.album: album,
    TasksFields.isCompleted: isCompleted ? 1 : 0,
  };
}
