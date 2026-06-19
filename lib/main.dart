import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/auth_service.dart';
import 'services/registration_service.dart';
import 'services/subject_service.dart';
import 'services/application_service.dart';
import 'services/notification_service.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/manage_curriculum_subject_registration/home_dashboard_screen.dart';
import 'screens/manage_curriculum_subject_registration/subject_list_screen.dart' 
    as curriculum_list;
import 'screens/manage_curriculum_subject_registration/reg_success_screen.dart';
import 'screens/manage_curriculum_subject_registration/reg_failed_screen.dart';
import 'screens/registered_subjects_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/manage_curriculum_subject_registration/registrar_dashboard.dart';
import 'screens/pusat_adab_dashboard_screen.dart';
import 'screens/treasury_dashboard_screen.dart';
import 'screens/curriculum_registration_screen.dart';
import 'screens/registrar_curriculum_management_screen.dart';
import 'screens/registrar_curriculum_applications_screen.dart';
import 'screens/manage_curriculum_subject_registration/notifications_screen.dart';
import 'screens/manage_curriculum_subject_registration/subject_details_screen.dart';
import 'screens/tuition_fee_screen.dart';
import 'screens/credit_claiming_screen.dart';
import 'screens/manage_curriculum_subject_registration/slot_warning_screen.dart';
import 'models/subject.dart';

// module adam
import 'screens/subject_registration/subject_list_screen.dart' as open_reg;
import 'screens/subject_registration/registered_subject.dart';
import 'screens/subject_registration/subject_detail_screen.dart' as my_detail;
import 'screens/subject_registration/reg_success_screen.dart' as my_success;
import 'screens/subject_registration/reg_failed_screen.dart' as my_failed;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService(isMockMode: false)),
        ChangeNotifierProvider(
          create: (_) => RegistrationService(isMockMode: false),
        ),
        ChangeNotifierProxyProvider<RegistrationService, SubjectService>(
          create: (context) =>
              SubjectService(context.read<RegistrationService>()),
          update: (_, registrationService, subjectService) =>
              subjectService!..updateRegistrationService(registrationService),
        ),
        ChangeNotifierProvider(create: (_) => ApplicationService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
      ],
      child: MaterialApp(
        title: 'VisionCore - UMPSA Student Portal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          // Color Scheme matching UMPSA corporate standards
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF003D7C), // Deep UMPSA Blue
            primary: const Color(0xFF003D7C),
            secondary: const Color(0xFF00ACB8), // Pacific Teal
            tertiary: const Color(0xFFFFA000), // Royal Gold
            surface: const Color(0xFFF5F7FA),
          ),
          textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
          appBarTheme: AppBarTheme(
            backgroundColor: const Color(0xFF003D7C),
            centerTitle: true,
            titleTextStyle: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // Always go to Login
        home: const LoginScreen(),

        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/dashboard': (context) => const HomeDashboardScreen(),
          '/open-registration': (context) => const open_reg.SubjectListScreen(),
          '/register-subjects': (context) => const open_reg.SubjectListScreen(),
          '/subject-list': (context) => const open_reg.SubjectListScreen(),
          '/registration-success': (context) => const RegSuccessScreen(),
          '/registration-failed': (context) => const RegFailedScreen(),
          '/registered-subjects': (context) => const RegisteredSubjectScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/registrar-dashboard': (context) => const RegistrarDashboardScreen(),
          '/pusat-adab-dashboard': (context) =>
              const PusatAdabDashboardScreen(),
          '/treasury-dashboard': (context) => const TreasuryDashboardScreen(),
          '/curriculum-subjects': (context) =>
              const CurriculumRegistrationScreen(),
          '/registrar-curriculum-registration': (context) =>
              const RegistrarCurriculumManagementScreen(),
          '/registrar-curriculum-applications': (context) =>
              const RegistrarCurriculumApplicationsScreen(),
          '/notification': (context) => const NotificationsScreen(),
          '/subject-detail': (context) => const SubjectDetailsScreen(),
          '/slot-warning': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            late Subject subject;
            if (args is Subject) {
              subject = args;
            } else if (args is SubjectModel) {
              subject = Subject(
                subjectId: args.subjectId,
                subjectCode: args.subjectCode,
                subjectName: args.subjectName,
                creditHour: args.creditHour,
                lecturer: args.lecturer,
                venue: args.venue,
                schedule: args.schedule,
                availableSlot: args.availableSlot,
                subjectStatus: args.status,
              );
            } else {
              throw ArgumentError(
                'Subject or SubjectModel required for slot warning route',
              );
            }
            return SlotWarningScreen(subject: subject);
          },
          '/tuition-fee': (context) => const TuitionFeeScreen(),
          '/credit-claiming': (context) => const CreditClaimingScreen(),
          '/my-registered-subjects': (context) => const RegisteredSubjectScreen(),
        },
      ),
    );
  }
}
