import { type OAuthClientMetadata } from '@modelcontextprotocol/client';

import { buildAppOAuthCallbackUrl } from 'src/engine/core-modules/application/connection-provider/utils/build-callback-url.util';
import { RELVO_BRAND } from 'twenty-shared/constants';

import { TWENTY_CURRENT_VERSION } from 'src/engine/core-modules/upgrade/constants/twenty-current-version.constant';

// Relvo branding: shown on third-party OAuth provider consent screens.
const RELVO_LOGO_PATH = RELVO_BRAND.logoPath;

export const buildOAuthDiscoveryClientMetadata = ({
  serverUrl,
  frontendUrl,
}: {
  serverUrl: string;
  frontendUrl: string;
}): OAuthClientMetadata => ({
  client_name: RELVO_BRAND.name,
  client_uri: RELVO_BRAND.websiteUrl,
  logo_uri: new URL(RELVO_LOGO_PATH, frontendUrl).toString(),
  software_id: 'twenty',
  software_version: TWENTY_CURRENT_VERSION,
  redirect_uris: [buildAppOAuthCallbackUrl(serverUrl)],
  grant_types: ['authorization_code', 'refresh_token'],
  response_types: ['code'],
  token_endpoint_auth_method: 'none',
});
