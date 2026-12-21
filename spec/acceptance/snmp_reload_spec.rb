# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with snmpd reload' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        manage_client => true,
        snmp_config   => ['mibs :'],
        location      => 'Server Room',
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  # snmpd rereads its configuration with the privileges it dropped to
  describe command('systemctl reload snmpd && sleep 2 && snmpget -v 2c -c public 127.0.0.1 .1.3.6.1.2.1.1.6.0') do
    its(:stdout) { is_expected.to match %r{STRING: "Server Room"} }
    its(:exit_status) { is_expected.to eq 0 }
  end
end
