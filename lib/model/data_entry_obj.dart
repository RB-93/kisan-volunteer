import 'package:equatable/equatable.dart';

class DataEntryObj extends Equatable {
  final String? badge;
  final String firstName;
  final String lastName;
  final String mobile;
  final String? email;
  final String state;
  final String district;
  final String? organisation;
  final String? designation;
  final String? occupation;

  final String? interest;
  final String? answerQue;
  final String? imageUrl;

  factory DataEntryObj.initial() {
    return const DataEntryObj(
      badge: null,
      firstName: '',
      lastName: '',
      mobile: '',
      email: null,
      state: '',
      district: '',
      organisation: null,
      designation: null,
      occupation: null,
      interest: null,
      answerQue: null,
      imageUrl: null,
    );
  }

  const DataEntryObj({
    required this.badge,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
    required this.state,
    required this.district,
    required this.organisation,
    required this.designation,
    required this.occupation,
    required this.interest,
    required this.answerQue,
    this.imageUrl,
  });

  DataEntryObj copyWith({
    String? badge,
    String? firstName,
    String? lastName,
    String? mobile,
    String? email,
    String? state,
    String? district,
    String? organisation,
    String? designation,
    String? occupation,
    String? interest,
    String? answerQue,
    String? imageUrl,
  }) {
    return DataEntryObj(
      badge: badge ?? this.badge,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      state: state ?? this.state,
      district: district ?? this.district,
      organisation: organisation ?? this.organisation,
      designation: designation ?? this.designation,
      occupation: occupation ?? this.occupation,
      interest: interest ?? this.interest,
      answerQue: answerQue ?? this.answerQue,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props => [
        firstName,
        lastName,
        email,
        mobile,
        state,
        district,
        designation,
        occupation,
        organisation,
        badge,
        imageUrl,
      ];
}
