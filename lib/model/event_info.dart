class EventInfo {
  String? eventcode;
  int? eventId;
  String? displayStartDate;
  String? displayEndDate;
  String? registrationStartDate;
  String? registrationEndDate;
  int? assignTicketAfterPayment;
  int? greenpassMemberFirstOrderDiscount;
  String? orgSendGuestTicketInvitationStartDatetime;
  String? orgSendGuestTicketInvitationEndDatetime;
  String? orgSendTeamTicketInvitationStartDatetime;
  String? orgSendTeamTicketInvitationEndDatetime;
  String? connectSendGuestTicketInvitationStartDatetime;
  String? connectSendGuestTicketInvitationEndDatetime;
  String? connectSendTeamTicketInvitationStartDatetime;
  String? connectSendTeamTicketInvitationEndDatetime;
  bool? orgSendGuestTicketInvitation;
  bool? connectSendGuestTicketInvitation;
  bool? orgSendTeamTicketInvitation;
  bool? connectSendTeamTicketInvitation;
  bool? connectBuyExtraItems;

  bool? connectScanVisitorBadges;
  String? connectScanVisitorBadgesStartDatetime;
  String? connectScanVisitorBadgesEndDatetime;
  String? inviteMembershipEndDatetime;

  int? maxRecordsEventCodeScansSync;
  int? maxBadgesInsideVenue;
  int? maxRecordsCsvUpload;
  String? registeredVisitorsMapDataJsonLink;

  bool? createUserForOnsiteVisitor;
  String? connectAppLink;

  String? smsTitle;
  String? smsDate;
  String? smsVenue;
  String? whatsappNotificationImageUrl;
  String? emailName;

  bool? standSyncFromGreenCloud;
  bool? allowPresentationSlot;
  bool? allowDemoSlot;
  bool? allowVendorRegistration;

  bool? eventDaysActive;
  String? razorpayKey;
  String? razorpaySecretKey;
  String? registerVisitorOccupations;
  String? eventAdminLoginLeftBannerImage;
  String? eventPrimaryColor;

  String? exhibitorRegistrationStartDatetime;
  String? exhibitorRegistrationEndDatetime;
  String? eventHostState;
  String? visitorAppLink;
  bool? allowPreRegister;
  bool? allowConnectFarmerRegister;

  bool? allowVisitorEntryPrintedBadges;
  bool? allowVisitorEntryPrintedForms;
  bool? showOnsiteReports;
  bool? showFarmerRegistrationReports;
  bool? allowExhibitorRegistration;
  int? exhibitorAccountType;
  int? allowToRegister;
  String? startDate;
  String? endDate;

  String? eventHostCity;

  EventInfo({
    this.eventcode,
    this.eventId,
    this.displayStartDate,
    this.displayEndDate,
    this.registrationStartDate,
    this.registrationEndDate,
    this.assignTicketAfterPayment,
    this.greenpassMemberFirstOrderDiscount,
    this.orgSendGuestTicketInvitationStartDatetime,
    this.orgSendGuestTicketInvitationEndDatetime,
    this.orgSendTeamTicketInvitationStartDatetime,
    this.orgSendTeamTicketInvitationEndDatetime,
    this.connectSendGuestTicketInvitationStartDatetime,
    this.connectSendGuestTicketInvitationEndDatetime,
    this.connectSendTeamTicketInvitationStartDatetime,
    this.connectSendTeamTicketInvitationEndDatetime,
    this.orgSendGuestTicketInvitation,
    this.connectSendGuestTicketInvitation,
    this.orgSendTeamTicketInvitation,
    this.connectSendTeamTicketInvitation,
    this.connectBuyExtraItems,
    this.connectScanVisitorBadges,
    this.connectScanVisitorBadgesStartDatetime,
    this.connectScanVisitorBadgesEndDatetime,
    this.inviteMembershipEndDatetime,
    this.maxRecordsEventCodeScansSync,
    this.maxBadgesInsideVenue,
    this.maxRecordsCsvUpload,
    this.registeredVisitorsMapDataJsonLink,
    this.createUserForOnsiteVisitor,
    this.connectAppLink,
    this.smsTitle,
    this.smsDate,
    this.smsVenue,
    this.whatsappNotificationImageUrl,
    this.emailName,
    this.standSyncFromGreenCloud,
    this.allowPresentationSlot,
    this.allowDemoSlot,
    this.allowVendorRegistration,
    this.eventDaysActive,
    this.razorpayKey,
    this.razorpaySecretKey,
    this.registerVisitorOccupations,
    this.eventAdminLoginLeftBannerImage,
    this.eventPrimaryColor,
    this.exhibitorRegistrationStartDatetime,
    this.exhibitorRegistrationEndDatetime,
    this.eventHostState,
    this.eventHostCity,
    this.visitorAppLink,
    this.allowPreRegister,
    this.allowConnectFarmerRegister,
    this.allowVisitorEntryPrintedBadges,
    this.allowVisitorEntryPrintedForms,
    this.showOnsiteReports,
    this.showFarmerRegistrationReports,
    this.allowExhibitorRegistration,
    this.exhibitorAccountType,
    this.allowToRegister,
    this.startDate,
    this.endDate,
  });

  EventInfo.fromJson(Map<String, dynamic> json) {
    eventcode = json['eventcode'];
    eventId = json['event_id'];
    displayStartDate = json['display_start_date'];
    displayEndDate = json['display_end_date'];
    registrationStartDate = json['registration_start_date'];
    registrationEndDate = json['registration_end_date'];

    assignTicketAfterPayment = json['assign_ticket_after_payment'];
    greenpassMemberFirstOrderDiscount =
        json['greenpass_member_first_order_discount'];
    orgSendGuestTicketInvitationStartDatetime =
        json['org_send_guest_ticket_invitation_start_datetime'];
    orgSendGuestTicketInvitationEndDatetime =
        json['org_send_guest_ticket_invitation_end_datetime'];
    orgSendTeamTicketInvitationStartDatetime =
        json['org_send_team_ticket_invitation_start_datetime'];
    orgSendTeamTicketInvitationEndDatetime =
        json['org_send_team_ticket_invitation_end_datetime'];
    connectSendGuestTicketInvitationStartDatetime =
        json['connect_send_guest_ticket_invitation_start_datetime'];
    connectSendGuestTicketInvitationEndDatetime =
        json['connect_send_guest_ticket_invitation_end_datetime'];
    connectSendTeamTicketInvitationStartDatetime =
        json['connect_send_team_ticket_invitation_start_datetime'];
    connectSendTeamTicketInvitationEndDatetime =
        json['connect_send_team_ticket_invitation_end_datetime'];
    orgSendGuestTicketInvitation = json['org_send_guest_ticket_invitation'];
    connectSendGuestTicketInvitation =
        json['connect_send_guest_ticket_invitation'];
    orgSendTeamTicketInvitation = json['org_send_team_ticket_invitation'];
    connectSendTeamTicketInvitation =
        json['connect_send_team_ticket_invitation'];
    connectBuyExtraItems = json['connect_buy_extra_items'];

    connectScanVisitorBadges = json['connect_scan_visitor_badges'];
    connectScanVisitorBadgesStartDatetime =
        json['connect_scan_visitor_badges_start_datetime'];
    connectScanVisitorBadgesEndDatetime =
        json['connect_scan_visitor_badges_end_datetime'];
    inviteMembershipEndDatetime = json['invite_membership_end_datetime'];

    maxRecordsEventCodeScansSync = json['max_records_event_code_scans_sync'];
    maxBadgesInsideVenue = json['max_badges_inside_venue'];
    maxRecordsCsvUpload = json['max_records_csv_upload'];
    registeredVisitorsMapDataJsonLink =
        json['registered_visitors_map_data_json_link'];

    createUserForOnsiteVisitor = json['create_user_for_onsite_visitor'];
    connectAppLink = json['connect_app_link'];

    smsTitle = json['sms_title'];
    smsDate = json['sms_date'];
    smsVenue = json['sms_venue'];
    whatsappNotificationImageUrl = json['whatsapp_notification_image_url'];
    emailName = json['email_name'];

    standSyncFromGreenCloud = json['stand_sync_from_green_cloud'];
    allowPresentationSlot = json['allow_presentation_slot'];
    allowDemoSlot = json['allow_demo_slot'];
    allowVendorRegistration = json['allow_vendor_registration'];

    razorpayKey = json['razorpay_key'];
    razorpaySecretKey = json['razorpay_secret_key'];
    registerVisitorOccupations = json['register_visitor_occupations'];
    eventAdminLoginLeftBannerImage =
        json['event_admin_login_left_banner_image'];
    eventPrimaryColor = json['event_primary_color'];

    exhibitorRegistrationStartDatetime =
        json['exhibitor_registration_start_datetime'];
    exhibitorRegistrationEndDatetime =
        json['exhibitor_registration_end_datetime'];
    eventHostState = json['event_host_state'];
    visitorAppLink = json['visitor_app_link'];
    allowPreRegister = json['allow_pre_register'];
    allowConnectFarmerRegister = json['allow_connect_farmer_register'];

    allowVisitorEntryPrintedBadges = json['allow_visitor_entry_printed_badges'];
    allowVisitorEntryPrintedForms = json['allow_visitor_entry_printed_forms'];
    showOnsiteReports = json['show_onsite_reports'];
    showFarmerRegistrationReports = json['show_farmer_registration_reports'];
    allowExhibitorRegistration = json['allow_exhibitor_registration'];
    exhibitorAccountType = json['exhibitor_account_type'];
    allowToRegister = json['allow_to_register'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    eventHostCity = json['event_host_city'];
  }
}
