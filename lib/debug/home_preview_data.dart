import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/points_api.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/route.gr.dart';

/// Local fixtures for the standalone home preview and its layout checks.
List<DashboardEntry> homePreviewEntries(String kind) => switch (kind) {
  'questions' => [
    DashboardEntry('为什么天空是蓝色，而日落是红色？', 'home.bounty', [
      '120',
      '林间观测者',
    ], QaDetailRoute(id: 'preview-optics')),
    DashboardEntry('从一个单摆开始，理解混沌的边界', 'home.bounty', [
      '80',
      '阿澈',
    ], QaDetailRoute(id: 'preview-pendulum')),
    DashboardEntry('有没有直观理解欧拉公式的方法？', 'home.bounty', [
      '60',
      '小数点',
    ], QaDetailRoute(id: 'preview-euler')),
  ],
  'columns' => [
    DashboardEntry('在一杯咖啡里，看见热力学的世界', 'home.columnDetail', [
      '生活中的物理',
      '青禾',
    ], ContentDetailRoute(id: 'preview-coffee')),
    DashboardEntry('素数的分布，比想象中更有趣', 'home.columnDetail', [
      '数学漫游',
      '小数点',
    ], ContentDetailRoute(id: 'preview-primes')),
    DashboardEntry('我们如何测量一颗遥远恒星的温度？', 'home.columnDetail', [
      '仰望星空',
      '林间观测者',
    ], ContentDetailRoute(id: 'preview-star')),
  ],
  'projects' => [
    DashboardEntry('一起搭建低成本的校园气象站', 'home.projectDetail', [
      '用开源硬件记录身边的天气',
      '硬件 / 数据分析',
    ], ProjectDetailRoute(id: 'preview-weather')),
    DashboardEntry('给每个人的交互式数学实验室', 'home.projectDetail', [
      '让抽象的公式变得触手可及',
      '前端 / 数学',
    ], ProjectDetailRoute(id: 'preview-math')),
  ],
  'competitions' => [
    DashboardEntry('周末思维挑战 · 数学与逻辑', 'home.competitionOpen', [
      '数学',
      '45',
    ], ExamDetailRoute(id: 'preview-math-cup')),
    DashboardEntry('探索杯 · 从生活发现物理', 'home.competitionUpcoming', [
      '物理',
      '60',
    ], ExamDetailRoute(id: 'preview-physics-cup')),
  ],
  _ => [],
};

const homePreviewLeaderboard = ApiPage<LkmPointsLeaderboardEntry>(
  total: 3,
  items: [
    LkmPointsLeaderboardEntry(
      userId: 'preview-1',
      displayName: '林间观测者',
      balance: 1280,
      title: 'active',
    ),
    LkmPointsLeaderboardEntry(
      userId: 'preview-2',
      displayName: '青禾',
      balance: 960,
      title: 'active',
    ),
    LkmPointsLeaderboardEntry(
      userId: 'preview-3',
      displayName: '小数点',
      balance: 720,
      title: 'active',
    ),
  ],
);

WeatherSnapshot homePreviewWeather() => WeatherSnapshot(
  latitude: 31.23,
  longitude: 121.47,
  locationLabel: '上海',
  temperature: 18,
  apparentTemperature: 17,
  humidity: 62,
  windSpeed: 8,
  windDirection: 90,
  windGusts: 12,
  precipitation: 0,
  pressure: 1018,
  cloudCover: 45,
  weatherCode: 2,
  isDay: true,
  hourly: const [],
  daily: const [],
  fetchedAt: DateTime(2026, 12, 13, 9),
);
