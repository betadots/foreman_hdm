require 'test_plugin_helper'

class KeysControllerTest < ActionController::TestCase
  tests ForemanHdm::KeysController

  setup do
    User.current = User.find_by(login: 'admin')

    @routes = ForemanHdm::Engine.routes

    @host_id = 'test-host'

    @hostgroup_hdm_proxy_id = 1
    @hostgroup_hdm_proxy_name = 'HDM Proxy (hostgroup)'
    @hostgroup_hdm_proxy_url = 'https://hdm-proxy-hostgroup.local'
    @hostgroup_hdm_proxy = FactoryBot.create(:smart_proxy,
      :id => @hostgroup_hdm_proxy_id,
      :name => @hostgroup_hdm_proxy_name,
      :url => @hostgroup_hdm_proxy_url,
      :features => [FactoryBot.create(:feature, { name: 'Hdm' })])

    @host_hdm_proxy_id = 2
    @host_hdm_proxy_name = 'HDM Proxy (host)'
    @host_hdm_proxy_url = 'https://hdm-proxy-host.local'
    @host_hdm_proxy = FactoryBot.create(:smart_proxy,
      :id => @host_hdm_proxy_id,
      :name => @host_hdm_proxy_name,
      :url => @host_hdm_proxy_url,
      :features => [FactoryBot.create(:feature, { name: 'Hdm' })])

    @hdm_api = mock('HDM API')
    @host = mock('Host')
  end

  test '#index returns keys from the host-specific proxy' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hdm_proxy: @host_hdm_proxy, hostgroup: hostgroup)
    keys = [{ 'name' => 'role', 'value' => 'web' }]

    expect_host(host)
    ProxyAPI::Hdm.expects(:new).with(url: @host_hdm_proxy.url).at_least(1).returns(@hdm_api)
    @hdm_api.expects(:keys).with(host).at_least(1).returns(keys)

    get :index, params: { host_id: @host_id }, session: set_session_user

    assert_response :success
    assert_equal keys.to_s, response.body
  end

  test '#index returns keys from the hostgroup proxy' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hostgroup: hostgroup)
    keys = [{ 'name' => 'role', 'value' => 'web' }]

    expect_host(host)
    ProxyAPI::Hdm.expects(:new).with(url: @hostgroup_hdm_proxy.url).at_least(1).returns(@hdm_api)
    @hdm_api.expects(:keys).with(host).at_least(1).returns(keys)

    get :index, params: { host_id: @host_id }, session: set_session_user

    assert_response :success
    assert_equal keys.to_s, response.body
  end

  test '#show returns the requested key using the host-specific proxy' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hdm_proxy: @host_hdm_proxy, hostgroup: hostgroup)
    key = { 'name' => 'role', 'value' => 'web' }

    expect_host(host)
    ProxyAPI::Hdm.expects(:new).with(url: @host_hdm_proxy.url).at_least(1).returns(@hdm_api)
    @hdm_api.expects(:key).with(host, 'role').at_least(1).returns(key)

    get :show, params: { host_id: @host_id, id: 'role' }, session: set_session_user

    assert_response :success
    assert_equal key.to_s, response.body
  end

  test '#show returns the requested key using the hostgroup proxy' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hostgroup: hostgroup)
    key = { 'name' => 'role', 'value' => 'web' }

    expect_host(host)
    ProxyAPI::Hdm.expects(:new).with(url: @hostgroup_hdm_proxy.url).at_least(1).returns(@hdm_api)
    @hdm_api.expects(:key).with(host, 'role').at_least(1).returns(key)

    get :show, params: { host_id: @host_id, id: 'role' }, session: set_session_user

    assert_response :success
    assert_equal key.to_s, response.body
  end

  private

  def expect_host(host)
    ::Host.expects(:friendly).at_least(1).returns(@host)
    @host.expects(:find).with(@host_id).at_least(1).returns(host)
  end
end
