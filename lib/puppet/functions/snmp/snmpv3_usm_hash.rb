# snmpv3_usm_hash.rb --- Calculate SNMPv3 USM hash for a passphrase
Puppet::Functions.create_function(:'snmp::snmpv3_usm_hash') do
  # @api private
  # Calculate SNMPv3 USM hash for a passphrase
  #
  # The algorithm is implemented according to RFC-3414 sections A.2.1/A.2.2.
  #
  # @param authtype The authentication type to calculate. This must be 'SHA',
  # 'SHA-256', 'SHA-384', 'SHA-512' or 'MD5'.
  #
  # @param engine The SNMP engine used. The value is used as salt and must
  # match the value used by the SNMP daemon.
  #
  # @param passphrase The passphrase for which the hash is calculated.
  #
  # @param bits The length of the result in bits. A longer hash is truncated.
  # A shorter one is extended as described in draft-blumenthal-aes-usm-04
  # section 3.1.2.1, which is what Net-SNMP does for AES-192 and AES-256 keys.
  # If the function is used to calculate the key for the privacy protocol it
  # must be exactly the key length of that protocol (128 bits for DES and AES,
  # 256 bits for AES-256).
  #
  # @return [String] The calculated hash.
  #
  dispatch :snmpv3_usm_hash do
    required_param "Enum['SHA','SHA-256','SHA-384','SHA-512','MD5']", :authtype
    required_param 'String', :engine
    required_param 'String[8]', :passphrase
    optional_param 'Integer', :bits
    return_type 'String'
  end

  def snmpv3_usm_hash(authtype, engine, passphrase, bits = nil)
    require 'digest'

    # Create an instance of the selected digest
    digest_instance = case authtype
                      when 'SHA'
                        Digest::SHA1.new
                      when 'SHA-256'
                        Digest::SHA256.new
                      when 'SHA-384'
                        Digest::SHA384.new
                      when 'SHA-512'
                        Digest::SHA512.new
                      when 'MD5'
                        Digest::MD5.new
                      end

    # The hash will be calculated over exactly 1 megabyte filled using the
    # passphrase. We do not actually create a buffer that large but instead
    # use the incremental update functionality of the digest instance.
    remaining_chars = 1_048_576 # 1024 * 1024

    while remaining_chars.positive?
      if remaining_chars < passphrase.length
        # Only the first couple of characters are needed to fill the megabyte
        passphrase = passphrase.slice(0, remaining_chars)
      end

      # Update digest with the next part
      digest_instance << passphrase

      # Reduce remaining work by what we have done just now
      remaining_chars -= passphrase.length
    end

    # Use engine as salt (remove leading '0x' if found)
    salt = [engine.sub(%r{^0x}, '')].pack('H*')

    # Calculate hash
    hash = digest_instance.digest

    key = digest_instance.digest(hash + salt + hash)

    unless bits.nil?
      # Extend the key if it is too short for the requested length by
      # appending the digest of the key so far (draft-blumenthal-aes-usm-04
      # section 3.1.2.1), then truncate it to the requested length.
      key += digest_instance.digest(key) while key.bytesize * 8 < bits
      key = key.byteslice(0, bits / 8)
    end

    # Return digest as hexstring
    '0x' << key.unpack1('H*')
  end
end
