import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../bloc/manage/get_volunteer_list/get_volunteer_list_bloc.dart';
import '../bloc/manage/get_volunteer_list/get_volunteer_list_state.dart';
import '../model/volunteer.dart';
import '../model/volunteer_list_response.dart';
import 'volunteer_details_screen.dart';
import 'widget/app_colors.dart';

class VolunteerListScreen extends StatefulWidget {
  const VolunteerListScreen({Key? key}) : super(key: key);

  @override
  State<VolunteerListScreen> createState() => _VolunteerListScreenState();
}

class _VolunteerListScreenState extends State<VolunteerListScreen> {
  bool searchEnabled = false;
  String searchString = '';
  bool isLoading = true;
  List<Volunteer> volunteerList = [];
  RefreshController controller = RefreshController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  _init() async {
    context.read<GetVolunteerListBloc>().add(GetVolunteerListEvent());
    controller.refreshCompleted();
    setState(() {
      isLoading = false;
    });
  }

  late Volunteer selectedVolunteer;

  List<Volunteer> get filteredVolunteers {
    return volunteerList
        .where((v) =>
            v.name.toLowerCase().contains(searchString.toLowerCase()) ||
            v.mobile.toLowerCase().contains(searchString.toLowerCase()))
        .toList();
  }

  void setVolunteer(Volunteer v) {
    int index = volunteerList.indexWhere((element) => element.id == v.id);
    if (index != -1) {
      volunteerList[index] = v;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: searchEnabled
              ? TextField(
                  autofocus: true,
                  style: TextStyle(color: white),
                  onChanged: (val) {
                    setState(() {
                      searchString = val;
                    });
                  },
                )
              : Text('Volunteers'),
          backgroundColor: green,
          actions: [
            IconButton(
                onPressed: () {
                  setState(() {
                    searchEnabled = !searchEnabled;
                    if (!searchEnabled) searchString = '';
                  });
                },
                icon: Icon(
                  !searchEnabled ? Icons.search : Icons.clear,
                  color: white,
                ))
          ],
        ),
        body: BlocBuilder<GetVolunteerListBloc, GetVolunteerListState>(
          builder: (context, state) {
            if (state.status == VolunteerListStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state.status == VolunteerListStatus.success) {
              volunteerList = state.volunteerList;
            } else if (state.status == VolunteerListStatus.error) {
              return Center(
                child: Text(state.errorMsg.isNotEmpty
                    ? state.errorMsg
                    : 'Error fetching volunteer details'),
              );
            }
      
            return SmartRefresher(
              controller: controller,
              onRefresh: () {
                setState(() {
                  isLoading = true;
                });
                _init();
              },
              child: Column(
                children: [
                  if (searchString != '')
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      width: double.maxFinite,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${filteredVolunteers.length} results for ${searchString}'),
                          Divider(
                            height: 1,
                          )
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView.separated(
                      controller: ScrollController(),
                      itemCount: filteredVolunteers.length,
                      padding: const EdgeInsets.all(10),
                      separatorBuilder: (_, __) {
                        return SizedBox(
                          height: 10,
                        );
                      },
                      itemBuilder: (context, index) {
                        final vol = filteredVolunteers[index];
                        return _VolunteerTile(
                          v: vol,
                          onTap: () async {
                            if (searchEnabled) {
                              setState(() {
                                searchEnabled = false;
                                searchString = '';
                              });
                            }
                          
                            log('${vol.id.toString()} selected');
                          
                            final updatedVolunteer =
                                await Navigator.push<Volunteer>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    VolunteerDetailsScreen(volunteer: vol),
                              ),
                            );
                          
                            if (updatedVolunteer != null) {
                              setState(() {
                                setVolunteer(
                                    updatedVolunteer); // ✅ update only that volunteer in list
                              });
                            }
                          },
                        );
                      },
                    ),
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

class _VolunteerTile extends StatelessWidget {
  const _VolunteerTile({
    Key? key,
    required this.v,
    required this.onTap,
  }) : super(key: key);

  final Volunteer v;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  v.name,
                  style: TextStyle(fontSize: 20),
                ),
                Text.rich(TextSpan(style: TextStyle(fontSize: 20), children: [
                  TextSpan(
                    style: TextStyle(color: Color(0xff009746)),
                    children: [
                      TextSpan(text: 'S'),
                      TextSpan(text: ' '),
                      TextSpan(text: v.singleEntryBalance.toString()),
                    ],
                  ),
                  TextSpan(text: ' | '),
                  TextSpan(
                    style: TextStyle(color: Color(0xffAF8002)),
                    children: [
                      TextSpan(text: 'M'),
                      TextSpan(text: ' '),
                      TextSpan(text: v.multiEntryBalance.toString()),
                    ],
                  ),
                  TextSpan(text: ' | '),
                  TextSpan(
                      style: TextStyle(color: Color(0xff7A2E0D)),
                      children: [
                        TextSpan(text: 'E'),
                        TextSpan(text: ' '),
                        TextSpan(text: v.exhBadgeBalance.toString()),
                      ]),
                ])),
              ],
            ),
            Text(
              v.totalBalance.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }
}
