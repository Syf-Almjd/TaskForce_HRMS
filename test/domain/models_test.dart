// Unit tests for the Firestore document models in lib/src/domain/Models.
//
// These models are the contract between the mobile app and the Firestore
// documents it reads and writes (also read by the separate
// TaskForce-HRMS-Dashboard). The tests pin the JSON keys and check that
// toJson/fromJson round-trip without losing data.

import 'package:flutter_test/flutter_test.dart';
import 'package:taskforce_hrms/src/domain/Models/UserModel.dart';
import 'package:taskforce_hrms/src/domain/Models/announcementModel.dart';
import 'package:taskforce_hrms/src/domain/Models/attendanceModel.dart';
import 'package:taskforce_hrms/src/domain/Models/checkoutModel.dart';
import 'package:taskforce_hrms/src/domain/Models/eLeaveModel.dart';
import 'package:taskforce_hrms/src/domain/Models/eventModel.dart';
import 'package:taskforce_hrms/src/domain/Models/languageModel.dart';

void main() {
  group('UserModel', () {
    final json = <String, dynamic>{
      'userID': 'uid-123',
      'name': 'Jane Doe',
      'photoID': 'base64photo',
      'email': 'jane@example.com',
      'password': 'secret',
      'lastLogin': '2024-03-01 08:00:00.000',
      'lastAttend': '2024-03-01 08:05:00.000',
      'lastEleave': '2024-02-20 09:00:00.000',
      'address': 'Kuala Lumpur',
      'phoneNumber': '+60123456789',
    };

    test('fromJson maps every field and toJson writes the same keys back', () {
      final user = UserModel.fromJson(json);

      expect(user.userID, 'uid-123');
      expect(user.name, 'Jane Doe');
      expect(user.email, 'jane@example.com');
      expect(user.phoneNumber, '+60123456789');
      expect(user.toJson(), equals(json));
    });

    test('toJsonString and fromJsonString round-trip', () {
      final user = UserModel.fromJson(json);

      final restored = UserModel.fromJsonString(user.toJsonString());

      expect(restored.toJson(), equals(user.toJson()));
    });

    test('loadingUser is a placeholder with an empty id and a photo', () {
      final user = UserModel.loadingUser();

      expect(user.userID, isEmpty);
      expect(user.name, 'Loading');
      expect(user.photoID, isNotEmpty);
    });

    test('fromJson throws when a required field is missing', () {
      final incomplete = Map<String, dynamic>.from(json)..remove('email');

      expect(() => UserModel.fromJson(incomplete), throwsA(isA<TypeError>()));
    });
  });

  group('AttendanceModel', () {
    final json = <String, dynamic>{
      'checkOutTime': '2024-03-01 18:30:00.000',
      'dateTime': '2024-03-01 08:05:00.000',
      'userUID': 'uid-123',
      'userLocationLongitude': '101.6869',
      'userLocationLatitude': '3.1390',
      'userPhoto': 'base64photo',
      'userCity': 'Kuala Lumpur',
    };

    test('round-trips through toJson/fromJson', () {
      final model = AttendanceModel.fromJson(json);

      expect(model.userCity, 'Kuala Lumpur');
      expect(model.checkOutTime, '2024-03-01 18:30:00.000');
      expect(model.toJson(), equals(json));
    });
  });

  group('CheckoutModel', () {
    final json = <String, dynamic>{
      'checkInTime': '2024-03-01 08:05:00.000',
      'dateTime': '2024-03-01 18:30:00.000',
      'userUID': 'uid-123',
      'userLocationLongitude': '101.6869',
      'userLocationLatitude': '3.1390',
      'userPhoto': 'base64photo',
      'userCity': 'Kuala Lumpur',
    };

    test('round-trips through toJson/fromJson', () {
      final model = CheckoutModel.fromJson(json);

      expect(model.checkInTime, '2024-03-01 08:05:00.000');
      expect(model.toJson(), equals(json));
    });
  });

  group('EleaveModel', () {
    final json = <String, dynamic>{
      'dateTime': '2024-02-20 09:00:00.000',
      'userUID': 'uid-123',
      'requestInfo': 'Medical leave',
      'userLocationLongitude': '101.6869',
      'userLocationLatitude': '3.1390',
      'userPhoto': 'base64photo',
      'userName': 'Jane Doe',
      'userCity': 'Kuala Lumpur',
    };

    test('round-trips through toJson/fromJson', () {
      final model = EleaveModel.fromJson(json);

      expect(model.requestInfo, 'Medical leave');
      expect(model.userName, 'Jane Doe');
      expect(model.toJson(), equals(json));
    });
  });

  group('EventModel', () {
    final json = <String, dynamic>{
      'date': '2024-03-10',
      'title': 'Town hall',
      'description': 'Quarterly update',
      'locationName': 'Main office',
      'locationLongitude': '101.6869',
      'locationLatitude': '3.1390',
      'image': 'base64image',
      'datePublished': '2024-03-01',
    };

    test('round-trips through toJson/fromJson', () {
      final model = EventModel.fromJson(json);

      expect(model.title, 'Town hall');
      expect(model.locationName, 'Main office');
      expect(model.toJson(), equals(json));
    });

    test('fromJson throws when a String field is null', () {
      final broken = Map<String, dynamic>.from(json)..['title'] = null;

      expect(() => EventModel.fromJson(broken), throwsA(isA<TypeError>()));
    });
  });

  group('AnnouncementModel', () {
    final json = <String, dynamic>{
      'date': '2024-03-01',
      'title': 'Office closed',
      'description': 'Public holiday',
      'image': 'base64image',
    };

    test('round-trips through toJson/fromJson', () {
      final model = AnnouncementModel.fromJson(json);

      expect(model.description, 'Public holiday');
      expect(model.toJson(), equals(json));
    });
  });

  group('LanguageModel', () {
    test('round-trips through toMap/fromMap', () {
      final map = <String, dynamic>{
        'nameCode': 'ar',
        'flag': 'flag-ar',
        'countryCode': 'SA',
      };

      final model = LanguageModel.fromMap(map);

      expect(model.nameCode, 'ar');
      expect(model.toMap(), equals(map));
    });
  });
}
