import { registerReducer } from 'foremanReact/common/MountingService';
import { addGlobalFill } from 'foremanReact/components/common/Fill/GlobalFill';
import { registerRoutes } from 'foremanReact/routes/RoutingService';
import Routes from './src/Router/routes';
import reducers from './src/reducers';
import './global_index';

jest.mock('foremanReact/common/MountingService', () => ({
  registerReducer: jest.fn(),
}));
jest.mock('foremanReact/components/common/Fill/GlobalFill', () => ({
  addGlobalFill: jest.fn(),
}));
jest.mock('foremanReact/routes/RoutingService', () => ({
  registerRoutes: jest.fn(),
}));
jest.mock('./src/Extends/Host/HdmTab', () => ({
  __esModule: true,
  default: () => null,
}));
jest.mock('./src/Extends', () => ({}));

describe('global_index', () => {
  it('registers plugin reducers, routes, and HDM host details fill', () => {
    Object.entries(reducers).forEach(([key, reducer]) => {
      expect(registerReducer).toHaveBeenCalledWith(key, reducer);
    });
    expect(registerRoutes).toHaveBeenCalledWith('PluginHdm', Routes);

    expect(addGlobalFill).toHaveBeenCalledTimes(1);
    const [slot, fill, , priority, options] = addGlobalFill.mock.calls[0];
    expect([slot, fill, priority, options.title]).toEqual([
      'host-details-page-tabs',
      'HDM',
      490,
      'HDM',
    ]);
    expect(
      options.hideTab({
        hostDetails: { hdm_proxy: null, hostgroup_hdm_proxy: null },
      })
    ).toBe(true);
    expect(
      options.hideTab({
        hostDetails: { hdm_proxy: { id: 12 }, hostgroup_hdm_proxy: null },
      })
    ).toBe(false);
    expect(
      options.hideTab({
        hostDetails: { hdm_proxy: null, hostgroup_hdm_proxy: { id: 12 } },
      })
    ).toBe(false);
  });
});
