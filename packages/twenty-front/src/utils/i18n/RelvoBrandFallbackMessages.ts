import { type Messages } from '@lingui/core';
import { doNotTranslate } from 'twenty-shared/i18n';

// English fallback for new or changed Relvo branding until other locales are translated.
export const RELVO_BRAND_FALLBACK_MESSAGES: Messages = {
  '8aiRjj': [doNotTranslate('Page Not Found | Relvo')],
  A8NwmC: [doNotTranslate('Welcome to Relvo')],
  JCaemm: [
    doNotTranslate(
      'By using Relvo, you agree to the <0>Terms of Service</0> and <1>Privacy Policy</1>.',
    ),
  ],
  PnzsrT: [doNotTranslate('Source Code')],
  SNQ1eS: [doNotTranslate('Source Code & Licence')],
  imNdYr: [doNotTranslate('Relvo fields')],
};
