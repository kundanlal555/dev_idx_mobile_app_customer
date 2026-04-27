import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

/// Bidirectional vCard ↔ phone-contacts bridge for chat contact messages.
///
/// Responsibilities:
///   * [pickContactAsVcard]: open the system contact picker, return the
///     selected contact serialised as a vCard 3.0 string ready to send.
///   * [saveVcardToPhone]: parse a received vCard string and save it to
///     the device's phone contacts via the system "Add Contact" sheet.
///   * [parseVcardForDisplay]: lightweight in-memory parse for rendering
///     name / phone / email without round-tripping through the phone's
///     contacts database.
///
/// vCard 3.0 (RFC 2426) is the target format. Parser tolerates minor
/// variations — it ignores unknown properties, handles line folding, and
/// reads TYPE parameters on TEL / EMAIL. Serialiser emits a minimal
/// subset (VERSION, FN, N, TEL, EMAIL) which iOS / Android contacts
/// apps import without complaints.
///
/// Permission flow uses `permission_handler` for READ/WRITE contacts;
/// the `flutter_contacts` package is used only for picker + insert
/// because its own permission API leaks on some Android SDKs.
class VCardService {
  VCardService._();

  /// Lightweight display-only parse. Returns the first FN / TEL / EMAIL
  /// found, with empty strings for anything missing. Cheap and
  /// synchronous — safe to call during a widget build.
  static VCardDisplay parseVcardForDisplay(String vcard) {
    final lines = _unfold(vcard);
    String name = '';
    String phone = '';
    String email = '';

    for (final line in lines) {
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final rawKey = line.substring(0, colon);
      final value = line.substring(colon + 1).trim();
      final semi = rawKey.indexOf(';');
      final key = (semi < 0 ? rawKey : rawKey.substring(0, semi))
          .trim()
          .toUpperCase();

      switch (key) {
        case 'FN':
          if (name.isEmpty) name = _unescape(value);
          break;
        case 'N':
          // N: Family;Given;Additional;Prefix;Suffix — only used if FN
          // was missing so we can still show a readable label.
          if (name.isEmpty) {
            final parts = value.split(';').map(_unescape).toList();
            final given = parts.length > 1 ? parts[1] : '';
            final family = parts.isNotEmpty ? parts[0] : '';
            name = '$given $family'.trim();
          }
          break;
        case 'TEL':
          if (phone.isEmpty) phone = value;
          break;
        case 'EMAIL':
          if (email.isEmpty) email = value;
          break;
      }
    }

    return VCardDisplay(name: name, phone: phone, email: email);
  }

  /// Opens the system contact picker. Returns a vCard 3.0 string for the
  /// selected contact, or `null` if the user cancelled / permission was
  /// denied.
  static Future<String?> pickContactAsVcard() async {
    try {
      if (!await _ensureReadPermission()) {
        debugPrint('📇 VCardService.pickContactAsVcard: read permission denied');
        return null;
      }
      // Opens the native contacts picker. Returns a `Contact` with basic
      // fields; we then fetch the full record (with phones/emails
      // populated) so the vCard has the data the user actually picked.
      final picked = await FlutterContacts.openExternalPick();
      if (picked == null) return null;

      final full = await FlutterContacts.getContact(picked.id, withProperties: true,);
      if (full == null) return null;

      return serialiseContactToVcard(full);
    } catch (e) {
      debugPrint('📇 VCardService.pickContactAsVcard error: $e');
      return null;
    }
  }

  /// Parses the given vCard and opens the system "Add Contact" sheet
  /// pre-populated with the parsed data. The user must tap "Done" in
  /// the native sheet to commit — this method returns as soon as the
  /// sheet is dismissed, success or cancel.
  ///
  /// No contacts permission is required here. `openExternalInsert`
  /// hands off to the OS "Add Contact" UI, and the OS itself writes the
  /// contact when the user explicitly confirms — our app never reads or
  /// writes the contacts database directly. Requesting READ/WRITE
  /// upfront was blocking the flow on users who had previously denied
  /// those permissions even though they're not actually needed.
  ///
  /// Returns true if the sheet was opened, false if parsing produced
  /// nothing usable or the platform channel failed.
  static Future<bool> saveVcardToPhone(String vcard) async {
    try {
      final contact = _parseVcardToContact(vcard);
      if (contact.displayName.isEmpty &&
          contact.phones.isEmpty &&
          contact.emails.isEmpty) {
        debugPrint('📇 VCardService.saveVcardToPhone: nothing to save');
        return false;
      }
      await FlutterContacts.openExternalInsert(contact);
      return true;
    } catch (e) {
      debugPrint('📇 VCardService.saveVcardToPhone error: $e');
      return false;
    }
  }

  // ======================================================================
  // Serialisation — Contact → vCard 3.0
  // ======================================================================

  /// Builds a minimal vCard 3.0 string from loose fields. Used by receive-
  /// side code paths that only have the structured `{name, phone, email}`
  /// projection (e.g. the current `_msg.contacts[0]` model) and need to
  /// produce a vCard for the system "Add Contact" sheet.
  ///
  /// Empty fields are omitted from the output. Returns a valid vCard
  /// even if only one field is non-empty.
  static String buildMinimalVcard({
    String? name,
    String? phone,
    String? email,
  }) {
    final buf = StringBuffer();
    buf.writeln('BEGIN:VCARD');
    buf.writeln('VERSION:3.0');
    final n = (name ?? '').trim();
    if (n.isNotEmpty) {
      buf.writeln('FN:${_escape(n)}');
      // N: Family;Given;Additional;Prefix;Suffix — split on first space so
      // iOS imports the contact with something in both the given and
      // family fields rather than cramming everything into one.
      final space = n.indexOf(' ');
      final given = space < 0 ? n : n.substring(0, space);
      final family = space < 0 ? '' : n.substring(space + 1);
      buf.writeln('N:${_escape(family)};${_escape(given)};;;');
    }
    final p = (phone ?? '').trim();
    if (p.isNotEmpty) buf.writeln('TEL;TYPE=CELL:$p');
    final e = (email ?? '').trim();
    if (e.isNotEmpty) buf.writeln('EMAIL;TYPE=HOME:$e');
    buf.writeln('END:VCARD');
    return buf.toString();
  }

  /// Exposed for callers that already have a `Contact` and just need the
  /// vCard string (e.g. send-side flows that pick via a custom UI).
  static String serialiseContactToVcard(Contact contact) {
    final buf = StringBuffer();
    buf.writeln('BEGIN:VCARD');
    buf.writeln('VERSION:3.0');

    final fn = contact.displayName.isNotEmpty
        ? contact.displayName
        : '${contact.name.first} ${contact.name.last}'.trim();
    if (fn.isNotEmpty) buf.writeln('FN:${_escape(fn)}');

    final family = _escape(contact.name.last);
    final given = _escape(contact.name.first);
    final additional = _escape(contact.name.middle);
    final prefix = _escape(contact.name.prefix);
    final suffix = _escape(contact.name.suffix);
    buf.writeln('N:$family;$given;$additional;$prefix;$suffix');

    for (final tel in contact.phones) {
      final label = _labelForPhone(tel.label, tel.customLabel);
      buf.writeln(label.isEmpty ? 'TEL:${tel.number}' : 'TEL;TYPE=$label:${tel.number}');
    }
    for (final em in contact.emails) {
      final label = _labelForEmail(em.label, em.customLabel);
      buf.writeln(label.isEmpty ? 'EMAIL:${em.address}' : 'EMAIL;TYPE=$label:${em.address}');
    }

    buf.writeln('END:VCARD');
    return buf.toString();
  }

  // ======================================================================
  // Parsing — vCard 3.0 → Contact
  // ======================================================================

  static Contact _parseVcardToContact(String vcard) {
    final lines = _unfold(vcard);
    final contact = Contact();
    final phones = <Phone>[];
    final emails = <Email>[];

    for (final line in lines) {
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final rawKey = line.substring(0, colon);
      final value = line.substring(colon + 1).trim();
      final parts = rawKey.split(';');
      final key = parts.first.trim().toUpperCase();
      final params = parts.skip(1).toList();

      switch (key) {
        case 'FN':
          contact.displayName = _unescape(value);
          break;
        case 'N':
          // Family;Given;Additional;Prefix;Suffix
          final n = value.split(';').map(_unescape).toList();
          contact.name = Name(
            last: n.isNotEmpty ? n[0] : '',
            first: n.length > 1 ? n[1] : '',
            middle: n.length > 2 ? n[2] : '',
            prefix: n.length > 3 ? n[3] : '',
            suffix: n.length > 4 ? n[4] : '',
          );
          break;
        case 'TEL':
          phones.add(Phone(value, label: _phoneLabelFromParams(params)));
          break;
        case 'EMAIL':
          emails.add(Email(value, label: _emailLabelFromParams(params)));
          break;
      }
    }

    contact.phones = phones;
    contact.emails = emails;
    if (contact.displayName.isEmpty) {
      final fallback =
          '${contact.name.first} ${contact.name.last}'.trim();
      if (fallback.isNotEmpty) contact.displayName = fallback;
    }
    return contact;
  }

  // ======================================================================
  // Permissions
  // ======================================================================

  /// READ permission is only required for the pick flow, where the
  /// plugin internally calls `getContact(id)` after the user selects
  /// someone in the system picker. The save flow uses
  /// `openExternalInsert` which is fully OS-mediated and does NOT
  /// require any contacts permission from the app.
  static Future<bool> _ensureReadPermission() async {
    var status = await Permission.contacts.status;

    if (status.isGranted || status.isLimited) return true;

    if (status.isDenied) {
      final req = await Permission.contacts.request();
      return req.isGranted || req.isLimited;
    }

    return false;
  }

  /// Checks whether the device's Contacts already contains an entry with
  /// the given [phone]. Used to warn the user before opening the "Add
  /// Contact" sheet that saving again would create a duplicate.
  ///
  /// Never prompts for permission — if the user hasn't granted contacts
  /// access, returns `false` silently. The native Add-Contact sheet
  /// itself surfaces duplicates inline ("Add to Existing Contact"), so
  /// this check is purely an early proactive warning when we happen to
  /// have read access (e.g. the user previously used the send-side
  /// picker and granted read).
  ///
  /// Phone match is digit-only + `+` preserved to tolerate formatting
  /// differences between E.164, national, and raw-dial variants.

  static Future<bool> isContactAlreadySaved({
    required String phone,
    bool promptIfNeeded = true,
  }) async {
    final target = _normalisePhone(phone);
    if (target.isEmpty) return false;

    try {
      // Permission gate:
      //   * promptIfNeeded = true (default): request if not granted.
      //     Suitable for user-initiated actions (tap / button press).
      //   * promptIfNeeded = false: non-prompting render-time check.
      //     Returns false silently if permission isn't already
      //     granted — callers using this to decide UI visibility
      //     should default to SHOWING the save option so the user
      //     retains the ability to grant permission on tap.
      final status = await Permission.contacts.status;
      if (!status.isGranted) {
        if (!promptIfNeeded) return false;
        final req = await Permission.contacts.request();
        if (!req.isGranted) {
          debugPrint(
            '📇 VCardService.isContactAlreadySaved: permission denied',
          );
          return false;
        }
      }

      final contacts = await FlutterContacts.getContacts(withProperties: true);

      for (final c in contacts) {
        for (final p in c.phones) {
          if (_normalisePhone(p.number) == target) {
            return true;
          }
        }
      }
    } catch (e) {
      debugPrint('📇 VCardService.isContactAlreadySaved error: $e');
    }

    return false;
  }
  // static Future<bool> isContactAlreadySaved({required String phone}) async {
  //   final target = _normalisePhone(phone);
  //   if (target.isEmpty) return false;
  //
  //   try {
  //     final hasPermission = await _ensureReadPermission();
  //     if (!hasPermission) {
  //       debugPrint('📇 VCardService.isContactAlreadySaved: contacts permission denied');
  //       return false;
  //     }
  //
  //     final contacts = await FlutterContacts.getContacts(withProperties: true);
  //
  //     for (final c in contacts) {
  //       for (final p in c.phones) {
  //         if (_normalisePhone(p.number) == target) {
  //           return true;
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('📇 VCardService.isContactAlreadySaved error: $e');
  //   }
  //
  //   return false;
  // }
  // static Future<bool> isContactAlreadySaved({required String phone}) async {
  //   final target = _normalisePhone(phone);
  //   if (target.isEmpty) return false;
  //   try {
  //     // Request permission if not already granted — on iOS this uses the
  //     // same NSContactsUsageDescription prompt as the send-side picker.
  //     // If the user denies, degrade silently: returns false, the
  //     // duplicate-warning SnackBar is skipped, and the native Add-Contact
  //     // sheet still surfaces duplicates inline on commit.
  //     if (!await _ensureReadPermission()) {
  //       debugPrint(
  //         '📇 VCardService.isContactAlreadySaved: contacts permission denied',
  //       );
  //       return false;
  //     }
  //
  //     final contacts = await FlutterContacts.getContacts(withProperties: true);
  //
  //     for (final c in contacts) {
  //       for (final p in c.phones) {
  //
  //         if (_normalisePhone(p.number) == target) return true;
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('📇 VCardService.isContactAlreadySaved error: $e');
  //   }
  //   return false;
  // }

  static String _normalisePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^\d+]'), '');
  }

  // ======================================================================
  // vCard line handling (unfold + escape)
  // ======================================================================

  /// Undo RFC 2426 line folding: a line beginning with whitespace is a
  /// continuation of the previous line. Also strip CR and trim.
  static List<String> _unfold(String vcard) {
    final raw = vcard.replaceAll('\r\n', '\n').split('\n');
    final out = <String>[];
    for (final line in raw) {
      if (line.isEmpty) continue;
      if (line.startsWith(' ') || line.startsWith('\t')) {
        if (out.isNotEmpty) {
          out[out.length - 1] = out.last + line.substring(1);
        }
      } else {
        out.add(line);
      }
    }
    return out;
  }

  static String _escape(String s) => s
      .replaceAll('\\', r'\\')
      .replaceAll('\n', r'\n')
      .replaceAll(',', r'\,')
      .replaceAll(';', r'\;');

  static String _unescape(String s) {
    final out = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final c = s[i];
      if (c == r'\' && i + 1 < s.length) {
        final next = s[i + 1];
        switch (next) {
          case 'n':
          case 'N':
            out.write('\n');
            break;
          case ',':
          case ';':
          case r'\':
            out.write(next);
            break;
          default:
            out.write(next);
        }
        i += 2;
      } else {
        out.write(c);
        i++;
      }
    }
    return out.toString();
  }

  // ======================================================================
  // Label mapping
  // ======================================================================

  static String _labelForPhone(PhoneLabel label, String custom) {
    switch (label) {
      case PhoneLabel.mobile:
        return 'CELL';
      case PhoneLabel.home:
        return 'HOME';
      case PhoneLabel.work:
        return 'WORK';
      case PhoneLabel.faxHome:
      case PhoneLabel.faxWork:
      case PhoneLabel.faxOther:
        return 'FAX';
      case PhoneLabel.custom:
        return custom.isEmpty ? '' : custom.toUpperCase();
      default:
        return '';
    }
  }

  static String _labelForEmail(EmailLabel label, String custom) {
    switch (label) {
      case EmailLabel.home:
        return 'HOME';
      case EmailLabel.work:
        return 'WORK';
      case EmailLabel.custom:
        return custom.isEmpty ? '' : custom.toUpperCase();
      default:
        return '';
    }
  }

  static PhoneLabel _phoneLabelFromParams(List<String> params) {
    final types = _typesFromParams(params);
    if (types.contains('CELL') || types.contains('MOBILE')) return PhoneLabel.mobile;
    if (types.contains('HOME')) return PhoneLabel.home;
    if (types.contains('WORK')) return PhoneLabel.work;
    if (types.contains('FAX')) return PhoneLabel.faxOther;
    return PhoneLabel.mobile;
  }

  static EmailLabel _emailLabelFromParams(List<String> params) {
    final types = _typesFromParams(params);
    if (types.contains('HOME')) return EmailLabel.home;
    if (types.contains('WORK')) return EmailLabel.work;
    return EmailLabel.home;
  }

  static Set<String> _typesFromParams(List<String> params) {
    final out = <String>{};
    for (final p in params) {
      final eq = p.indexOf('=');
      if (eq < 0) continue;
      final k = p.substring(0, eq).trim().toUpperCase();
      if (k != 'TYPE') continue;
      for (final v in p.substring(eq + 1).split(',')) {
        out.add(v.trim().toUpperCase());
      }
    }
    return out;
  }
}

/// Lightweight display projection — what a widget needs to render a
/// received contact message without loading the full Contact model.
class VCardDisplay {
  const VCardDisplay({
    required this.name,
    required this.phone,
    required this.email,
  });

  final String name;
  final String phone;
  final String email;
}
