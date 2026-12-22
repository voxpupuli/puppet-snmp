# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with snmptrapd.socket', if: fact('os.family') == 'Debian' do
  context 'with snmptrapd running' do
    it 'starts snmptrapd idempotently' do
      pp = %(
        class { 'snmp':
          trap_service_ensure => 'running',
          trap_service_enable => true,
        }
      )
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    %w[snmptrapd.socket snmptrapd.service].each do |unit|
      describe service(unit) do
        it { is_expected.to be_enabled }
        it { is_expected.to be_running }
      end
    end

    describe port(162) do
      it { is_expected.to be_listening.with('udp') }
    end
  end

  context 'with snmptrapd stopped' do
    it 'stops snmptrapd idempotently' do
      pp = %(
        class { 'snmp': }
      )
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    %w[snmptrapd.socket snmptrapd.service].each do |unit|
      describe service(unit) do
        it { is_expected.not_to be_running }
      end
    end

    describe service('snmptrapd.socket') do
      it { is_expected.not_to be_enabled }
    end

    describe port(162) do
      it { is_expected.not_to be_listening.with('udp') }
    end
  end
end
