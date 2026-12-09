class AddHdmProxyIdToHostgroups < ActiveRecord::Migration[6.1]
  def change
    add_column :hostgroups, :hdm_proxy_id, :integer
    add_foreign_key :hostgroups, :smart_proxies, column: :hdm_proxy_id, on_delete: :nullify
  end
end
