import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:welcome_flutter/bloc/manage/volunteer_details/bloc/volunteer_details_bloc.dart'
    show VolunteerDetailsBloc;
import 'package:welcome_flutter/bloc/web_image_picker/web_image_picker_bloc.dart';

import 'bloc/disconnect/disconnect_bloc.dart';
import 'bloc/event_details/event_details_bloc.dart';
import 'bloc/exit_scan/exit_scan_bloc.dart';
import 'bloc/image_picker/image_picker_bloc.dart';
import 'bloc/issue_online_badge/issue_online_badge_bloc.dart';
import 'bloc/issue_onsite_badge/issue_onsite_badge_bloc.dart';
import 'bloc/login/login_bloc.dart';
import 'bloc/manage/badge_log/volunteer_badge_action_bloc.dart';
import 'bloc/manage/get_volunteer_list/get_volunteer_list_bloc.dart';
import 'bloc/markAttended/mark_attended_bloc.dart';
import 'bloc/onsite_data_entry/data_entry_bloc.dart';
import 'bloc/profile_details/profile_details_bloc.dart';
import 'bloc/scan_badge/scan_badge_bloc.dart';
import 'bloc/scan_ticket/scan_ticket_bloc.dart';
import 'bloc/support/support_bloc.dart';
import 'bloc/upgrade_ticket/upgrade_ticket_bloc.dart';
import 'service/event_details/event_details_api.dart';
import 'service/event_details/event_details_api_service.dart';
import 'service/issue_badge/issue_badge_api.dart';
import 'service/issue_badge/issue_badge_api_service.dart';
import 'service/login/login_api.dart';
import 'service/login/login_api_service.dart';
import 'service/manage/manage_api.dart';
import 'service/manage/manage_api_service.dart';
import 'ui/AuthWrapper.dart';

GetIt getIt = GetIt.instance;

void main() {
  servicesLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => LoginBloc(apiService: getIt())
            ..add(AppStarted()), // 🔹 Trigger AppStarted
        ),
        BlocProvider(create: (_) => EventDetailsBloc(apiService: getIt())),
        BlocProvider(create: (_) => ProfileDetailsBloc(apiService: getIt())),
        BlocProvider(create: (_) => IssueOnsiteBadgeBloc(apiService: getIt())),
        BlocProvider(create: (_) => ScanTicketBloc(apiService: getIt())),
        BlocProvider(create: (_) => ScanBadgeBloc(apiService: getIt())),
        BlocProvider(create: (_) => ExitScanBloc(apiService: getIt())),
        BlocProvider(create: (_) => DisconnectBloc(apiService: getIt())),
        BlocProvider(create: (_) => IssueOnlineBadgeBloc(apiService: getIt())),
        BlocProvider(create: (_) => MarkAttendedBloc(apiService: getIt())),
        BlocProvider(create: (_) => DataEntryBloc()),
        BlocProvider(
            create: (_) => VolunteerBadgeActionBloc(apiService: getIt())),
        BlocProvider(create: (_) => VolunteerDetailsBloc(apiService: getIt())),
        BlocProvider(create: (_) => GetVolunteerListBloc(apiService: getIt())),
        BlocProvider(create: (_) => ImageBloc()),
        BlocProvider(create: (_) => SupportBloc(apiService: getIt())),
        BlocProvider(create: (_) => UpgradeTicketBloc(apiService: getIt())),
        BlocProvider(create: (_) => WebImagePickerBloc()),
      ],
      child: MaterialApp(
        title: 'Kisan',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: AuthWrapper(), // 🔹 Use AuthWrapper instead of LoginScreen
      ),
    );
  }
}

void servicesLocator() {
  getIt.registerLazySingleton<ApiService>(() => Apis());
  getIt.registerLazySingleton<EventDetailsApiService>(() => EventDetailsApi());
  getIt.registerLazySingleton<IssueBadgeApiService>(() => IssueBadgeApi());
  getIt.registerLazySingleton<ManageApiService>(() => ManageApi());
}
