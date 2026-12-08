import { mount } from '@vue/test-utils';
import { ref } from 'vue';
import AppTopbar from '../AppTopbar.vue';

const globalConfig = ref({});
const currentUser = ref({});

vi.mock('dashboard/composables/store', () => ({
  useMapGetter: getter =>
    getter === 'getCurrentUser' ? currentUser : globalConfig,
}));

const mountTopbar = () =>
  mount(AppTopbar, {
    global: {
      stubs: { ColorSchemeToggle: true },
    },
  });

describe('AppTopbar', () => {
  beforeEach(() => {
    globalConfig.value = {
      installationName: 'Cuidado Digital',
      logo: '/brand-assets/cuidado/logo-horizontal-claro.png',
      logoDark: '/brand-assets/cuidado/logo-horizontal-escuro.png',
    };
    currentUser.value = { name: 'Maria da Silva', available_name: 'Maria' };
  });

  it('shows the light logo and the dark logo for each color scheme', () => {
    const [lightLogo, darkLogo] = mountTopbar().findAll('img');

    expect(lightLogo.attributes('src')).toBe(
      '/brand-assets/cuidado/logo-horizontal-claro.png'
    );
    expect(lightLogo.classes()).toContain('dark:hidden');
    expect(darkLogo.attributes('src')).toBe(
      '/brand-assets/cuidado/logo-horizontal-escuro.png'
    );
    expect(darkLogo.classes()).toContain('dark:block');
    expect(darkLogo.attributes('alt')).toBe('Cuidado Digital');
  });

  it('keeps the light logo in dark mode when no dark logo is configured', () => {
    globalConfig.value = {
      installationName: 'Cuidado Digital',
      logo: '/brand-assets/cuidado/logo-horizontal-claro.png',
    };
    const logos = mountTopbar().findAll('img');

    expect(logos).toHaveLength(1);
    expect(logos[0].classes()).not.toContain('dark:hidden');
  });

  it('shows the display name of the signed-in user', () => {
    const userName = mountTopbar().find('[data-test-id="topbar-user-name"]');

    expect(userName.text()).toBe('Maria');
  });

  it('places the logo before the user name and the theme toggle', () => {
    const html = mountTopbar().html();

    expect(html.indexOf('<img')).toBeLessThan(html.indexOf('topbar-user-name'));
    expect(html.indexOf('topbar-user-name')).toBeLessThan(
      html.indexOf('color-scheme-toggle-stub')
    );
  });
});
