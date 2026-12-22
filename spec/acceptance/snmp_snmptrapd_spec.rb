# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with snmptrapd trap handlers' do
  it 'installs snmptrapd idempotently' do
    pp = %(
      file { '/usr/local/bin/traplog':
        ensure  => file,
        mode    => '0755',
        content => "#!/bin/sh\\ncat >> /tmp/traps.log\\n",
        before  => Class['snmp'],
      }
      class { 'snmp':
        manage_client       => true,
        snmp_config         => ['mibs :'],
        trap_service_ensure => 'running',
        trap_service_enable => true,
        trap_handlers       => ['default /usr/local/bin/traplog'],
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe service('snmptrapd') do
    it { is_expected.to be_enabled }
    it { is_expected.to be_running }
  end

  describe file('/etc/snmp/snmptrapd.conf') do
    it { is_expected.to contain 'authCommunity log,execute,net public' }
    it { is_expected.to contain 'traphandle default /usr/local/bin/traplog' }
  end

  # SNMPv2-MIB::coldStart
  describe command('snmptrap -v 2c -c public 127.0.0.1:162 "" .1.3.6.1.6.3.1.1.5.1 && sleep 2 && cat /tmp/traps.log') do
    its(:stdout) { is_expected.to match %r{coldStart|6\.3\.1\.1\.5\.1} }
    its(:exit_status) { is_expected.to eq 0 }
  end
end
