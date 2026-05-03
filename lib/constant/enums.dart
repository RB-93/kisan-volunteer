enum BadgeScanAction {
  badgefound,
  ticketFound,
  badgenotfound,
  ticketNotFound,
  badgefailed,
  ticketFailed,
  invalidBadge,
  badgeAlreadyIsued,
}

enum IssueType {
  scan,
  scanFailed,
  issued,
  ticketUsed,
  badgeAlreadyIsued,
  failed,
  disconnectBadgeSuccess,
  disconnectBadgeFailure,
  disconnectAlreadyUsed,
  disconnectInvalid,
  notTicketNumber,
  none,
  upgradeBadgeIssue
}

enum ScanningType {
  ticket,
  badge,
}

enum ScanType {
  scanticket,
  issueOnlineBadge,
  issueOnsiteBadge,
  verifybadge,
  exitScan,
  disconnect,
  scanBadge,
  upgradeTicketDetail,
  upgradeTicket,
  printBadge,
  reissue,
  kisanTeam
}

enum OnsiteType { visitor, delegates, farmerDelegates, exhibitor }

enum SupportResponseType {
  success,
  empty,
  failed,
}
