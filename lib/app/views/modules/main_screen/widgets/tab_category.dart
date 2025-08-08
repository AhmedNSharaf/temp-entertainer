import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:story_view/story_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../controllers/category_controller.dart';

class TopCategoryList extends StatelessWidget {
  TopCategoryList({super.key});

  final CategoryController controller = Get.put(CategoryController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.slidebarItems.isEmpty) {
        return const Center(child: Text('لا توجد بيانات حالياً'));
      }

      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.12,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: controller.slidebarItems.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final item = controller.slidebarItems[index];
            return GestureDetector(
              onTap: () {
                // مثال: عرض القصص أو التنقل
              },
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.orange[100],
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.blue[50],
                      backgroundImage: NetworkImage('http://194.164.201.35:5000${item.icon ?? ''}'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }
}

class CategoryStoriesScreen extends StatefulWidget {
  final List<String> categories;
  final List<List<Map<String, String>>> allStories;
  final int initialCategoryIndex;

  const CategoryStoriesScreen({
    super.key,
    required this.categories,
    required this.allStories,
    required this.initialCategoryIndex,
  });

  @override
  State<CategoryStoriesScreen> createState() => _CategoryStoriesScreenState();
}

class _CategoryStoriesScreenState extends State<CategoryStoriesScreen> {
  late int currentCategoryIndex;
  late StoryController _storyController;
  late PageController _pageController;

  List<Map<String, String>> get currentStories =>
      widget.allStories[currentCategoryIndex];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialCategoryIndex);
    currentCategoryIndex = widget.initialCategoryIndex;
    _storyController = StoryController();
  }

  void _showShareSheet(String storyText, String storyUrl) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: Colors.grey[900],
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Share Story',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ShareIconButton(
                    icon: Icons.facebook,
                    label: 'Facebook',
                    color: Color(0xFF1877F3),
                    onTap: () async {
                      final facebookUrl = Uri.encodeFull(
                        "https://www.facebook.com/sharer/sharer.php?u=$storyUrl",
                      );
                      if (await canLaunchUrl(Uri.parse(facebookUrl))) {
                        await launchUrl(
                          Uri.parse(facebookUrl),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 32),
                  _ShareIconButton(
                    icon: FontAwesomeIcons.whatsapp,
                    label: 'WhatsApp',
                    color: Color(0xFF25D366),
                    onTap: () async {
                      final whatsappUrl = Uri.encodeFull(
                        "https://wa.me/?text=$storyUrl",
                      );
                      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                        await launchUrl(
                          Uri.parse(whatsappUrl),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.white),
                title: const Text(
                  'Share via...',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Share.share(storyUrl),
              ),
              ListTile(
                leading: const Icon(Icons.link, color: Colors.white),
                title: const Text(
                  'Copy link',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: storyUrl));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _storyController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.categories.length,
              reverse: true,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                currentCategoryIndex = index;
                _storyController.play(); // لا تعمل dispose
                setState(() {});
              },
              itemBuilder: (context, index) {
                final stories = widget.allStories[index];
                return Container(
                  key: ValueKey(index),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(3.1416),
                    child: StoryView(
                      storyItems:
                          stories
                              .map(
                                (story) => StoryItem.pageImage(
                                  url: story['image']!,
                                  controller: _storyController,
                                  caption: null,
                                  imageFit: BoxFit.cover,
                                ),
                              )
                              .toList(),

                      controller: _storyController,
                      onComplete: () {
                        if (currentCategoryIndex <
                            widget.categories.length - 1) {
                          currentCategoryIndex++;
                          _pageController.animateToPage(
                            currentCategoryIndex,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn,
                          );
                          _storyController.play();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      onVerticalSwipeComplete: (direction) {
                        if (direction == Direction.down) {
                          Navigator.of(context).pop();
                        }
                      },
                      inline: false,
                      repeat: false,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 80,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.share,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () {
                          final story = currentStories.first;
                          _showShareSheet(
                            story['text'] ?? '',
                            story['image'] ?? '',
                          );
                        },
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      Text(
                        widget.categories[currentCategoryIndex],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                        ),
                      ),
                      const SizedBox(width: 8),

                      CircleAvatar(
                        backgroundColor: Colors.grey,
                        radius: 22,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 18,
                          child: Icon(
                            Icons.category,
                            color: Colors.blue,
                            size: 20,
                          ),
                        ),
                      ),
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

class _ShareIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareIconButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: CircleAvatar(
            backgroundColor: color,
            radius: 24,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
