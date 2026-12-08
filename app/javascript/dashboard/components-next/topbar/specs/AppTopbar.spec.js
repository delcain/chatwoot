import { mount } from '@vue/test-utils';
import { ref } from 'vue';
import AppTopbar from '../AppTopbar.vue';

const globalConfig = ref({});

vi.mock('dashboard/composables/store', () => ({
  useMapGetter: () => globalConfig,
}));

const mountTopbar = () =>
  mount(AppTopbar, {
    global: {
      stubs: { ColorSchemeToggle: true },
    },
  });

describe('AppTopbar', () => {
  it('shows the light logo and the dark logo for each color scheme', () => {
    globalConfig.value = {
      installationName: 'Cuidado Digital',
      logo: '/brand-assets/cuidado/logo.png',
      logoDark: '/brand-assets/cuidado/logo-dark.png',
    };
    const [lightLogo, darkLogo] = mountTopbar().findAll('img');

    expect(lightLogo.attributes('src')).toBe('/brand-assets/cuidado/logo.png');
    expect(lightLogo.classes()).toContain('dark:hidden');
    expect(darkLogo.attributes('src')).toBe(
      '/brand-assets/cuidado/logo-dark.png'
    );
    expect(darkLogo.classes()).toContain('dark:block');
    expect(darkLogo.attributes('alt')).toBe('Cuidado Digital');
  });

  it('keeps the light logo in dark mode when no dark logo is configured', () => {
    globalConfig.value = {
      installationName: 'Cuidado Digital',
      logo: '/brand-assets/cuidado/logo.png',
    };
    const logos = mountTopbar().findAll('img');

    expect(logos).toHaveLength(1);
    expect(logos[0].classes()).not.toContain('dark:hidden');
  });
});
