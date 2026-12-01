/// A barangay's name as headers show it: without the "(Pob.)" that marks
/// the four Poblacion barangays (owner, 2026-12-02), so "Dao (Pob.)" reads
/// "Dao". Every other suffix stays: "San Antonio (Sapa)" and
/// "San Antonio (Millabas)" are told apart only by theirs.
///
/// Display only. Pickers, filters and anything sent to the server keep the
/// official name, which is what they match on.
String barangayDisplayName(String name) => name.replaceAll(RegExp(r'\s*\(Pob\.\)\s*$'), '').trim();
