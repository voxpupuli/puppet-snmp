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

  describe 'with SHA-256 hash' do
    it {
      is_expected.to run.with_params('SHA-256',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_return('0x8982e0e549e866db361a6b625d84cccc11162d453ee8ce3a6445c2d6776f0f8b')
    }
  end

  describe 'with SHA-256 hash and truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA-256',
                                     '0x000000000000000000000002',
                                     'maplesyrup',
                                     128)
                        .and_return('0x8982e0e549e866db361a6b625d84cccc')
    }
  end

  describe 'with SHA-256 hash and truncated to 256 bits' do
    it {
      is_expected.to run.with_params('SHA-256',
                                     '0x000000000000000000000002',
                                     'maplesyrup',
                                     256)
                        .and_return('0x8982e0e549e866db361a6b625d84cccc11162d453ee8ce3a6445c2d6776f0f8b')
    }
  end

  # Keys for an AES-256 user longer than the authentication digest, as stored
  # by Net-SNMP 5.9.1 in /var/lib/net-snmp/snmpd.conf after
  # `createUser <user> <authtype> "authpass123" AES-256 "privpass456"`.
  describe 'with SHA1 hash extended to 256 bits' do
    it {
      is_expected.to run.with_params('SHA',
                                     '0x80001f88808cbaf97fabc71a6b00000000',
                                     'privpass456',
                                     256)
                        .and_return('0x445e237b2f3e6884865237ee48f94431dabf8583c99bba67122906bffccc9605')
    }
  end

  describe 'with MD5 hash extended to 256 bits' do
    it {
      is_expected.to run.with_params('MD5',
                                     '0x80001f88808cbaf97fabc71a6b00000000',
                                     'privpass456',
                                     256)
                        .and_return('0x70ca98972b44a8df72cf471d9fdae6444cdc58593ad005a2a7963670816350d0')
    }
  end

  describe 'with SHA-256 hash for an AES-256 key' do
    it {
      is_expected.to run.with_params('SHA-256',
                                     '0x80001f88808cbaf97fabc71a6b00000000',
                                     'privpass456',
                                     256)
                        .and_return('0x0ba772370e72de034ea9e8d132aa9236c728978ec136002fdcfb5b5d64f9aef3')
    }
  end

  describe 'with SHA-384 hash' do
    it {
      is_expected.to run.with_params('SHA-384', '0x000000000000000000000002', 'maplesyrup')
                        .and_return('0x3b298f16164a11184279d5432bf169e2d2a48307de02b3d3f7e2b4f36eb6f0455a53689a3937eea07319a633d2ccba78')
    }
  end

  describe 'with SHA-384 hash truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA-384', '0x000000000000000000000002', 'maplesyrup', 128)
                        .and_return('0x3b298f16164a11184279d5432bf169e2')
    }
  end

  describe 'with SHA-384 hash extended to 256 bits for AES-256' do
    it {
      is_expected.to run.with_params('SHA-384',
                                     '0x80001f88808cbaf97fabc71a6b00000000',
                                     'privpass456',
                                     256)
                        .and_return('0x94fa31d233413bb7b42ff72b452ff56448a2d7f61cc2a9283da103baec7c8c91')
    }
  end

  describe 'with SHA-512 hash' do
    it {
      is_expected.to run.with_params('SHA-512', '0x000000000000000000000002', 'maplesyrup')
                        .and_return('0x22a5a36cedfcc085807a128d7bc6c2382167ad6c0dbc5fdff856740f3d84c099ad1ea87a8db096714d9788bd544047c9021e4229ce27e4c0a69250adfcffbb0b')
    }
  end

  describe 'with SHA-512 hash truncated to 128 bits' do
    it {
      is_expected.to run.with_params('SHA-512', '0x000000000000000000000002', 'maplesyrup', 128)
                        .and_return('0x22a5a36cedfcc085807a128d7bc6c238')
    }
  end

  describe 'with SHA-512 hash truncated to 128 bits for AES' do
    it {
      is_expected.to run.with_params('SHA-512', '0x80001f88808cbaf97fabc71a6b00000000', 'privpass456', 128)
                        .and_return('0x5df8febcf2f2b415566ba24a35710e90')
    }
  end

  describe 'with SHA-512 hash extended to 256 bits for AES-256' do
    it {
      is_expected.to run.with_params('SHA-512',
                                     '0x80001f88808cbaf97fabc71a6b00000000',
                                     'privpass456',
                                     256)
                        .and_return('0x5df8febcf2f2b415566ba24a35710e90f6e7aa97ced1a4833388cd9e442e1732')
    }
  end

  describe 'with unsupported authentication type' do
    it {
      is_expected.to run.with_params('SHA-999',
                                     '0x000000000000000000000002',
                                     'maplesyrup')
                        .and_raise_error(%r{expects a match for Enum})
    }
  end
end
