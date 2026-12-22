# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with rw communities' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        manage_client => true,
        snmp_config   => ['mibs :'],
        rw_community  => 'private',
        rw_community6 => 'private6',
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe file('/etc/snmp/snmpd.conf') do
    it { is_expected.to contain 'rwcommunity private 127.0.0.1' }
    it { is_expected.to contain 'rwcommunity6 private6 ::1' }
    it { is_expected.not_to contain 'rocommunity6 private6' }
  end

  # UCD-SNMP-MIB::versionDoDebugging.0 is writable, so a set only succeeds with write access
  { 'private' => '127.0.0.1', 'private6' => 'udp6:[::1]' }.each do |community, agent|
    describe command("snmpset -v 2c -c #{community} #{agent} .1.3.6.1.4.1.2021.100.13.0 i 0") do
      its(:exit_status) { is_expected.to eq 0 }
    end
  end
end
