import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import '../../../widget/three_dot_loader.dart';
import '../model/task_model.dart';
import '../provider/taskProvider.dart';

class InProgressScreen extends StatefulWidget {
  const InProgressScreen({super.key});

  @override
  State<InProgressScreen> createState() => _InProgressScreenState();
}

class _InProgressScreenState extends State<InProgressScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, double> _localProgress = {};
  final Set<int> _updatingTaskIds = {};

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
              "No tasks in progress",
              size: 14,
              color: ColorResource.grayText,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => provider.getTaskApi(isRefresh: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    'Active Projects (${provider.taskModel?.meta?.total ?? provider.taskList.length})',
                    size: 16,
                    weight: FontWeight.w700,
                    color: ColorResource.black,
                  ),
                  CustomText(
                    'Page ${provider.currentPage} of ${provider.lastPage}',
                    size: 12,
                    weight: FontWeight.w400,
                    color: ColorResource.gray,
                  )
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: provider.taskList.length + (provider.loadingMore ? 1 : 0),
                  padding: const EdgeInsets.only(bottom: 15),
                  itemBuilder: (context, index) {
                    if (index == provider.taskList.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final task = provider.taskList[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: inProgressCard(task, provider),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget inProgressCard(Data task, TaskProvider provider) {
    final taskId = task.id ?? 0;
    final double initialProgress = ((task.taskProgress ?? 0) / 100).clamp(0.0, 1.0);
    final double progressValue = _localProgress[taskId] ?? initialProgress;
    final int progressPercent = (progressValue * 100).round();
    final bool isCompleted = progressPercent >= 100;
    final bool isUpdating = _updatingTaskIds.contains(taskId);
    final isPrimary = task.isPrimary ?? false;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: ColorResource.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(12),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomImageView(
            imagePath: AppImages.onbording2,
            width: double.infinity,
            height: 120,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isPrimary) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: ColorResource.redBackground,
                        ),
                        child: const CustomText(
                          'HIGH PRIORITY',
                          size: 10,
                          weight: FontWeight.w700,
                          color: ColorResource.red,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: ColorResource.searchBar,
                      ),
                      child: CustomText(
                        task.endDate != null ? 'DUE ${task.endDate}' : 'NO DUE DATE',
                        size: 10,
                        weight: FontWeight.w700,
                        color: ColorResource.gray,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 10),
                CustomText(
                  task.taskName ?? 'Task Name',
                  size: 16,
                  weight: FontWeight.w700,
                  color: ColorResource.black,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    CustomImageView(
                      imagePath: AppImages.personImage,
                      height: 15,
                      width: 15,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(width: 5),
                    CustomText(
                      'Project: ${task.project?.title ?? "General"}',
                      size: 12,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    )
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      'Progress',
                      size: 12,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    CustomText(
                      '$progressPercent%',
                      size: 12,
                      weight: FontWeight.w700,
                      color: isCompleted ? ColorResource.green : ColorResource.button1,
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                    activeTrackColor: isCompleted ? ColorResource.green : ColorResource.button1,
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: isCompleted ? ColorResource.green : ColorResource.button1,
                  ),
                  child: Slider(
                    value: progressValue,
                    min: 0.0,
                    max: 1.0,
                    onChanged: isUpdating
                        ? null
                        : (val) {
                      setState(() {
                        _localProgress[taskId] = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),

                CommonAppButton(
                  text: isCompleted ? "Complete" : "Save Progress",
                  isLoading: isUpdating,
                  backgroundColor1: isCompleted ? ColorResource.green : ColorResource.button1,
                  backgroundColor2: isCompleted ? ColorResource.green : ColorResource.button2,
                  onPressed: () async {
                    if (task.id == null) return;

                    setState(() {
                      _updatingTaskIds.add(taskId);
                    });

                    try {
                      await provider.updateTaskStatus(
                        taskId: task.id!,
                        taskStatus: isCompleted ? 'completed' : 'ongoing',
                        taskProgress: progressPercent,
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          _updatingTaskIds.remove(taskId);
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}