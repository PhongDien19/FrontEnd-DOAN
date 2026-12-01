import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../views/chat_screen.dart';

Future<void> showResultChatSheet(
  BuildContext context,
  List<dynamic> recommendedMajors,
) {
  final recommendedCareers = recommendedMajors
      .whereType<Map>()
      .map((major) => (major['majorName'] ?? major['name'])?.toString() ?? '')
      .where((name) => name.isNotEmpty)
      .take(3)
      .toList();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.88,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: ChangeNotifierProvider(
          create: (_) => ChatViewModel(),
          child: ChatScreen(
            initialContext: {'recommendedCareers': recommendedCareers},
          ),
        ),
      ),
    ),
  );
}
