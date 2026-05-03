class TicketModel {
  final String eventTitle;
  final String name;
  final String type;
  final DateTime date;
  final String ticketId; // e.g., UUID or code
  final String qrPayload; // what the QR encodes (can be a URL or JSON)

  const TicketModel({
    required this.eventTitle,
    required this.name,
    required this.type,
    required this.date,
    required this.ticketId,
    required this.qrPayload,
  });

  String get dateString =>
      "${date.day.toString().padLeft(2, '0')}-"
      "${date.month.toString().padLeft(2, '0')}-"
      "${date.year}";
}
