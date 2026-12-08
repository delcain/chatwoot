import { mount } from '@vue/test-utils';
import { ref } from 'vue';
import AuthShell from '../AuthShell.vue';

const globalConfig = ref({});

vi.mock('dashboard/composables/store', () => ({
  useMapGetter: () => globalConfig,
}));

vi.mock('vue-i18n', () => ({
  useI18n: () => ({ t: key => key }),
}));

const mountShell = () =>
  mount(AuthShell, {
    slots: { default: '<form data-test-id="login-form" />' },
    global: { mocks: { $t: key => key } },
  });

describe('AuthShell', () => {
  beforeEach(() => {
    globalConfig.value = {
      installationName: 'Cuidado Digital',
      logo: '/brand-assets/cuidado/logo-horizontal-claro.png',
      logoDark: '/brand-assets/cuidado/logo-horizontal-escuro.png',
      termsURL: 'https://cuidadodigital.com.br/termo-de-uso/',
      privacyURL: 'https://cuidadodigital.com.br/politica-de-privacidade/',
    };
  });

  it('renders the page content next to the brand aside', () => {
    const wrapper = mountShell();

    expect(wrapper.find('aside').exists()).toBe(true);
    expect(wrapper.find('main [data-test-id="login-form"]').exists()).toBe(
      true
    );
  });

  it('uses the dark logo on the always-navy brand aside', () => {
    const asideLogo = mountShell().find('aside img');

    expect(asideLogo.attributes('src')).toBe(
      '/brand-assets/cuidado/logo-horizontal-escuro.png'
    );
  });

  it('links the configured terms and privacy pages', () => {
    const links = mountShell().findAll('aside a');

    expect(links.map(link => link.attributes('href'))).toEqual([
      'https://cuidadodigital.com.br/termo-de-uso/',
      'https://cuidadodigital.com.br/politica-de-privacidade/',
    ]);
  });

  it('hides legal links that are not configured', () => {
    globalConfig.value = { ...globalConfig.value, privacyURL: '' };
    const links = mountShell().findAll('aside a');

    expect(links).toHaveLength(1);
    expect(links[0].text()).toBe('AUTH_SHELL.TERMS');
  });
});
