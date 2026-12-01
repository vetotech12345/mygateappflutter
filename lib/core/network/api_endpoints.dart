/// REST paths of the Spring Boot backend. Every path here is implemented on
/// the backend (amenity booking and maintenance billing since migration V11,
/// see docs/AMENITY_BILLING_API.md). Request/response shapes are documented
/// next to each DTO and in docs/API_INTEGRATION.md.
abstract final class ApiEndpoints {
  static const _v1 = '/api/v1';

  // Auth
  static const requestOtp = '$_v1/auth/request-otp';
  static const verifyOtp = '$_v1/auth/verify-otp';
  static const refresh = '$_v1/auth/refresh';
  static const logout = '$_v1/auth/logout';

  // Users
  static const me = '$_v1/users/me';
  static const myNotificationPreferences = '$_v1/users/me/notification-preferences';
  static const devices = '$_v1/devices';

  // Add Home (docs/HOME_SETUP_API.md): open to every signed-in user.
  static const onboardingCountries = '$_v1/onboarding/countries';
  static const onboardingCities = '$_v1/onboarding/cities';
  static const onboardingSocieties = '$_v1/onboarding/societies';
  static String onboardingBuildings(String societyId) => '$_v1/onboarding/societies/$societyId/buildings';
  static String onboardingFlats(String buildingId) => '$_v1/onboarding/buildings/$buildingId/flats';
  static const flatRequests = '$_v1/onboarding/flat-requests';
  static String flatRequest(String id) => '$flatRequests/$id';
  static const testNotification = '$_v1/notifications/test';

  // Reference data
  static const lookups = '$_v1/config/lookups';
  static const societyFlats = '$_v1/society/flats';

  // Dashboards & activity
  static const residentDashboard = '$_v1/residents/dashboard';
  static const residentActivity = '$_v1/residents/activity';
  static const guardDashboard = '$_v1/guards/dashboard';
  static const guardDuty = '$_v1/guards/me/duty';
  static const guardActivity = '$_v1/guards/activity';

  // Visitors
  static const visitors = '$_v1/visitors';
  static const visitorInvites = '$_v1/visitors/invites';
  static const verifyVisitorPass = '$_v1/visitors/verify-pass';
  static String visitor(String id) => '$visitors/$id';
  static String approveVisitor(String id) => '$visitors/$id/approve';
  static String rejectVisitor(String id) => '$visitors/$id/reject';
  static String cancelVisitor(String id) => '$visitors/$id/cancel';
  static String visitorEntry(String id) => '$visitors/$id/entry';
  static String visitorExit(String id) => '$visitors/$id/exit';

  // Deliveries
  static const deliveries = '$_v1/deliveries';
  static String delivery(String id) => '$deliveries/$id';
  static String approveDelivery(String id) => '$deliveries/$id/approve';
  static String rejectDelivery(String id) => '$deliveries/$id/reject';
  static String leaveDeliveryAtGate(String id) => '$deliveries/$id/leave-at-gate';
  static String deliveryEntry(String id) => '$deliveries/$id/entry';
  static String deliveryExit(String id) => '$deliveries/$id/exit';

  // Domestic staff
  static const domesticStaff = '$_v1/domestic-staff';
  static const domesticStaffAttendance = '$_v1/domestic-staff/attendance';
  static String staffMember(String id) => '$domesticStaff/$id';
  static String staffCheckIn(String id) => '$domesticStaff/$id/check-in';
  static String staffCheckOut(String id) => '$domesticStaff/$id/check-out';

  // Complaints
  static const complaints = '$_v1/complaints';
  static String complaint(String id) => '$complaints/$id';

  // Notices
  static const notices = '$_v1/notices';
  static String notice(String id) => '$notices/$id';
  static String markNoticeRead(String id) => '$notices/$id/read';

  // Family members of a flat
  static String familyMembers(String flatId) => '$_v1/flats/$flatId/family-members';
  static String familyMember(String flatId, String memberId) => '${familyMembers(flatId)}/$memberId';

  // Pets of a flat
  static String pets(String flatId) => '$_v1/flats/$flatId/pets';
  static String pet(String flatId, String petId) => '${pets(flatId)}/$petId';

  // Directory, help and community
  static const societyContacts = '$_v1/directory/contacts';
  static const directoryResidents = '$_v1/directory/residents';
  static const myDirectoryListing = '$_v1/directory/me';
  static const feedback = '$_v1/feedback';
  static const polls = '$_v1/polls';
  static String poll(String id) => '$polls/$id';
  static String pollVote(String id) => '$polls/$id/vote';
  static String closePoll(String id) => '$polls/$id/close';
  static const events = '$_v1/events';
  static String event(String id) => '$events/$id';
  static String eventRsvp(String id) => '$events/$id/rsvp';
  static String cancelEvent(String id) => '$events/$id/cancel';

  // Gate passes for items leaving a flat
  static const gatePasses = '$_v1/gate-passes';
  static const verifyGatePass = '$_v1/gate-passes/verify';
  static String gatePass(String id) => '$gatePasses/$id';
  static String cancelGatePass(String id) => '$gatePasses/$id/cancel';
  static String gatePassExit(String id) => '$gatePasses/$id/allow-exit';
  static String rejectGatePass(String id) => '$gatePasses/$id/reject';

  // Kid exit passes
  static const kidPasses = '$_v1/kid-exit-passes';
  static String kidPass(String id) => '$kidPasses/$id';
  static String cancelKidPass(String id) => '$kidPasses/$id/cancel';
  static String kidPassExit(String id) => '$kidPasses/$id/exit';
  static String kidPassReturn(String id) => '$kidPasses/$id/return';

  // Emergency alerts (SOS)
  static const emergencyAlerts = '$_v1/emergency-alerts';
  static String emergencyAlert(String id) => '$emergencyAlerts/$id';
  static String cancelEmergencyAlert(String id) => '$emergencyAlerts/$id/cancel';
  static String acknowledgeEmergencyAlert(String id) => '$emergencyAlerts/$id/acknowledge';
  static String respondEmergencyAlert(String id) => '$emergencyAlerts/$id/respond';
  static String resolveEmergencyAlert(String id) => '$emergencyAlerts/$id/resolve';

  // Amenity booking (backend V11; see docs/AMENITY_BILLING_API.md)
  static const amenities = '$_v1/amenities';
  static String amenity(String id) => '$amenities/$id';
  static String amenitySlots(String id) => '$amenities/$id/slots';
  static const amenityBookings = '$_v1/amenity-bookings';
  static String amenityBooking(String id) => '$amenityBookings/$id';
  static String cancelAmenityBooking(String id) => '$amenityBookings/$id/cancel';

  // Maintenance bills (backend V11; see docs/AMENITY_BILLING_API.md)
  static const maintenanceBills = '$_v1/maintenance-bills';
  static const maintenanceBillSummary = '$_v1/maintenance-bills/summary';
  static String maintenanceBill(String id) => '$maintenanceBills/$id';

  // Notifications
  static const notifications = '$_v1/notifications';
  static const notificationsUnreadCount = '$_v1/notifications/unread-count';
  static const notificationsReadAll = '$_v1/notifications/read-all';
  static String markNotificationRead(String id) => '$notifications/$id/read';

  // Society (see docs/PARKING_API_REQUIREMENTS.md)
  static String flat(String id) => '$_v1/flats/$id';
  static const mySociety = '$_v1/societies/my';

  // Vehicles
  static const vehicles = '$_v1/vehicles';
  static String vehicle(String id) => '$vehicles/$id';
  static String submitVehicle(String id) => '$vehicles/$id/submit';

  // Parking
  static const _parking = '$_v1/parking';
  static const parkingConfig = '$_parking/config';
  static const parkingSummary = '$_parking/summary';
  static const myParkingAllocations = '$_parking/allocations/mine';
  static const myParkingPermits = '$_parking/permits/mine';
  static const myParkingRequests = '$_parking/requests/mine';
  static const parkingRequests = '$_parking/requests';
  static String cancelParkingRequest(String id) => '$parkingRequests/$id/cancel';
  static const visitorParkingRequests = '$_parking/visitor-requests';
  static const parkingAvailability = '$_parking/availability';
  static const parkingRates = '$_parking/rates';
  static const parkingQuotes = '$_parking/quotes';
  static const parkingSessions = '$_parking/sessions';
  static String parkingSession(String id) => '$parkingSessions/$id';
  static String parkingSessionPayments(String id) => '$parkingSessions/$id/payments';
  static String closeParkingSession(String id) => '$parkingSessions/$id/close';
  static const parkingPayments = '$_parking/payments';
  static String parkingPayment(String id) => '$parkingPayments/$id';
  static const parkingSlots = '$_parking/slots';
  static const parkingVehicleSearch = '$_parking/vehicles/search';
  static const parkingVerifications = '$_parking/verifications';
  static const guardParkingDashboard = '$_v1/guards/parking/dashboard';
}
