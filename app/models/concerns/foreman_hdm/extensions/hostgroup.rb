module ForemanHdm
  module Extensions
    module Hostgroup
      extend ActiveSupport::Concern

      included do
        nested_attribute_for(*(nested_attribute_fields + [:hdm_proxy_id]).uniq)
      end
    end
  end
end
