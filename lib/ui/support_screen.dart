import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../bloc/support/support_bloc.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import '../model/ticket_data.dart' show TicketData;
import 'ticket_details.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, this.mobileNumber});

  final String? mobileNumber;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
              onPressed: () {
                pop(context);
              },
              icon: const Icon(Icons.arrow_back_ios_new_rounded)),
          backgroundColor: yellow,
          title: const Text('Visitor Support'),
        ),
        body: Column(
          children: [
            const Gap(5),
            Text.rich(
              TextSpan(children: [
                const TextSpan(
                    text: 'Tickets associated with ',
                    style: TextStyle(color: grey)),
                TextSpan(
                    text: "${widget.mobileNumber}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ),
            const Divider(),
            Expanded(child: TicketsList(mobileNumber: widget.mobileNumber))
          ],
        ),
      ),
    );
  }
}

class TicketsList extends StatelessWidget {
  const TicketsList({super.key, this.mobileNumber});
  final String? mobileNumber;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupportBloc, SupportState>(
      builder: (context, state) {
        if (state.status == SupportStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state.status == SupportStatus.success) {
          return SingleChildScrollView(
            child: Column(
              children: state.tickets!
                  .map((e) => TicketTile(
                        data: e,
                        mobileNumber: mobileNumber,
                      ))
                  .toList(),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class TicketTile extends StatelessWidget {
  const TicketTile({super.key, required this.data, this.mobileNumber});

  final TicketData data;
  final String? mobileNumber;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: data.isOnsite ? yellow : green,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                  image: data.image != null && data.image!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(data.image!),
                        )
                      : null,
                ),
                child: FittedBox(
                  child: data.image == null || data.image!.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
              ),
              const Gap(defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.computer_rounded,
                          color: grey,
                          size: 10,
                        ),
                        const Gap(5),
                        Text(
                          data.isExhibitor ? 'Exhibitor' : 'Purchased ticket',
                          style: const TextStyle(
                            color: grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    if (data.ticketIssueDate != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: grey,
                            size: 10,
                          ),
                          const Gap(5),
                          Text(
                            DateFormat('d/M/y')
                                .add_jms()
                                .format(data.ticketIssueDate!),
                            style: const TextStyle(
                              color: grey,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      )
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: lableBGColor),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Gap(5),
                  actionButton(context, mobileNumber!),
                ],
              )
            ],
          ),
        ),
        const Divider()
      ],
    );
  }

  String get label {
    if (data.isExhibitor) {
      return 'Exibitor';
    } else if (data.stdInviteByExibitor) {
      return 'Invite';
    } else if (data.isBizPass) {
      return 'Business Pass';
    } else if (data.isMultiEntry) {
      return 'Multi Entry';
    }

    return 'Entry Pass';
  }

  Color get lableBGColor {
    if (data.isExhibitor) {
      return lightBlue;
    } else if (data.stdInviteByExibitor) {
      return lightBlue;
    }
    return lightBlue;
  }

  Color get buttonColor {
    if (data.isExhibitor) {
      return brown;
    } else if (data.isMultiEntry) {
      return yellow;
    }
    return green;
  }

  Widget actionButton(BuildContext context, String mobileNumber) {
    if (data.badge == null) {
      return InkWell(
        onTap: () async {
          if (data.isQrLocked == true) {
            showSnack(context,
                "This ticket's QR code is locked. Please ask the visitor to fill in the mandatory details in kisan.me portal");
          } else {
            await push(
              context,
              TicketDetailsScreen(
                data: data,
                scanningType: ScanningType.ticket,
                isVIP: false,
              ),
            );
          }

          context.read<SupportBloc>().add(GetSupport(mobile: mobileNumber));
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            'Use this',
            style: TextStyle(color: white),
          ),
        ),
      );
    }

    if (data.badge != null) {
      return InkWell(
        onTap: () async {
          if (data.isQrLocked == true) {
          } else {
          await  push(
              context,
              TicketDetailsScreen(
                data: data,
                scanningType: ScanningType.ticket,
                isVIP: false,
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: yellow,
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            'Re-issue',
            style: TextStyle(color: black),
          ),
        ),
      );
    }

    return const SizedBox();
  }
}
