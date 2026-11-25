import 'package:dukan_scan/providers/ai_report_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/ai_page_middle_box.dart';
import 'package:dukan_scan/widgets/ai_page_row%20wise_top_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _questionController = TextEditingController();

  final _periods = const [
    {'label': '7 Din', 'days': 7},
    {'label': '15 Din', 'days': 15},
    {'label': '30 Din', 'days': 30},
  ];

  final List<String> _quickPrompts = const [
    'Sab se zyada kya bika?',
    'Kaunsa maal khatam ho raha hai?',
    'Aaj ki order list bana dein',
    'Sab se kam kya bika?',
    'Sale barhane ka mashwara dein',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AiReportProvider>();
      if (provider.reportText.isEmpty && !provider.isLoading) {
        provider.fetchReport(days: 7);
      }
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _askQuestion(AiReportProvider provider, [String? preset]) {
    final text = (preset ?? _questionController.text).trim();
    if (text.isEmpty || provider.isLoading) return;
    _questionController.clear();
    FocusScope.of(context).unfocus();
    provider.fetchReport(days: provider.selectedDays, question: text);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);
    final provider = context.watch<AiReportProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20.w,
              MediaQuery.of(context).padding.top + 14.h,
              20.w,
              18.h,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF0C7A43),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24.r),
              ),
            ),
            child: Center(
              child: SizedBox(
                width: isTablet ? 520.w : double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AiPageRowWiseData(provider: provider),

                    SizedBox(height: 18.h),
                    Row(
                      children: _periods.map((item) {
                        final int days = item['days'] as int;
                        final bool isSelected = provider.selectedDays == days;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: GestureDetector(
                              onTap: provider.isLoading
                                  ? null
                                  : () => provider.fetchReport(days: days),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFE5A922)
                                      : Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  item['label'] as String,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF1E293B)
                                        : Colors.white,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          AiPageMiddleBox(provider: provider),

          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            color: const Color(0xFFF8F4EA),
            child: Center(
              child: SizedBox(
                width: isTablet ? 520.w : double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 34.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _quickPrompts.length,
                        separatorBuilder: (_, _) => SizedBox(width: 8.w),
                        itemBuilder: (_, index) {
                          final q = _quickPrompts[index];
                          return ActionChip(
                            label: Text(
                              q,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0C7A43),
                              ),
                            ),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: const Color(0xFF0C7A43)
                                  .withValues(alpha: 0.35),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            onPressed: () => _askQuestion(provider, q),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            style: TextStyle(
                              fontSize: ScreenResponsive.getValue(
                                context,
                                mobile: 15.sp,
                                tablet: 22.sp,
                              ),
                            ),
                            controller: _questionController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _askQuestion(provider),
                            decoration: InputDecoration(
                              hintText: 'Munshi AI se kuch poochein...',
                              hintStyle: TextStyle(
                                fontSize: 14.sp,
                                color: const Color(0xFF94A3B8),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 13.h,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0C7A43),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        SizedBox(
                          height: 48.h,
                          width: 48.h,
                          child: ElevatedButton(
                            onPressed: provider.isLoading
                                ? null
                                : () => _askQuestion(provider),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              backgroundColor: const Color(0xFF0C7A43),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            child: Icon(Icons.send_rounded, size: 20.sp),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
