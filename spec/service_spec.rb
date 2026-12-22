# frozen_string_literal: true

require 'spec_helper'
require 'yaml'

describe 'etcd_service_manager_systemd' do
  platform 'ubuntu', '24.04'
  step_into :etcd_service_manager_systemd

  context 'custom binary paths' do
    recipe do
      etcd_service_manager_systemd 'example' do
        etcd_bin_prefix '/opt/etcd/bin'
      end
      etcd_service_manager_systemd 'override' do
        etcd_bin_prefix '/opt/etcd/bin'
        etcd_bin '/custom/etcd'
      end
    end

    it 'uses the selected directory unless the executable is explicit' do
      expect(chef_run.systemd_unit('etcd-example.service').content[:Service][:ExecStart]).to start_with('/opt/etcd/bin/etcd ')
      expect(chef_run.systemd_unit('etcd-override.service').content[:Service][:ExecStart]).to start_with('/custom/etcd ')
    end
  end

  context 'configuring secure discovery' do
    recipe do
      etcd_service_manager_systemd 'discovery' do
        discovery_endpoints 'https://discovery.example:2379'
        discovery_dial_timeout 1_000_000_000
        discovery_request_timeout 2_000_000_000
        discovery_keepalive_time 3_000_000_000
        discovery_keepalive_timeout 4_000_000_000
        discovery_insecure_transport false
      end
    end

    it 'passes duration units to the etcd CLI' do
      command = chef_run.systemd_unit('etcd-discovery.service').content[:Service][:ExecStart]
      expect(command).to include('-discovery-dial-timeout=1000000000ns')
      expect(command).to include('-discovery-request-timeout=2000000000ns')
      expect(command).to include('-discovery-keepalive-time=3000000000ns')
      expect(command).to include('-discovery-keepalive-timeout=4000000000ns')
    end

    it 'explicitly disables insecure discovery transport' do
      command = chef_run.systemd_unit('etcd-discovery.service').content[:Service][:ExecStart]
      expect(command).to include('-discovery-insecure-transport=false')
    end
  end

  [nil, false, true].each do |setting|
    context "strict_reconfig_check #{setting.inspect}" do
      step_into :etcd_service
      recipe do
        etcd_service 'flags' do
          service_manager 'systemd'
          strict_reconfig_check setting unless setting.nil?
          action :start
        end
        etcd_service_manager_systemd 'yaml' do
          config_file '/etc/etcd/strict.yml'
          strict_reconfig_check setting unless setting.nil?
        end
      end

      it 'passes only explicit values through the service wrapper to the command line' do
        command = chef_run.systemd_unit('etcd-flags.service').content[:Service][:ExecStart]
        if setting.nil?
          expect(command).not_to include('-strict-reconfig-check')
        else
          expect(command).to include("-strict-reconfig-check=#{setting}")
        end
      end

      it 'writes a YAML boolean and preserves the false default' do
        expect(chef_run).to render_file('/etc/etcd/strict.yml').with_content { |content|
          expect(YAML.safe_load(content).fetch('strict-reconfig-check')).to eq(setting || false)
        }
      end
    end
  end

  context 'compaction and pre-vote settings' do
    recipe do
      etcd_service_manager_systemd 'periodic' do
        auto_compaction_mode 'periodic'
        auto_compaction_retention '24h'
        pre_vote false
      end
      etcd_service_manager_systemd 'revision' do
        config_file '/etc/etcd/revision.yml'
        auto_compaction_mode 'revision'
        auto_compaction_retention '1000'
        pre_vote true
      end
      etcd_service_manager_systemd 'default'
    end

    it 'passes durations and explicit false on the command line' do
      command = chef_run.systemd_unit('etcd-periodic.service').content[:Service][:ExecStart]
      expect(command).to include('-auto-compaction-mode=periodic', '-auto-compaction-retention=24h', '-pre-vote=false')
    end

    it 'renders revision retention as a string and pre-vote as a boolean' do
      expect(chef_run).to render_file('/etc/etcd/revision.yml').with_content { |content|
        expect(YAML.safe_load(content)).to include('auto-compaction-mode' => 'revision', 'auto-compaction-retention' => '1000', 'pre-vote' => true)
      }
    end

    it 'omits the new flags by default' do
      command = chef_run.systemd_unit('etcd-default.service').content[:Service][:ExecStart]
      expect(command).not_to include('-auto-compaction-mode')
      expect(command).not_to include('-pre-vote')
    end
  end

  context 'stopping an instance' do
    recipe do
      etcd_service_manager_systemd 'example' do
        action :stop
      end
    end

    it 'stops the systemd unit' do
      expect(chef_run).to stop_systemd_unit('etcd-example.service')
    end
  end

  context 'restarting an instance' do
    recipe do
      etcd_service_manager_systemd 'example' do
        action :restart
      end
    end

    it 'restarts the existing systemd unit' do
      expect(chef_run).to restart_systemd_unit('etcd-example.service')
    end
  end
  context 'deleting an instance' do
    recipe do
      etcd_service_manager_systemd 'example' do
        config_file '/etc/etcd/example.yml'
        wal_dir '/var/lib/etcd-wal/example'
        action :delete
      end
    end

    it 'removes configuration, data, WAL, logs and the legacy marker' do
      expect(chef_run).to delete_file('/etc/etcd/example.yml')
      expect(chef_run).to delete_directory('/example.etcd')
      expect(chef_run).to delete_directory('/var/lib/etcd-wal/example')
      expect(chef_run).to delete_file('/var/log/etcd-example.log')
      expect(chef_run).to delete_file('/etc/etcd-example-firstconverge')
    end
  end
end
