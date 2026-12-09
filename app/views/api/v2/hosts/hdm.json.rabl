node :hostgroup_hdm_proxy do |host|
  host&.hostgroup&.hdm_proxy&.slice(:name, :id, :url) if host&.hostgroup&.hdm_proxy
end

attributes :hostgroup_hdm_proxy
attributes :hostgroup_hdm_proxy_id
attributes :hostgroup_hdm_proxy_name
