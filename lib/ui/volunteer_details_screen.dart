import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../bloc/manage/badge_log/volunteer_badge_action_bloc.dart';
import '../bloc/manage/badge_log/volunteer_badge_action_state.dart';
import '../bloc/manage/get_volunteer_list/get_volunteer_list_bloc.dart';
import '../bloc/manage/get_volunteer_list/get_volunteer_list_state.dart';
import '../model/volunteer.dart';
import '../model/volunteer_log.dart';
import 'widget/app_colors.dart';

class VolunteerDetailsScreen extends StatefulWidget {
  final Volunteer volunteer;

  const VolunteerDetailsScreen({Key? key, required this.volunteer})
      : super(key: key);

  @override
  State<VolunteerDetailsScreen> createState() => _VolunteerDetailsScreenState();
}

class _VolunteerDetailsScreenState extends State<VolunteerDetailsScreen>
    with SingleTickerProviderStateMixin {
  BadgeAction selectedBadgeAction = BadgeAction.allot;

  late TabController tabController;
  late Volunteer _volunteer;

  bool get showPredefined {
    return selectedBadgeAction == BadgeAction.allot;
  }

  @override
  void initState() {
    super.initState();
    _volunteer = widget.volunteer;

    tabController = TabController(length: 2, vsync: this);

    tabController.addListener(() {
      if (tabController.index == 0) {
        selectedBadgeAction = BadgeAction.allot;
      } else {
        selectedBadgeAction = BadgeAction.collect;
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VolunteerBadgeActionBloc, VolunteerBadgeActionState>(
      builder: (context, state) {
        if (state.status == VolunteerBadgeStatus.loading) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (state.status == VolunteerBadgeStatus.error) {
          return Center(
            child: Text(state.errorMsg),
          );
        }
        if (state.status == VolunteerBadgeStatus.success &&
            state.updatedVolunteer != null &&
            state.updatedVolunteer!.userId == _volunteer.id) {
          _volunteer = Volunteer.fromVolResponse(state.updatedVolunteer!);
        }

        if (state.status == VolunteerBadgeStatus.failure) {
          return Center(
            child: Text('Something went wrong'),
          );
        }
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: AppBar(
                leading: InkWell(
                    onTap: () {
                      context
                          .read<GetVolunteerListBloc>()
                          .add(GetVolunteerListEvent());
                      Navigator.pop(context);
                    },
                    child: Icon(Icons.arrow_back)),
                backgroundColor: green,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _volunteer.totalBalance.toString(),
                          style: TextStyle(
                              fontSize: 25, fontWeight: FontWeight.bold),
                        ),
                        const Text('Balance')
                      ],
                    ),
                  ),
                ],
                bottom: TabBar(
                  controller: tabController,
                  tabs: const [
                    Tab(text: 'Allot Badges'),
                    Tab(text: 'Collect Balance'),
                  ],
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _volunteer.name,
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _volunteer.mobile,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                )),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    // badgeActionSelector(),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          BadgesActionWidget(
                            type: BadgeType.single,
                            allottedCount: _volunteer.singleEntryAllottedCount,
                            issuedCount: _volunteer.singleEntryIssuedCount,
                            collectedCount: _volunteer.singleEntryColledtedCount,
                            totalBalance: _volunteer.singleEntryBalance,
                            showCounts: showPredefined,
                            badgeAction: selectedBadgeAction,
                            userId: _volunteer.id,
                          ),
                          BadgesActionWidget(
                            type: BadgeType.multi,
                            allottedCount: _volunteer.multiEntryAllottedCount,
                            issuedCount: _volunteer.multiEntryIssuedCount,
                            collectedCount: _volunteer.multiEntryColledtedCount,
                            totalBalance: _volunteer.multiEntryBalance,
                            showCounts: showPredefined,
                            badgeAction: selectedBadgeAction,
                            userId: _volunteer.id,
                          ),
                          BadgesActionWidget(
                            type: BadgeType.exhibition,
                            allottedCount: _volunteer.exhBadgeAllottedCount,
                            issuedCount: _volunteer.exhBadgeIssuedCount,
                            collectedCount: _volunteer.exhBadgeColledtedCount,
                            totalBalance: _volunteer.exhBadgeBalance,
                            showCounts: showPredefined,
                            badgeAction: selectedBadgeAction,
                            userId: _volunteer.id,
                          ),
                        ],
                      ),
                    ),
                    LogWidget(
                      volunteer: _volunteer,
                      action: selectedBadgeAction,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class LogWidget extends StatefulWidget {
  LogWidget({
    Key? key,
    required this.volunteer,
    required this.action,
  }) : super(key: key);
  BadgeAction action;
  Volunteer volunteer;

  @override
  State<LogWidget> createState() => _LogWidgetState();
}

class _LogWidgetState extends State<LogWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Log of Badges ${widget.action == BadgeAction.allot ? 'allotted' : 'collected'}.',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        SizedBox(height: 10),
        //logsWidget(),
      ],
    );
  }

  // Widget logsWidget() {
  //   late List<VolunteerLog> vlog;
  //   if (widget.action == BadgeAction.allot) {
  //     vlog = volunteer.allottedLog;
  //   } else {
  //     vlog = provider.collectedLog;
  //   }
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: vlog
  //         .map((e) =>
  //             logTile(Log(title: e.makeSentence, subtitle: e.timeString)))
  //         .toList(),
  //   );
  // }

  Widget logTile(Log l) {
    final greyColor = Color(0xff707070);

    return Container(
      width: double.maxFinite,
      margin: EdgeInsets.only(bottom: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 5.0),
          child: CircleAvatar(
            backgroundColor: greyColor,
            radius: 5,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.title,
              style: TextStyle(
                color: greyColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              l.subtitle,
              style: TextStyle(color: greyColor),
            ),
          ],
        )),
      ]),
    );
  }
}

class Log {
  final String title;
  final String subtitle;
  Log({
    required this.title,
    required this.subtitle,
  });
}

class BadgesActionWidget extends StatelessWidget {
  BadgesActionWidget({
    Key? key,
    required this.type,
    required this.allottedCount,
    required this.issuedCount,
    required this.collectedCount,
    required this.totalBalance,
    required this.showCounts,
    required this.badgeAction,
    required this.userId,
  }) : super(key: key);

  final BadgeType type;

  final int allottedCount;
  final int issuedCount;
  final int collectedCount;
  final int totalBalance;
  final bool showCounts;
  final BadgeAction badgeAction;
  final int userId;

  final TextEditingController controller = TextEditingController();

  String get title {
    switch (type) {
      case BadgeType.single:
        return 'Single Entry Badges';
      case BadgeType.multi:
        return 'Multi Entry Badges';
      case BadgeType.exhibition:
        return 'Exhibitor Badges';
      case BadgeType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  Color get darkColor {
    switch (type) {
      case BadgeType.single:
        return Color(0xff009746);
      case BadgeType.multi:
        return Color(0xffAF8002);
      case BadgeType.exhibition:
        return Color(0xff7A2E0D);
      case BadgeType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  Color get lightColor {
    switch (type) {
      case BadgeType.single:
        return Color(0xffEFFFF6);
      case BadgeType.multi:
        return Color(0xffFFF4D6);
      case BadgeType.exhibition:
        return Color(0xffFFEEE6);
      case BadgeType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: Color(0xff707070),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(
              width: 20,
            ),
            Text(
              totalBalance.toString(),
              style: TextStyle(
                color: darkColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 5,
        ),
        if (badgeAction == BadgeAction.collect)
          Container(
            color: lightColor,
            width: double.maxFinite,
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                countWidget(count: allottedCount, title: 'Allotted'),
                countWidget(count: issuedCount, title: 'Issued'),
                countWidget(count: collectedCount, title: 'Collected'),
              ],
            ),
          ),
        SizedBox(
          height: 5,
        ),
        Row(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (val) {
                    int? count = int.tryParse(val ?? '');

                    if (count == null) {
                      return 'Count should not be empty';
                    }

                    if (count == 0) {
                      return 'Count should be more than 0';
                    }

                    if (badgeAction == BadgeAction.collect &&
                        count > totalBalance) {
                      return 'Collect count exceeds balance : ${totalBalance}';
                    }

                    if (badgeAction == BadgeAction.allot && count > 1000) {
                      return 'Max limit : 1000';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            SizedBox(width: 5),
            InkWell(
              onTap: () async {
                FocusScope.of(context).unfocus();
                if (_formKey.currentState!.validate()) {
                  final accepted = await showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                            title: Text('Are you sure?'),
                            content: Text.rich(TextSpan(
                              children: [
                                TextSpan(
                                    text: badgeAction == BadgeAction.allot
                                        ? 'Allot'
                                        : 'Collect'),
                                TextSpan(text: ' '),
                                TextSpan(
                                    text: '${controller.text}',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                TextSpan(text: ' '),
                                TextSpan(text: 'Badges?'),
                              ],
                            )),
                            actions: [
                              TextButton(
                                  onPressed: () {
                                    Navigator.pop(context, false);
                                  },
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(color: Colors.black),
                                  )),
                              ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context, true);
                                  },
                                  child: Text('Yes'))
                            ],
                          ));

                  if (accepted == true) {
                    onSubmit(context, userId);
                  }
                }
              },
              child: Container(
                color: darkColor,
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.check,
                  color: white,
                  size: 30,
                ),
              ),
            )
          ],
        ),
        if (showCounts)
          PredefinedCount(
            lightColor: lightColor,
            darkColor: darkColor,
            onTap: (val) {
              controller.text = val.toString();
            },
          ),
        SizedBox(height: 5),
        Divider(height: 2),
        SizedBox(height: 10),
      ],
    );
  }

  void onSubmit(BuildContext context, int userId) {
    final int? count = int.tryParse(controller.text);
    if (count != null && count != 0) {
      context.read<VolunteerBadgeActionBloc>().add(
            VolunteerBadgeActionEvent(
              userId: userId,
              badgeAction: badgeAction,
              badgeType: type,
              count: count,
            ),
          );
      controller.clear();
    }
  }

  Widget countWidget({
    required int count,
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              color: darkColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }
}

class PredefinedCount extends StatelessWidget {
  const PredefinedCount({
    Key? key,
    required this.lightColor,
    required this.darkColor,
    required this.onTap,
  }) : super(key: key);

  static const values = [100, 200, 500, 1000];

  final Color lightColor;
  final Color darkColor;

  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 5,
      children: values.map((e) {
        return ActionChip(
          onPressed: () {
            onTap(e);
          },
          label: Text(e.toString()),
          backgroundColor: lightColor,
          side: BorderSide(
            width: 1,
            color: darkColor,
          ),
        );
      }).toList(),
    );
  }
}
