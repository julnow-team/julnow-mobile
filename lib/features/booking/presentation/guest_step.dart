import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/app_text_field.dart';
import 'booking_widgets.dart';

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
// Line breaks and other control characters are refused by the API
final _control = RegExp(r'[\x00-\x1F\x7F]');

String? guestNameError(AppLocalizations t, String text) {
  final value = text.trim();
  if (value.isEmpty) return t.guestNameRequired;
  if (_control.hasMatch(value)) return t.guestTextInvalid;
  return value.length > 100 ? t.guestTooLong(100) : null;
}

// Email and phone are optional
String? guestEmailError(AppLocalizations t, String text) {
  final value = text.trim();
  if (value.isEmpty) return null;
  if (value.length > 150) return t.guestTooLong(150);
  return _email.hasMatch(value) ? null : t.guestEmailInvalid;
}

String? guestPhoneError(AppLocalizations t, String text) {
  final value = text.trim();
  if (_control.hasMatch(value)) return t.guestTextInvalid;
  return value.length > 25 ? t.guestTooLong(25) : null;
}

// Step 2: who is coming
class GuestStep extends StatelessWidget {
  const GuestStep({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.showErrors,
    required this.onChanged,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final bool showErrors;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BookingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.guestInfo, style: headingStyle),
          Text(t.guestInfoHint, style: mutedStyle(context)),
          const SizedBox(height: 12),
          AppTextField(
            label: t.fullName,
            controller: name,
            prefixIcon: CupertinoIcons.person,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
            errorText: showErrors ? guestNameError(t, name.text) : null,
          ),
          const SizedBox(height: 8),
          AppTextField(
            label: t.guestEmail,
            controller: email,
            prefixIcon: CupertinoIcons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
            errorText: showErrors ? guestEmailError(t, email.text) : null,
          ),
          const SizedBox(height: 8),
          AppTextField(
            label: t.guestPhone,
            controller: phone,
            prefixIcon: CupertinoIcons.phone,
            keyboardType: TextInputType.phone,
            onChanged: (_) => onChanged(),
            errorText: showErrors ? guestPhoneError(t, phone.text) : null,
          ),
        ],
      ),
    );
  }
}
