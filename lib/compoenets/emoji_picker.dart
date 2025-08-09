import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';

class CustomEmojiPicker extends StatelessWidget {
  final void Function(String emoji) onEmojiSelected;
  final bool isVisible;

  const CustomEmojiPicker({
    super.key,
    required this.onEmojiSelected,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !isVisible,
      child: SizedBox(
        height: 250,
        child: EmojiPicker(
          onEmojiSelected: (category, emoji) {
            onEmojiSelected(emoji.emoji);
          },
          config: Config(
            columns: 7,
            emojiSizeMax: 32,
            bgColor: Theme.of(context).scaffoldBackgroundColor,
            indicatorColor: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
