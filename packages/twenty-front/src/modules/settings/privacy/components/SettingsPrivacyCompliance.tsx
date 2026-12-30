import { styled } from '@linaria/react';
import { useLingui } from '@lingui/react/macro';
import { SettingsPath } from 'twenty-shared/types';
import { getSettingsPath } from 'twenty-shared/utils';
import { IconSignature } from 'twenty-ui/icon';
import { MOBILE_VIEWPORT, themeCssVariables, useTheme } from 'twenty-ui/theme';

import { SettingsCard } from '@/settings/components/SettingsCard';

const StyledCardsGrid = styled.div`
  display: grid;
  gap: ${themeCssVariables.spacing[2]};
  grid-template-columns: repeat(2, minmax(0, 1fr));

  @media (max-width: ${MOBILE_VIEWPORT}px) {
    grid-template-columns: 1fr;
  }
`;

export const SettingsPrivacyCompliance = () => {
  const { t } = useLingui();
  const theme = useTheme();

  return (
    <StyledCardsGrid>
      <SettingsCard
        to={getSettingsPath(SettingsPath.LegalDpa)}
        illustrationColor="orange"
        Icon={
          <IconSignature
            size={theme.icon.size.sm}
            stroke={theme.icon.stroke.md}
          />
        }
        title={t`Data Processing Agreement`}
        description={t`Generate a signed copy in one click`}
      />
    </StyledCardsGrid>
  );
};
