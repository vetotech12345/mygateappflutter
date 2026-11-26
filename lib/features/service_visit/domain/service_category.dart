/// Visitor type code used for service visits.
const serviceVisitorType = 'SERVICE';

/// What a one-time service provider comes to do. A service visit is a
/// pre-approved visitor of type [serviceVisitorType] whose purpose starts
/// with the category label, e.g. "Plumber · UrbanFix".
enum ServiceCategory {
  plumber('Plumber'),
  electrician('Electrician'),
  carpenter('Carpenter'),
  appliance('AC / appliance repair'),
  pestControl('Pest control'),
  painter('Painter'),
  internet('Internet / DTH'),
  cleaning('Deep cleaning'),
  other('Other service');

  const ServiceCategory(this.label);

  final String label;

  /// "Plumber · UrbanFix", or just the label without a company.
  String purposeWith(String? company) {
    final name = company?.trim() ?? '';
    return name.isEmpty ? label : '$label · $name';
  }
}
