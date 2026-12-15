import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../screens/direktori_fasilitas.dart';
import '../../data/landing_repository.dart';

class LandingPopularSports extends StatefulWidget {
  const LandingPopularSports({super.key});

  @override
  State<LandingPopularSports> createState() => _LandingPopularSportsState();
}

class _LandingPopularSportsState extends State<LandingPopularSports> {
  late final Future<List<SportCategory>> _future =
      LandingRepository.getCategories(onlyPopular: true);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cabang Populer',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Temukan fasilitas olahraga yang paling sering dikunjungi',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, DirektoriFasilitasPage.routeName),
                child: const Row(
                  children: [
                    Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_forward, size: 12, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<SportCategory>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snap.hasError) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Gagal memuat cabang populer: ${snap.error}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                );
              }
              final sports = snap.data ?? const <SportCategory>[];
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < sports.length; i++) ...[
                      _SportCard(data: sports[i]),
                      if (i != sports.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SportCard extends StatelessWidget {
  final SportCategory data;
  const _SportCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        DirektoriFasilitasPage.routeName,
        arguments: data.slug,
      ),
      child: Container(
      width: 92,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: data.iconAsset == null
                ? const Icon(Icons.sports, color: AppColors.textSecondary)
                : Image.asset(
                    data.iconAsset!,
                    width: 30,
                    height: 30,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.sports, color: AppColors.textSecondary),
                  ),
          ),
          const SizedBox(height: 10),
          Text(
            data.name,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ));
  }
}
