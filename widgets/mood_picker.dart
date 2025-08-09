import 'package:flutter/material.dart';

typedef MoodChanged = void Function(int mood);

class MoodPicker extends StatelessWidget {
  final int selected;
  final MoodChanged onChanged;
  final List<String> emojis;
  final double size;

  const MoodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.emojis = const ['😃', '🙂', '😐', '☹️', '😢'],
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(emojis.length, (index) {
        final isSelected = index == selected;
        return GestureDetector(
          onTap: () => onChanged(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: EdgeInsets.all(isSelected ? 6 : 4),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedScale(
              scale: isSelected ? 1.18 : 1.0,
              duration: const Duration(milliseconds: 240),
              child: SizedBox(
                width: size,
                height: size,
                child: Center(
                  child: Text(
                    emojis[index],
                    style: TextStyle(fontSize: size * 0.6),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
