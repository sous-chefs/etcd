# frozen_string_literal: true

etcd_service 'default' do
  etcd_bin_prefix '/opt/etcd/bin'
  action [:create, :start]
end

etcd_key '/test' do
  etcd_bin_prefix '/opt/etcd/bin'
  value 'a_test_value'
end

execute 'seed key for deletion' do
  command ['/opt/etcd/bin/etcdctl', 'put', '/delete', 'delete']
  creates '/marker_etcd_key_delete'
end

file '/marker_etcd_key_delete'

etcd_key '/delete' do
  etcd_bin_prefix '/opt/etcd/bin'
  action :delete
end

etcd_key '/leased' do
  etcd_bin_prefix '/opt/etcd/bin'
  value 'temporary'
  ttl 300
end
