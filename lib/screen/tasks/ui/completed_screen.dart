import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import '../../../util/color/app_colors.dart';
import '../../../widget/three_dot_loader.dart';
import '../model/task_model.dart';
import '../provider/taskProvider.dart';


class CompletedScreen extends StatefulWidget {
  const CompletedScreen({super.key});

  @override
  State<CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<CompletedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 150) {
      context.read<TaskProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        if (provider.loading && provider.taskList.isEmpty) {
          return const Center(child: ThreeDotLoader());
        }

        if (provider.taskList.isEmpty) {
          return const Center(
            child: CustomText(
              "No completed tasks",
              size: 14,
              color: ColorResource.grayText,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => provider.getTaskApi(isRefresh: true),
          child: ListView.builder(
            controller: _scrollController,
            itemCount: provider.taskList.length + (provider.loadingMore ? 1 : 0),
            padding: const EdgeInsets.only(bottom: 12),
            itemBuilder: (context, index) {
              if (index == provider.taskList.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final task = provider.taskList[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: completedCard(task),
              );
            },
          ),
        );
      },
    );
  }
  String parseHtmlString(String? htmlString) {
    if (htmlString == null || htmlString.trim().isEmpty) return '';

    String text = htmlString;

    while (text.contains('&amp;') ||
        text.contains('&lt;') ||
        text.contains('&gt;') ||
        text.contains('&quot;') ||
        text.contains('&#39;') ||
        text.contains('&nbsp;')) {
      text = text
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'")
          .replaceAll('&nbsp;', ' ');
    }

    text = text.replaceAll(RegExp(r'<[^>]*>'), '');

    return text.trim();
  }
  Widget completedCard(Data task) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      decoration: ShapeDecoration(
        color: ColorResource.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(16),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle,
              color: ColorResource.green,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          parseHtmlString(task.taskName ?? 'Task Completed'),
                          size: 13,
                          weight: FontWeight.w700,
                          color: ColorResource.black,
                        )
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: ColorResource.greenBackground,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const CustomText(
                          'COMPLETED',
                          size: 10,
                          weight: FontWeight.w600,
                          color: ColorResource.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CustomText(
                    task.project?.title != null
                        ? 'Project: ${task.project!.title}'
                        : 'General Project',
                    size: 12,
                    weight: FontWeight.w400,
                    color: ColorResource.gray,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      CustomImageView(
                        imagePath: AppImages.caledar,
                        height: 12,
                        width: 12,
                      ),
                      const SizedBox(width: 5),
                      CustomText(
                        task.updatedAt != null
                            ? 'Finished: ${task.updatedAt}'
                            : 'Finished',
                        size: 10,
                        weight: FontWeight.w500,
                        color: ColorResource.gray,
                      )
                    ],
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
