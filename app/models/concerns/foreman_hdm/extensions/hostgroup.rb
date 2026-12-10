module ForemanHdm
  module Extensions
    module Hostgroup
      extend ActiveSupport::Concern

      prepended do
        nested_attribute_for(*(nested_attribute_fields + [:hdm_proxy_id]).uniq)
      end

      def hdm_proxy
        if ancestry.present?
          SmartProxy.find_by(id: inherited_hdm_proxy_id)
        else
          super
        end
      end
    end
  end
end
