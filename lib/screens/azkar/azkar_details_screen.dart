import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/azkar_model.dart';

class AzkarDetailsScreen extends StatefulWidget {
  final String categoryName;
  final List<ZikrItem> azkarList;

  const AzkarDetailsScreen({
    super.key,
    required this.categoryName,
    required this.azkarList,
  });

  @override
  State<AzkarDetailsScreen> createState() => _AzkarDetailsScreenState();
}

class _AzkarDetailsScreenState extends State<AzkarDetailsScreen> {
  late List<int> _counters;

  @override
  void initState() {
    super.initState();
    _counters = widget.azkarList.map((item) {
      return int.tryParse(item.count) ?? 1;
    }).toList();
  }

  void _decrementCounter(int index) {
    if (_counters[index] > 0) {
      setState(() {
        _counters[index]--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.categoryName),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: widget.azkarList.length,
          itemBuilder: (context, index) {
            final item = widget.azkarList[index];
            final currentCount = _counters[index];
            final isDone = currentCount == 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDone ? Colors.green.withValues(alpha: 0.15) : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDone ? Colors.green : AppColors.primary.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    item.content,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      height: 1.8,
                      fontFamily: 'Janna',
                    ),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      item.description,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontFamily: 'Janna',
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (item.reference.isNotEmpty)
                        Flexible(
                          child: Text(
                            item.reference,
                            style: TextStyle(
                              color: AppColors.textGray.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        const SizedBox(),
                      ElevatedButton(
                        onPressed: isDone ? null : () => _decrementCounter(index),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDone ? Colors.green : AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        ),
                        child: Text(
                          isDone ? 'مكتمل ✓' : 'التكرار: $currentCount',
                          style: TextStyle(
                            color: isDone ? AppColors.white : AppColors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Janna',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
