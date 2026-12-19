# frozen_string_literal: true

require 'spec_helper'

describe 'snmp::snmpv3_usm_hash' do
  describe 'with MD5 hash (RFC-3414 A.3.1)' do
    it {
      is_expected.to run.with_params('MD5',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_return('0x526f5eed9fcce26f8964c2930787d82b')
    }
  end

  describe 'with SHA1 hash (RFC-3414 A.3.2)' do
    it {
      is_expected.to run.with_params('SHA',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_return('0x6695febc9288e36282235fc7151f128497b38f3f')
    }
  end

  describe 'with SHA1 hash and truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA',
                                     '0x000000000000000000000002',
                                     'maplesyrup',
                                     128)
                        .and_return('0x6695febc9288e36282235fc7151f1284')
    }
  end

  describe 'with SHA-384 hash' do
    it {
      is_expected.to run.with_params('SHA-384',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_return('0x3b298f16164a11184279d5432bf169e2d2a48307de02b3d3f7e2b4f36eb6f0455a53689a3937eea07319a633d2ccba78')
    }
  end

  describe 'with SHA-384 hash and truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA-384',
                                     '0x000000000000000000000002',
                                     'maplesyrup',
                                     128)
                        .and_return('0x3b298f16164a11184279d5432bf169e2')
    }
  end

  describe 'with SHA-512 hash' do
    it {
      is_expected.to run.with_params('SHA-512',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_return('0x22a5a36cedfcc085807a128d7bc6c2382167ad6c0dbc5fdff856740f3d84c099ad1ea87a8db096714d9788bd544047c9021e4229ce27e4c0a69250adfcffbb0b')
    }
  end

  describe 'with SHA-512 hash and truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA-512',
                                     '0x000000000000000000000002',
                                     'maplesyrup',
                                     128)
                        .and_return('0x22a5a36cedfcc085807a128d7bc6c238')
    }
  end
end
