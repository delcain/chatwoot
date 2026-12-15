// Fork (Connect, 15/12/2026): an inbox fed by a catch-all or by aliases of the client's domain receives mail sent to
// any address of that domain. Chatwoot's reply-all puts those addresses in Cc; the copy would come back through the
// catch-all into the same conversation as a message "from" the client. Addresses of the inbox's own domain are
// therefore left out of the prefilled Cc and Bcc; the agent can still add one by hand.
const domainOf = email => {
  const at = (email || '').trim().lastIndexOf('@');
  return at < 0
    ? ''
    : email
        .trim()
        .slice(at + 1)
        .toLowerCase();
};

export const withoutOwnDomain = (emails, inboxEmail) => {
  const own = domainOf(inboxEmail);
  if (!own) return emails;
  return emails.filter(email => domainOf(email) !== own);
};
