import React from 'react';
import { render, screen } from '@testing-library/react';
import { STATUS } from 'foremanReact/constants';
import { useAPI } from 'foremanReact/common/hooks/API/APIHooks';
import HdmTab from './index';

jest.mock('foremanReact/common/hooks/API/APIHooks', () => ({
  useAPI: jest.fn(),
}));

/* eslint-disable-next-line no-console */
const originalConsoleError = console.error;
beforeAll(() => {
  jest.spyOn(console, 'error').mockImplementation((error, ...args) => {
    if (
      typeof error === 'string' &&
      error.includes('Support for defaultProps will be removed')
    ) {
      return;
    }

    originalConsoleError(error, ...args);
  });
});

afterAll(() => {
  jest.restoreAllMocks();
});

const renderHdmTab = (hdmProxy = null) =>
  render(
    <HdmTab
      response={{ name: 'test-host', hdm_proxy: hdmProxy }}
      status={STATUS.RESOLVED}
    />
  );

describe('HdmTab', () => {
  afterEach(() => {
    jest.clearAllMocks();
  });

  it('shows a loading placeholder while keys are pending', () => {
    useAPI.mockReturnValue({ response: null, status: STATUS.PENDING });

    const { container } = renderHdmTab();

    expect(
      container.querySelector('.react-loading-skeleton')
    ).toBeInTheDocument();
  });

  it('requests keys for the host and shows the hostgroup-proxy notice', () => {
    useAPI.mockReturnValue({
      response: [{ name: 'role' }, { name: 'environment' }],
      status: STATUS.RESOLVED,
    });

    renderHdmTab();

    expect(useAPI).toHaveBeenCalledWith(
      'get',
      `${window.location.origin}/foreman_hdm/hosts/test-host/keys`
    );
    expect(screen.getByText('role')).toBeInTheDocument();
    expect(screen.getByText('environment')).toBeInTheDocument();
    expect(
      screen.getByText(
        'Using HDM Proxy from Hostgroup because Host has no HDM Proxy configured.'
      )
    ).toBeInTheDocument();
  });

  it('hides the hostgroup-proxy notice when the host has a proxy', () => {
    useAPI.mockReturnValue({ response: [], status: STATUS.RESOLVED });

    renderHdmTab({ id: 12 });

    expect(
      screen.queryByText(
        'Using HDM Proxy from Hostgroup because Host has no HDM Proxy configured.'
      )
    ).not.toBeInTheDocument();
  });

  it('shows an error state when fetching HDM data fails', () => {
    useAPI.mockReturnValue({ response: null, status: STATUS.ERROR });

    renderHdmTab();

    expect(screen.getByText('Could not fetch HDM data.')).toBeInTheDocument();
    expect(
      screen.getByText(
        'Using HDM Proxy from Hostgroup because Host has no HDM Proxy configured.'
      )
    ).toBeInTheDocument();
  });
});
