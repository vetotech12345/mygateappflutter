import 'package:flutter/foundation.dart';

import '../../../shared/models/society_refs.dart';

/// "Add Home": a signed-in person finds their society, building and flat and
/// asks the society office to approve them. Backend: `/api/v1/onboarding`
/// (docs/HOME_SETUP_API.md).

@immutable
class CountryOption {
  const CountryOption({required this.name, this.societies = 0});

  final String name;
  final int societies;
}

@immutable
class CityOption {
  const CityOption({required this.name, this.state, this.societies = 0, this.popular = false});

  final String name;
  final String? state;
  final int societies;

  /// Shown in the grid above the A-Z list.
  final bool popular;
}

@immutable
class SocietyOption {
  const SocietyOption({required this.id, required this.name, this.address, this.city, this.state, this.pinCode});

  final String id;
  final String name;
  final String? address;
  final String? city;
  final String? state;
  final String? pinCode;

  /// "Baner Road, Pune 411045".
  String get subtitle {
    final place = [city, pinCode].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
    return [address, place].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
  }
}

@immutable
class BuildingOption {
  const BuildingOption({required this.id, required this.code, required this.name});

  final String id;
  final String code;
  final String name;
}

@immutable
class FlatOption {
  const FlatOption({required this.id, required this.number, required this.label, this.wing, this.floor = 0});

  final String id;
  final String number;
  final String? wing;
  final int floor;

  /// "A-1204", as the rest of the app shows flats.
  final String label;

  /// "North 1204" when the building has wings, else "1204".
  String get display => wing == null ? number : '$wing $number';
}

/// "You are" in Add Home. Family members of a tenant are added by the tenant
/// from My Family, so they have no option here.
enum HomeRelation {
  owner,
  coOwner,
  ownerFamily,
  tenant;

  bool get isOwnerSide => this != tenant;

  String get label => switch (this) {
        owner => 'Flat Owner',
        coOwner => 'Co-owner of the flat',
        ownerFamily => 'Family member of the owner',
        tenant => 'Tenant',
      };

  String get description => switch (this) {
        owner => 'You are the sole registered owner of the flat.',
        coOwner => 'You share the ownership of the flat with another primary owner.',
        ownerFamily => 'You are a family member of a registered flat owner.',
        tenant => 'You live in the flat on rent.',
      };

  /// Occupancy statuses this person can choose.
  List<HomeOccupancyStatus> get occupancyOptions => this == owner || this == coOwner
      ? HomeOccupancyStatus.values
      : const [HomeOccupancyStatus.residing, HomeOccupancyStatus.movingIn];

  /// Proof the office can check: owners send the sale deed, tenants the
  /// rental agreement.
  String get documentTitle => this == tenant ? 'Rental Agreement' : 'Sales Deed';
}

enum HomeOccupancyStatus {
  residing,
  movingIn,
  letOut,
  vacant;

  String get label => switch (this) {
        residing => 'Currently residing',
        movingIn => 'Moving in',
        letOut => 'Flat is let out',
        vacant => 'Flat is empty',
      };
}

enum HomeRequestStatus { pending, active, rejected }

@immutable
class HomeDocument {
  const HomeDocument({required this.id, required this.name, this.url, this.contentType});

  final String id;
  final String name;
  final String? url;
  final String? contentType;
}

/// One of the user's flats: approved, waiting for approval or not approved.
@immutable
class HomeRequest {
  const HomeRequest({
    required this.id,
    required this.society,
    required this.flat,
    required this.status,
    required this.createdAt,
    this.building,
    this.relation,
    this.occupancyStatus,
    this.isOwner = false,
    this.rejectionReason,
    this.ownerName,
    this.ownerMobile,
    this.selfRequested = false,
    this.primary = false,
    this.cancellable = false,
    this.documents = const [],
    this.approvedAt,
  });

  final String id;
  final SocietyRef society;
  final FlatRef flat;
  final String? building;
  final HomeRelation? relation;
  final HomeOccupancyStatus? occupancyStatus;

  /// Registered as an owner (owner or co-owner), from the membership itself.
  final bool isOwner;
  final HomeRequestStatus status;
  final String? rejectionReason;
  final String? ownerName;
  final String? ownerMobile;
  final bool selfRequested;
  final bool primary;

  /// Still waiting, and sent by this user, so it can be withdrawn.
  final bool cancellable;
  final List<HomeDocument> documents;
  final DateTime createdAt;
  final DateTime? approvedAt;

  /// "A-1204, Greenwood Residency" as in the Settings list.
  String get title => '${flat.label}, ${society.name}';

  bool get isPending => status == HomeRequestStatus.pending;
}

/// A photo or PDF picked as proof. Read into memory because Android pickers
/// may return a content URI rather than a file path.
@immutable
class HomeUpload {
  const HomeUpload({required this.name, required this.bytes});

  /// Largest file the server accepts.
  static const maxBytes = 5 * 1024 * 1024;

  final String name;
  final Uint8List bytes;

  bool get isPdf => name.toLowerCase().endsWith('.pdf');
}

/// What the Add Home form sends.
@immutable
class NewHomeRequest {
  const NewHomeRequest({
    required this.flatId,
    required this.relation,
    required this.occupancyStatus,
    this.ownerName,
    this.ownerMobile,
    this.documents = const [],
  });

  final String flatId;
  final HomeRelation relation;
  final HomeOccupancyStatus occupancyStatus;
  final String? ownerName;
  final String? ownerMobile;

  /// Sale deed or rental agreement (photos or PDFs), at most 3.
  final List<HomeUpload> documents;
}

abstract interface class HomeSetupRepository {
  Future<List<CountryOption>> getCountries();

  Future<List<CityOption>> getCities({String? country, String? query});

  Future<List<SocietyOption>> getSocieties({String? country, String? city, String? query});

  Future<List<BuildingOption>> getBuildings(String societyId);

  Future<List<FlatOption>> getFlats(String buildingId, {String? query});

  /// The user's flats with their approval status (Manage Flats).
  Future<List<HomeRequest>> getMyHomes();

  Future<HomeRequest> requestHome(NewHomeRequest request);

  /// Withdraws a request that is still waiting for approval.
  Future<void> cancelRequest(String id);

  /// "Not getting notifications? Test now".
  Future<void> sendTestNotification();
}
