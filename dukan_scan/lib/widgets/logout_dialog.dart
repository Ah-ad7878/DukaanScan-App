import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: const Text('Logout'),
      content: const Text(
        'Kya aap apni dukan ka account logout karna chahte hain?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            final homeProvider = context.read<HomeScreenProvider>();
            final navigator = Navigator.of(context, rootNavigator: true);

            navigator.pop();
            homeProvider.cancelStreams(resetData: true);
            await FirebaseAuth.instance.signOut();

            navigator.pushNamedAndRemoveUntil(
              NavigatorClass.loginScreenRouteName,
              (route) => false,
            );
          },
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}
