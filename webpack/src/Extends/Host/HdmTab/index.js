import React from 'react';
import PropTypes from 'prop-types';
import { STATUS } from 'foremanReact/constants';
import {
  Alert,
  AlertActionCloseButton,
  Divider,
  EmptyStateIcon,
  Grid,
  GridItem,
  Menu,
  MenuContent,
  MenuList,
  MenuItem,
} from '@patternfly/react-core';
import { ExclamationCircleIcon } from '@patternfly/react-icons';
import EmptyState from 'foremanReact/components/common/EmptyState/EmptyStatePattern';
import { global_danger_color_200 as dangerColor } from '@patternfly/react-tokens';
import Skeleton from 'react-loading-skeleton';
import { useAPI } from 'foremanReact/common/hooks/API/APIHooks';
import Hierarchies from './Hierarchies';

const HdmTab = ({
  response: tabResponse,
  status: tabStatus,
  location: { pathname },
}) => {
  const hostname = tabResponse.name;
  const url = `${window.location.origin.toString()}/foreman_hdm/hosts/${hostname}/keys`;
  const { response, status } = useAPI('get', url);
  const [activeItem, setActiveItem] = React.useState('');
  const [showInfo, setShowInfo] = React.useState(tabResponse.hdm_proxy == null);

  if (status === STATUS.PENDING) {
    return <Skeleton count={5} />;
  }

  const info = (
    <Alert
      isInline
      variant="info"
      title={__(
        'Using HDM Proxy from Hostgroup because Host has no HDM Proxy configured.'
      )}
      actionClose={
        <AlertActionCloseButton onClick={() => setShowInfo(false)} />
      }
    />
  );

  if (status === STATUS.ERROR) {
    const description = __('Could not fetch HDM data.');
    const icon = (
      <EmptyStateIcon icon={ExclamationCircleIcon} color={dangerColor.value} />
    );
    return (
      <div>
        {showInfo && info}
        <EmptyState
          header={__('Error!')}
          icon={icon}
          description={description}
        />
      </div>
    );
  }

  const onSelect = (event, itemId) => {
    setActiveItem(itemId);
  };

  let menuItems = [];
  if (Array.isArray(response)) {
    menuItems = response.map(item => (
      <div key={item.name}>
        <MenuItem itemId={item.name}>{item.name}</MenuItem>
        <Divider component="li" />
      </div>
    ));
  }

  return (
    <div>
      {showInfo && info}
      <Grid hasGutter>
        <GridItem span={6}>
          <Menu onSelect={onSelect} activeItemId={activeItem}>
            <MenuContent>
              <MenuList>{menuItems}</MenuList>
            </MenuContent>
          </Menu>
        </GridItem>
        <GridItem span={6}>
          <Hierarchies hostname={hostname} keyName={activeItem} />
        </GridItem>
      </Grid>
    </div>
  );
};

HdmTab.propTypes = {
  response: PropTypes.object,
  status: PropTypes.string,
  location: PropTypes.shape({
    pathname: PropTypes.string,
  }),
};
HdmTab.defaultProps = {
  location: { pathname: '' },
  response: { name: '' },
  status: STATUS.PENDING,
};

export default HdmTab;
