module ForemanHdm
  class KeysController < ::ApplicationController
    before_action :find_host

    def index
      render body: proxy.keys(@host).as_json, content_type: 'application/json'
    end

    def show
      render body: proxy.key(@host, params[:id]).as_json, content_type: 'application/json'
    end

    private

    def proxy
      ::ProxyAPI::Hdm.new(url: (@host.hdm_proxy.presence || @host.hostgroup.hdm_proxy).url)
    end

    def find_host
      @host = ::Host.friendly.find(params[:host_id])
    end
  end
end
