# frozen_string_literal: true

etcd_service 'default' do
  etcd_bin_prefix '/opt/etcd/bin'
  action [:create, :start]
end
