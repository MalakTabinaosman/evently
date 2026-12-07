import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_app/core/config/app_config.dart';
import 'package:evently_app/core/theme/app_colors.dart';
import 'package:evently_app/core/utils/context_extention.dart';
import 'package:evently_app/models/category.dart';
import 'package:evently_app/models/event.dart';
import 'package:evently_app/ui/event_managment/event_managment_screen.dart';
import 'package:flutter/material.dart';
import 'package:iconsx_plus/iconsx_plus.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Displays full details of an [Event] with Edit and Delete actions.
class EventDetailsScreen extends StatelessWidget {
  static const String routeName = '/event-details';

  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (event.id == null || event.id!.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('events')
        .doc(event.id)
        .delete();

    if (!context.mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfig>(context);
    final isDark = provider.isDarkMode;
    final appColors = isDark ? DarkAppColors() : LightAppColors();
    final categoryImage = categoriesMap[event.category]?.image ?? 'Meeting';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: _buildAppBarAction(
            context,
            appColors: appColors,
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: context.colors.primary,
            ),
          ),
        ),
        title: Text(
          'Event details',
          style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          _buildAppBarAction(
            context,
            appColors: appColors,
            onTap: () {
              Navigator.pushNamed(
                context,
                EventManagementScreen.routeName,
                arguments: event,
              );
            },
            child: Icon(
              Iconsax.edit_2_outline,
              size: 20,
              color: context.colors.primary,
            ),
          ),
          const SizedBox(width: 8),
          _buildAppBarAction(
            context,
            appColors: appColors,
            onTap: () => _confirmAndDelete(context),
            child: Icon(
              Iconsax.trash_outline,
              size: 20,
              color: appColors.errorColor,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 343 / 193,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: appColors.strokeColor),
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/$categoryImage ${isDark ? "Dark" : "Light"}.png',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              event.title ?? '',
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: appColors.inputColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: appColors.strokeColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: appColors.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: appColors.strokeColor),
                    ),
                    child: Icon(
                      Iconsax.calendar_1_outline,
                      color: context.colors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.date != null
                            ? DateFormat('dd MMMM').format(event.date!)
                            : '',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.timeOfDay != null
                            ? event.timeOfDay!.format(context)
                            : '',
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Description',
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: appColors.inputColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: appColors.strokeColor),
              ),
              child: Text(
                event.description ?? '',
                style: context.text.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarAction(
    BuildContext context, {
    required AppColors appColors,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: appColors.inputColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: appColors.strokeColor),
        ),
        child: child,
      ),
    );
  }
}
