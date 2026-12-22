# frozen_string_literal: true

etcd_installation_binary 'default' do
  action :create
end

etcd_service_manager_systemd 'default' do
  auto_compaction_mode 'periodic'
  auto_compaction_retention '24h'
  strict_reconfig_check false
  pre_vote true
  action :start
end
