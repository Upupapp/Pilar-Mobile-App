/// The demo resident and the city facts every demo handler shares.
///
/// SYNTHETIC. "Juan Dela Cruz" is the Philippines' stock placeholder name
/// (the local "John Doe"); every id, address and number here is invented and
/// self-evidently so. Never replace it with a real resident's record.
class DemoIdentity {
  DemoIdentity._();

  /// What the Sign In screen's demo button signs in with.
  static const loginIdentifier = 'demo@pilar.demo';
  static const loginPassword = 'pilar-demo';
  static const token = 'pilar-demo-token';

  static const accountNo = 'PIL-RES-2026-900001';
  static const firstName = 'Juan';
  static const middleName = 'Santos';
  static const lastName = 'Dela Cruz';
  static const fullName = 'Juan Santos Dela Cruz';
  static const email = 'juan.delacruz@example.com';
  static const mobile = '0917 000 0001';
  static const birthdate = '1990-06-15';
  static const sex = 'Male';
  static const civilStatus = 'Married';
  static const occupation = 'Fisherman';
  /// As the barangay list names it (official name), so pickers and the
  /// "my barangay only" filters match. Prose says "Barangay Dao".
  static const barangay = 'Dao (Pob.)';
  static const purok = 'Purok 3';
  static const address = 'Purok 3, Barangay Dao, Pilar, Sorsogon';

  /// The resident's household (used by family / shelter screens).
  static const spouseFirstName = 'Maria';
  static const spouseLastName = 'Dela Cruz';
  static const childFirstName = 'Jose';

  static const city = 'City of Pilar';
  static const province = 'Sorsogon';
  static const cityHall = 'Pilar City Hall, Poblacion, Pilar, Sorsogon';

  /// Pilar's 49 barangays, as the owner supplied them (2026-12-01), with the
  /// official suffixes: (Pob.) for the four Poblacion barangays, and
  /// Del Rosario's (Bual).
  static const barangays = [
    'Abas', 'Abucay', 'Bantayan', 'Banuyo (Pob.)', 'Bayasong', 'Bayawas', 'Binanuahan (Pob.)',
    'Cabiguan', 'Cagdongon', 'Calongay', 'Calpi', 'Catamlangan', 'Comapo-capo', 'Danlog',
    'Dao (Pob.)', 'Dapdap', 'Del Rosario (Bual)', 'Esmerada', 'Esperanza', 'Guiron', 'Ginablan',
    'Inang', 'Inapugan', 'Lubiano', 'Leona', 'Lipason', 'Lourdes', 'Lungib', 'Lumbang', 'Mabanate',
    'Malbog', 'Marifosque (Pob.)', 'Mercedes', 'Migabod', 'Naspi', 'Palanas', 'Pangpang',
    'Pinagsalog', 'Pineda', 'Poctol', 'Pudo', 'Putiao', 'Sacnangan', 'Salvacion',
    'San Antonio (Millabas)', 'San Antonio (Sapa)', 'San Jose', 'San Rafael', 'Santa Fe',
  ];
}
