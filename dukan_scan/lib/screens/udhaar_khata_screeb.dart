import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/customer_list_cards.dart';
import 'package:dukan_scan/widgets/udhaar_custom_sheet.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class UdhaarKhataScreeb extends StatelessWidget {
  final String shopName;

  const UdhaarKhataScreeb({super.key, this.shopName = 'DukaanScan Store'});

  static const Color _green = Color(0xFF0C7A43);
  static const Color _cream = Color(0xFFFAF8F2);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UdhaarProvider>();
    final customers = provider.filteredCustomers;
    final bool isTablet = ScreenResponsive.isTablet(context);

    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: isTablet ? 640.0 : double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ScreenResponsive.getValue(
                  context,
                  mobile: 18.w,
                  tablet: 28.0,
                ),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: ScreenResponsive.getValue(
                      context,
                      mobile: 14.h,
                      tablet: 20.0,
                    ),
                  ),
                  Row(
                    children: [
                      if (Navigator.canPop(context))
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: _green,
                            size: ScreenResponsive.getValue(
                              context,
                              mobile: 20.sp,
                              tablet: 24.0,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          'Udhaar Khata',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: ScreenResponsive.getValue(
                              context,
                              mobile: 22.sp,
                              tablet: 28.0,
                            ),
                            fontWeight: FontWeight.w900,
                            color: _green,
                          ),
                        ),
                      ),
                      if (Navigator.canPop(context))
                        SizedBox(
                          width: ScreenResponsive.getValue(
                            context,
                            mobile: 40.w,
                            tablet: 48.0,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(
                    height: ScreenResponsive.getValue(
                      context,
                      mobile: 14.h,
                      tablet: 20.0,
                    ),
                  ),
                  TextField(
                    onChanged: provider.setSearchQuery,
                    style: TextStyle(
                      fontSize: ScreenResponsive.getValue(
                        context,
                        mobile: 14.sp,
                        tablet: 16.0,
                      ),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search customer...',
                      hintStyle: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: ScreenResponsive.getValue(
                          context,
                          mobile: 13.5.sp,
                          tablet: 16.0,
                        ),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: const Color(0xFF94A3B8),
                        size: ScreenResponsive.getValue(
                          context,
                          mobile: 22.sp,
                          tablet: 26.0,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: ScreenResponsive.getValue(
                          context,
                          mobile: 12.h,
                          tablet: 16.0,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: ScreenResponsive.getValue(
                      context,
                      mobile: 12.h,
                      tablet: 16.0,
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        padding: EdgeInsets.symmetric(
                          vertical: ScreenResponsive.getValue(
                            context,
                            mobile: 14.h,
                            tablet: 18.0,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                      ),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const AddCustomerSheet(),
                        );
                      },
                      icon: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: ScreenResponsive.getValue(
                          context,
                          mobile: 20.sp,
                          tablet: 24.0,
                        ),
                      ),
                      label: Text(
                        'Add Customer Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: ScreenResponsive.getValue(
                            context,
                            mobile: 14.5.sp,
                            tablet: 17.5,
                          ),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: ScreenResponsive.getValue(
                      context,
                      mobile: 14.h,
                      tablet: 18.0,
                    ),
                  ),
                  Expanded(
                    child: provider.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(color: _green),
                          )
                        : customers.isEmpty
                        ? Center(
                            child: Text(
                              'No customers found',
                              style: TextStyle(
                                color: const Color(0xFF64748B),
                                fontSize: ScreenResponsive.getValue(
                                  context,
                                  mobile: 14.sp,
                                  tablet: 17.0,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.only(
                              bottom: ScreenResponsive.getValue(
                                context,
                                mobile: 24.h,
                                tablet: 32.0,
                              ),
                            ),
                            itemCount: customers.length,
                            separatorBuilder: (_, _) => SizedBox(
                              height: ScreenResponsive.getValue(
                                context,
                                mobile: 10.h,
                                tablet: 14.0,
                              ),
                            ),
                            itemBuilder: (context, index) {
                              return CustomerListCards(
                                customer: customers[index],
                                shopName: shopName,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
