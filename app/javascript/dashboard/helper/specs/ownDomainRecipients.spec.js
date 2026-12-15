import { withoutOwnDomain } from '../ownDomainRecipients';

describe('withoutOwnDomain', () => {
  it('drops addresses of the inbox domain, in any case', () => {
    expect(
      withoutOwnDomain(
        [
          'teste@brbackups.com.br',
          'Vendas@BrBackups.com.br',
          'cliente@gmail.com',
        ],
        'brbackups@brbackups.com.br'
      )
    ).toEqual(['cliente@gmail.com']);
  });

  it('keeps subdomains and other domains', () => {
    expect(
      withoutOwnDomain(
        ['a@mail.brbackups.com.br', 'b@brbackups.com'],
        'brbackups@brbackups.com.br'
      )
    ).toEqual(['a@mail.brbackups.com.br', 'b@brbackups.com']);
  });

  it('changes nothing without an inbox address', () => {
    expect(withoutOwnDomain(['a@x.test'], '')).toEqual(['a@x.test']);
    expect(withoutOwnDomain(['a@x.test'], undefined)).toEqual(['a@x.test']);
  });
});
