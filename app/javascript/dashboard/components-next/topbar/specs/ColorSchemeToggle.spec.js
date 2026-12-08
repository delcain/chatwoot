import { mount, flushPromises } from '@vue/test-utils';
import ColorSchemeToggle from '../ColorSchemeToggle.vue';
import { LocalStorage } from 'shared/helpers/localStorage';
import { LOCAL_STORAGE_KEYS } from 'dashboard/constants/localStorage';

vi.mock('vue-i18n', () => ({
  useI18n: () => ({ t: key => key }),
}));

const mountToggle = () => mount(ColorSchemeToggle);

const mockSystemDarkMode = isDark => {
  window.matchMedia = vi.fn().mockReturnValue({ matches: isDark });
};

describe('ColorSchemeToggle', () => {
  beforeEach(() => {
    LocalStorage.clearAll();
    document.body.classList.remove('dark');
    mockSystemDarkMode(false);
  });

  it('switches from light to dark and stores the choice', async () => {
    const wrapper = mountToggle();

    expect(wrapper.attributes('aria-label')).toBe(
      'TOPBAR.COLOR_SCHEME.SWITCH_TO_DARK'
    );

    await wrapper.trigger('click');
    await flushPromises();

    expect(LocalStorage.get(LOCAL_STORAGE_KEYS.COLOR_SCHEME)).toBe('dark');
    expect(document.body.classList.contains('dark')).toBe(true);
    expect(wrapper.attributes('aria-label')).toBe(
      'TOPBAR.COLOR_SCHEME.SWITCH_TO_LIGHT'
    );
  });

  it('switches to light when the system theme is dark and the scheme is auto', async () => {
    mockSystemDarkMode(true);
    document.body.classList.add('dark');
    const wrapper = mountToggle();

    await wrapper.trigger('click');
    await flushPromises();

    expect(LocalStorage.get(LOCAL_STORAGE_KEYS.COLOR_SCHEME)).toBe('light');
    expect(document.body.classList.contains('dark')).toBe(false);
  });

  it('follows theme changes made elsewhere, such as the command bar', async () => {
    const wrapper = mountToggle();

    document.body.classList.add('dark');
    await flushPromises();

    expect(wrapper.attributes('aria-label')).toBe(
      'TOPBAR.COLOR_SCHEME.SWITCH_TO_LIGHT'
    );
  });
});
