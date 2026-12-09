module ForemanHdm
  module Extensions
    module Host
      extend ActiveSupport::Concern

      def hostgroup_inherited_attributes
        super + %w[hdm_proxy_id]
      end

      def hostgroup_hdm_proxy
        hostgroup&.hdm_proxy
      end

      def hostgroup_hdm_proxy_id
        hostgroup&.hdm_proxy_id
      end

      def hostgroup_hdm_proxy_name
        hostgroup&.hdm_proxy_name
      end
    end
  end
end
