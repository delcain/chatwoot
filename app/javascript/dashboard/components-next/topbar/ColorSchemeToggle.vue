<script setup>
import { ref, computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useMutationObserver } from '@vueuse/core';
import Button from 'dashboard/components-next/button/Button.vue';
import { LocalStorage } from 'shared/helpers/localStorage';
import { LOCAL_STORAGE_KEYS } from 'dashboard/constants/localStorage';
import { setColorTheme } from 'dashboard/helper/themeHelper';

const { t } = useI18n();

const isDarkActive = () => document.body.classList.contains('dark');

const isDark = ref(isDarkActive());

// The theme can also change from the command bar or the OS (when set to auto),
// so the icon follows the class on <body> instead of keeping its own state.
useMutationObserver(
  document.body,
  () => {
    isDark.value = isDarkActive();
  },
  { attributes: true, attributeFilter: ['class'] }
);

const label = computed(() => {
  if (isDark.value) {
    return t('TOPBAR.COLOR_SCHEME.SWITCH_TO_LIGHT');
  }
  return t('TOPBAR.COLOR_SCHEME.SWITCH_TO_DARK');
});

const icon = computed(() => (isDark.value ? 'i-lucide-sun' : 'i-lucide-moon'));

const toggleColorScheme = () => {
  const nextScheme = isDark.value ? 'light' : 'dark';
  LocalStorage.set(LOCAL_STORAGE_KEYS.COLOR_SCHEME, nextScheme);
  setColorTheme(window.matchMedia('(prefers-color-scheme: dark)').matches);
};
</script>

<template>
  <Button
    v-tooltip.bottom-start="label"
    :icon="icon"
    :aria-label="label"
    variant="ghost"
    color="slate"
    size="sm"
    @click="toggleColorScheme"
  />
</template>
