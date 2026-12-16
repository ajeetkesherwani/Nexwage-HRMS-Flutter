import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import '../../../widget/three_dot_loader.dart';
import '../model/task_model.dart';
import '../provider/taskProvider.dart';


class ToDoScreen extends StatefulWidget {
  const ToDoScreen({super.key});

  @override
  State<ToDoScreen> createState() => _ToDoScreenState();
}

class _ToDoScreenState extends State<ToDoScreen> {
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
              "No tasks found",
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
                child: toDoCard(task, provider),
              );
            },
          ),
        );
      },
    );
  }

  Widget toDoCard(Data task, TaskProvider provider) {
    final isPrimary = task.isPrimary ?? false;

    return Container(
      padding: const EdgeInsets.all(15),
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
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomText(
                  task.taskName ?? 'No Title',
                  size: 14,
                  weight: FontWeight.w700,
                  color: ColorResource.black,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isPrimary
                      ? ColorResource.redBackground
                      : ColorResource.searchBar,
                ),
                child: CustomText(
                  isPrimary ? 'HIGH' : 'NORMAL',
                  size: 10,
                  weight: FontWeight.w700,
                  color: isPrimary ? ColorResource.red : ColorResource.gray,
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              iconTitle(
                image: AppImages.caledar,
                title: task.endDate != null ? 'Due ${task.endDate}' : 'No Due Date',
              ),
              iconTitle(
                image: AppImages.personImage,
                title: task.project?.title ?? 'General',
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: ColorResource.searchBar),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                task.taskStatus?.toUpperCase() ?? 'PENDING',
                size: 10,
                weight: FontWeight.w500,
                color: ColorResource.grayText,
              ),
              GestureDetector(
                onTap: () {
                  if (task.id != null) {
                    provider.updateTaskStatus(
                      taskId: task.id!,
                      taskStatus: 'ongoing',
                     // taskProgress: 10,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: ColorResource.button1,
                  ),
                  child: const CustomText(
                    'Start',
                    size: 12,
                    weight: FontWeight.w700,
                    color: ColorResource.white,
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget iconTitle({required String image, required String title}) {
    return Row(
      children: [
        CustomImageView(
          imagePath: image,
          height: 12,
          width: 12,
          fit: BoxFit.cover,
        ),
        const SizedBox(width: 5),
        CustomText(
          title,
          size: 10,
          weight: FontWeight.w400,
          color: ColorResource.gray,
        )
      ],
    );
  }
}