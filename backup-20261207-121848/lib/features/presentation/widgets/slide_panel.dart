import 'package:flutter/material.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/models/slide_model.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../widgets/presentation/slide_thumbnail.dart';

class SlidePanel extends StatelessWidget {
  final List<SlideModel> slides;
  final int currentIndex;
  final int? aiSuggestedNumber;
  final ValueChanged<int> onSelect;

  const SlidePanel({
    super.key,
    required this.slides,
    required this.currentIndex,
    required this.onSelect,
    this.aiSuggestedNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text('Slides', style: AppTextStyles.subheading(color: context.textPrimaryColor)),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: slides.length,
            itemBuilder: (context, i) {
              final slide = slides[i];
              return SlideThumbnail(
                slide: slide,
                isCurrent: i == currentIndex,
                isAiSuggested: aiSuggestedNumber == slide.number,
                onTap: () => onSelect(i),
              );
            },
          ),
        ),
      ],
    );
  }
}
