# frozen_string_literal: true

describe command('/opt/etcd/bin/etcdctl get /test --print-value-only') do
  its(:exit_status) { should eq 0 }
  its(:stdout) { should eql("a_test_value\n") }
end

describe command('/opt/etcd/bin/etcdctl get /delete') do
  its(:exit_status) { should eq 0 }
  its(:stdout) { should eq '' }
end

describe command('/opt/etcd/bin/etcdctl get /leased --print-value-only') do
  its(:exit_status) { should eq 0 }
  its(:stdout) { should eql("temporary\n") }
end
