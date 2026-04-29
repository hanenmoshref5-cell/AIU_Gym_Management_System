import 'package:get/get.dart';

// Auth
import '../screens/auth/login_screen.dart';
import '../screens/auth/change_password_screen.dart';

// Dashboard
import '../screens/dashboard/dashboard_screen.dart';

// Members
import '../screens/members/members_list_screen.dart';
import '../screens/members/add_member_screen.dart';
import '../screens/members/member_details_screen.dart';
import '../screens/members/edit_member_screen.dart';

// Memberships
import '../screens/memberships/memberships_list_screen.dart';
import '../screens/memberships/add_membership_screen.dart';
import '../screens/memberships/renew_membership_screen.dart';
import '../screens/memberships/cancel_membership_screen.dart';

// Payments
import '../screens/payments/payments_list_screen.dart';
import '../screens/payments/add_payment_screen.dart';
import '../screens/payments/payment_receipt_screen.dart';

// Attendance
import '../screens/attendance/check_in_out_screen.dart';
import '../screens/attendance/attendance_history_screen.dart';
import '../screens/attendance/member_attendance_screen.dart';

// Coaches
import '../screens/coaches/coaches_list_screen.dart';
import '../screens/coaches/add_coach_screen.dart';

// Training
import '../screens/training/training_sessions_screen.dart';
import '../screens/training/add_training_session_screen.dart';

// Search
import '../screens/search/advanced_search_screen.dart';

class AppRoutes {
  AppRoutes._();

  // ── Route Names ───────────────────────────────────────────────
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String dashboard = '/dashboard';

  static const String membersList = '/members';
  static const String addMember = '/members/add';
  static const String memberDetails = '/members/details';
  static const String editMember = '/members/edit';

  static const String membershipsList = '/memberships';
  static const String addMembership = '/memberships/add';
  static const String renewMembership = '/memberships/renew';
  static const String cancelMembership = '/memberships/cancel';

  static const String paymentsList = '/payments';
  static const String addPayment = '/payments/add';
  static const String paymentReceipt = '/payments/receipt';

  static const String checkInOut = '/attendance/check';
  static const String attendanceHistory = '/attendance/history';
  static const String memberAttendance = '/attendance/member';

  static const String coachesList = '/coaches';
  static const String addCoach = '/coaches/add';

  static const String trainingSessions = '/training';
  static const String addTrainingSession = '/training/add';

  static const String advancedSearch = '/search';

  // ── GetX Pages ────────────────────────────────────────────────
  static final List<GetPage> pages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: changePassword, page: () => const ChangePasswordScreen()),
    GetPage(name: dashboard, page: () => const DashboardScreen()),
    GetPage(name: membersList, page: () => const MembersListScreen()),
    GetPage(name: addMember, page: () => const AddMemberScreen()),
    GetPage(name: memberDetails, page: () => const MemberDetailsScreen()),
    GetPage(name: editMember, page: () => const EditMemberScreen()),
    GetPage(name: membershipsList, page: () => const MembershipsListScreen()),
    GetPage(name: addMembership, page: () => const AddMembershipScreen()),
    GetPage(name: renewMembership, page: () => const RenewMembershipScreen()),
    GetPage(name: cancelMembership, page: () => const CancelMembershipScreen()),
    GetPage(name: paymentsList, page: () => const PaymentsListScreen()),
    GetPage(name: addPayment, page: () => const AddPaymentScreen()),
    GetPage(name: paymentReceipt, page: () => const PaymentReceiptScreen()),
    GetPage(name: checkInOut, page: () => const CheckInOutScreen()),
    GetPage(
        name: attendanceHistory, page: () => const AttendanceHistoryScreen()),
    GetPage(name: memberAttendance, page: () => const MemberAttendanceScreen()),
    GetPage(name: coachesList, page: () => const CoachesListScreen()),
    GetPage(name: addCoach, page: () => const AddCoachScreen()),
    GetPage(name: trainingSessions, page: () => const TrainingSessionsScreen()),
    GetPage(
        name: addTrainingSession, page: () => const AddTrainingSessionScreen()),
    GetPage(name: advancedSearch, page: () => const AdvancedSearchScreen()),
  ];
}
