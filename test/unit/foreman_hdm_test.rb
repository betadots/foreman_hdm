require 'test_plugin_helper'

class ForemanHdmTest < ActiveSupport::TestCase
  setup do
    User.current = User.find_by(login: 'admin')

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
  end

  test 'HDM proxy can be set on hostgroups and inherited by hosts' do
    assert_includes Hostgroup.registered_smart_proxies.keys, :hdm_proxy
    assert_includes Hostgroup.nested_attribute_fields, :hdm_proxy_id
    assert_includes Host::Managed.registered_smart_proxies.keys, :hdm_proxy
    assert_includes Host::Managed.allocate.hostgroup_inherited_attributes, 'hdm_proxy_id'
  end

  test 'host returns the HDM proxy values' do
    host = FactoryBot.create(:host, hdm_proxy: @host_hdm_proxy)
    host.extend(ForemanHdm::Extensions::Host)

    assert_equal @host_hdm_proxy, host.hdm_proxy
    assert_equal @host_hdm_proxy_id, host.hdm_proxy_id
    assert_equal @host_hdm_proxy_name, host.hdm_proxy_name

    assert_nil host.hostgroup_hdm_proxy
    assert_nil host.hostgroup_hdm_proxy_id
    assert_nil host.hostgroup_hdm_proxy_name
  end

  test 'host returns the HDM proxy values inherited from its hostgroup' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hdm_proxy: @host_hdm_proxy, hostgroup: hostgroup)
    host.extend(ForemanHdm::Extensions::Host)

    assert_equal @host_hdm_proxy, host.hdm_proxy
    assert_equal @host_hdm_proxy_id, host.hdm_proxy_id
    assert_equal @host_hdm_proxy_name, host.hdm_proxy_name

    assert_equal @hostgroup_hdm_proxy, host.hostgroup_hdm_proxy
    assert_equal @hostgroup_hdm_proxy_id, host.hostgroup_hdm_proxy_id
    assert_equal @hostgroup_hdm_proxy_name, host.hostgroup_hdm_proxy_name
  end

  test 'hosts API extension renders inherited HDM proxy details' do
    hostgroup = FactoryBot.create(:hostgroup, hdm_proxy: @hostgroup_hdm_proxy)
    host = FactoryBot.create(:host, hostgroup: hostgroup)
    host.extend(ForemanHdm::Extensions::Host)
    rendered = Rabl.render(
      host,
      'api/v2/hosts/hdm',
      :format => :json,
      view_path: File.expand_path('../../app/views', __dir__)
    )

    assert_equal(
      {
        'hostgroup_hdm_proxy' => @hostgroup_hdm_proxy.slice(:name, :id, :url),
        'hostgroup_hdm_proxy_id' => @hostgroup_hdm_proxy_id,
        'hostgroup_hdm_proxy_name' => @hostgroup_hdm_proxy_name
      },
      JSON.parse(rendered)
    )
  end

  test 'engine registers HDM API template, global JavaScript, and permission' do
    plugin = Foreman::Plugin.find(:foreman_hdm)

    assert_includes plugin.rabl_template_extensions('api/v2/hosts/main'), 'api/v2/hosts/hdm'
    assert_includes plugin.global_js_files, 'global'
    assert_includes plugin.permission_names, :view_foreman_hdm
  end
end
