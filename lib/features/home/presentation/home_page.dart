import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carminder/core/constants/app_colors.dart';
import 'package:carminder/database/database.dart' as db; // Strong typing
import '../../home/providers/car_providers.dart';
import '../../home/providers/service_providers.dart';
import '../../home/widgets/service_card.dart';
import '../../home/widgets/dashboard_summary.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  // Use a flag to track if we've already performed the initial auto-selection
  bool _hasAutoSelectedCar = false;

  @override
  Widget build(BuildContext context) {
    // Watch providers
    final carsAsync = ref.watch(carsProvider);
    final selectedCar = ref.watch(selectedCarProvider);
    
    // Auto-select first car logic - Moved to listener to be lifecycle-safe
    // Using ref.listen ensures we react to changes without side-effects during build
    ref.listen<AsyncValue<List<db.Car>>>(carsProvider, (previous, next) {
      if (!_hasAutoSelectedCar && next.hasValue && next.value!.isNotEmpty) {
        final currentSelection = ref.read(selectedCarProvider);
        if (currentSelection == null) {
          // Schedule update to avoid "setState during build" errors
          Future.microtask(() {
            if (mounted) {
              ref.read(selectedCarProvider.notifier).state = next.value!.first;
              _hasAutoSelectedCar = true;
            }
          });
        }
      }
    });

    // Compute services only if we have a car
    final servicesAsync = selectedCar != null
        ? ref.watch(servicesByCarProvider(selectedCar.id!)) // Safe bang operator as id should exist
        : const AsyncValue.data(<db.Service>[]); // Empty list if no car

    return Scaffold(
      appBar: _buildAppBar(context, carsAsync, selectedCar),
      body: _buildBody(carsAsync, servicesAsync, selectedCar),
      floatingActionButton: _buildFabColumn(context),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AsyncValue<List<db.Car>> carsAsync,
    db.Car? selectedCar,
  ) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hello User',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          carsAsync.when(
            data: (cars) {
              if (cars.isEmpty) {
                return const Text(
                  'No cars added',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                );
              }
              final displayCar = selectedCar ?? cars.first;
              return InkWell(
                onTap: () => _showCarSelectionSheet(context, cars),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${displayCar.make}, ${displayCar.model}',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                  ],
                ),
              );
            },
            loading: () => const Text(
              'Loading...',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            error: (_, __) => const Text(
              'Error loading cars',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add, color: AppColors.primary),
          onPressed: () => context.push('/add-car'),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: const AssetImage('assets/Profile.jpg'),
            radius: 20,
            onBackgroundImageError: (_, __) => const Icon(Icons.person),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    AsyncValue<List<db.Car>> carsAsync,
    AsyncValue<List<db.Service>> servicesAsync,
    db.Car? selectedCar,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: carsAsync.when(
        data: (cars) {
          if (cars.isEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardSummary(),
              const SizedBox(height: 16),
              // We removed the chip list as requested since we have the switcher
              Expanded(
                child: servicesAsync.when(
                  data: (services) => _buildServicesList(services),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text('Error: $error')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.directions_car, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No cars added yet'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.push('/add-car'),
            child: const Text('Add Your First Car'),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList(List<db.Service> services) {
    if (services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.build, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No services recorded'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return ServiceCard(
          service: service,
          onEdit: () {
            // TODO: Implement Edit Service navigation
          },
          onDelete: () {
            ref.read(deleteServiceProvider(service.id!)); // Safe bang if from DB
          },
        );
      },
    );
  }

  Widget _buildFabColumn(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: 'voice',
          onPressed: () => context.push('/voice-recording'),
          backgroundColor: Colors.green,
          child: const Icon(Icons.mic),
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: 'add',
          onPressed: () => context.push('/add-service'),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showCarSelectionSheet(BuildContext context, List<db.Car> cars) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => const SizedBox(), // Unused
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Curved animation for smoothness
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return Stack(
          children: [
            // 1. Blur Effect (Fades in)
            FadeTransition(
              opacity: curvedAnimation,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: const SizedBox.expand(),
              ),
            ),
            // 2. Bottom Sheet (Slides up)
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: CarSelectionSheet(cars: cars),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Extracted Widget for the Car Selection Bottom Sheet
/// Keeps the logic clean and separated from the main page
class CarSelectionSheet extends ConsumerWidget {
  final List<db.Car> cars;

  const CarSelectionSheet({
    Key? key,
    required this.cars,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCar = ref.watch(selectedCarProvider);

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.45,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF3E5F5), // Light lavender
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Title
            const Text(
              'Pick a car:',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            // Subtitle
            Text(
              'Now in: ${currentCar != null ? "${currentCar.make}, ${currentCar.model}" : "No Car Selected"}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            // Grid
            Expanded(
              child: GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                ),
                itemCount: cars.length + 1,
                itemBuilder: (context, index) {
                  if (index == cars.length) {
                    return const _AddCarCard();
                  }
                  final car = cars[index];
                  final isSelected = currentCar?.id == car.id;
                  return _CarCard(
                    car: car,
                    isSelected: isSelected,
                    onTap: () {
                      ref.read(selectedCarProvider.notifier).state = car;
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Extracted Widget for individual Car Cards
class _CarCard extends StatelessWidget {
  final db.Car car;
  final bool isSelected;
  final VoidCallback onTap;

  const _CarCard({
    Key? key,
    required this.car,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? null : Border.all(color: Colors.grey.shade200),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.directions_car,
              color: isSelected ? Colors.white : Colors.grey[400],
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.make,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    car.model,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white.withOpacity(0.8)
                          : Colors.grey[500],
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Extracted Widget for "Add Car" Card
class _AddCarCard extends StatelessWidget {
  const _AddCarCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        context.push('/add-car');
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Add Car',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}