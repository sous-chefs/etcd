# frozen_string_literal: true

describe command('/opt/etcd/bin/etcdctl member list') do
  its(:exit_status) { should eq 0 }
  its(:stdout) { should match(%r{started, default, http://localhost:2380, http://localhost:2379}) }
end

describe command('/opt/etcd/bin/etcdutl version') do
  its(:exit_status) { should eq 0 }
  its(:stdout) { should match(/^etcdutl version: 3.7.1/) }
end
