require "openssl"

module Payments
  class CircleSignatureVerifier
    def initialize(secret: ENV["CIRCLE_WEBHOOK_SECRET"])
      @secret = secret
    end

    def secret_blank?
      @secret.blank?
    end

    def valid?(signature_header, payload)
      return false if secret_blank? || signature_header.blank?

      expected = OpenSSL::HMAC.hexdigest("SHA256", @secret, payload)
      ActiveSupport::SecurityUtils.secure_compare(signature_header, expected)
    end
  end
end
