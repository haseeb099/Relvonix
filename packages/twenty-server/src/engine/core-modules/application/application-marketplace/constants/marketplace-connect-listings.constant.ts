import { MARKETPLACE_APP_MCP_SERVER_URL_PLACEHOLDER } from 'twenty-shared/application';
import { RELVO_BRAND } from 'twenty-shared/constants';

import { MARKETPLACE_CONNECT_LISTING_UNIVERSAL_IDENTIFIERS } from 'src/engine/core-modules/application/application-marketplace/constants/marketplace-connect-listing-universal-identifiers.constant';
import { type MarketplaceConnectListing } from 'src/engine/core-modules/application/application-marketplace/types/marketplace-connect-listing.type';
import { TWENTY_CLI_APPLICATION_REGISTRATION } from 'src/engine/workspace-manager/twenty-standard-application/constants/twenty-cli-application-registration.constant';

export const MARKETPLACE_CONNECT_LISTINGS: MarketplaceConnectListing[] = [
  {
    universalIdentifier:
      MARKETPLACE_CONNECT_LISTING_UNIVERSAL_IDENTIFIERS.CLAUDE,
    name: 'Claude',
    description:
      'Search, create and update your Relvo records from a Claude conversation.',
    aboutDescription:
      'Connect Claude to Relvo to work with your records from a conversation. Each member connects their own Claude account, and Claude acts with that member’s permissions.',
    author: 'Anthropic',
    category: 'Productivity',
    logoPath: '/images/oauth-clients/claude.webp',
    coverImagePath: '/images/oauth-clients/covers/claude.webp',
    websiteUrl: 'https://claude.ai',
    connectUrl: `https://claude.ai/customize/connectors?modal=add-custom-connector&connectorName=Relvo&connectorUrl=${MARKETPLACE_APP_MCP_SERVER_URL_PLACEHOLDER}`,
  },
  {
    universalIdentifier:
      MARKETPLACE_CONNECT_LISTING_UNIVERSAL_IDENTIFIERS.CHATGPT,
    name: 'ChatGPT',
    description:
      'Read the Relvo documentation to learn how to connect AI assistants.',
    aboutDescription:
      'Connect ChatGPT to Relvo to work with your records from a conversation. Each member connects their own ChatGPT account, and ChatGPT acts with that member’s permissions.',
    author: 'OpenAI',
    category: 'Productivity',
    logoPath: '/images/oauth-clients/chatgpt.webp',
    coverImagePath: '/images/oauth-clients/covers/chatgpt.webp',
    websiteUrl: 'https://chatgpt.com',
    connectUrl: RELVO_BRAND.docsUrl,
  },
  {
    universalIdentifier:
      MARKETPLACE_CONNECT_LISTING_UNIVERSAL_IDENTIFIERS.TWENTY_CLI,
    name: TWENTY_CLI_APPLICATION_REGISTRATION.name,
    description: 'Build, run and deploy Relvo apps from your terminal.',
    aboutDescription:
      'The Relvo CLI scaffolds an app, runs it against your workspace while you develop, and deploys it. You sign in from the terminal, and the CLI acts with your permissions.',
    author: 'Twenty',
    category: 'Developer tools',
    logoPath: '/images/oauth-clients/twenty-cli.svg',
    coverImagePath: '/images/oauth-clients/covers/twenty-cli.webp',
    websiteUrl: RELVO_BRAND.docsUrl,
    connectUrl: RELVO_BRAND.docsUrl,
  },
];
