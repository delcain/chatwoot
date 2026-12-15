# Cuidado Digital: an e-mail inbox without its own SMTP sends through the installation's SMTP (Amazon SES) as its own
# address only when Connect verified that domain in SES for this account. The list lives in the account's
# custom_attributes, which only the Platform API (Connect) can write; channel.verified_for_sending is not used because
# account administrators can edit it.
module ConnectSendingDomain
  def connect_verified_sending_domain?
    return false unless @inbox.inbox_type == 'Email'

    domain = @channel.email.to_s.split('@').last.to_s.downcase
    domains = Array(@account.custom_attributes.to_h['connect_verified_sending_domains']).map { |d| d.to_s.downcase }
    domain.present? && domains.include?(domain)
  end
end
