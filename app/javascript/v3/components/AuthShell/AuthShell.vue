<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useMapGetter } from 'dashboard/composables/store';

const { t } = useI18n();
const globalConfig = useMapGetter('globalConfig/get');

const currentYear = new Date().getFullYear();

const legalLinks = computed(() =>
  [
    { url: globalConfig.value.termsURL, label: t('AUTH_SHELL.TERMS') },
    { url: globalConfig.value.privacyURL, label: t('AUTH_SHELL.PRIVACY') },
  ].filter(link => link.url)
);
</script>

<template>
  <div class="grid w-full min-h-screen lg:grid-cols-2">
    <aside
      class="relative hidden overflow-hidden text-white bg-n-brand-navy p-12 lg:flex lg:flex-col lg:justify-between"
    >
      <div
        class="absolute rounded-full -end-24 -top-24 size-96 bg-n-brand/20 blur-3xl"
      />
      <div
        class="absolute rounded-full -bottom-32 -start-16 size-96 bg-n-brand-navy-soft/30 blur-3xl"
      />
      <img
        :src="globalConfig.logoDark || globalConfig.logo"
        :alt="globalConfig.installationName"
        class="relative block w-auto h-14 me-auto"
      />
      <div class="relative max-w-md">
        <p class="text-3xl font-semibold leading-tight">
          {{ $t('AUTH_SHELL.TAGLINE') }}
        </p>
        <p class="mt-4 text-base text-white/70">
          {{ $t('AUTH_SHELL.DESCRIPTION') }}
        </p>
      </div>
      <p class="relative flex flex-wrap text-xs gap-x-2 text-white/50">
        <span>
          {{
            $t('AUTH_SHELL.COPYRIGHT', {
              year: currentYear,
              name: globalConfig.installationName,
            })
          }}
        </span>
        <a
          v-for="link in legalLinks"
          :key="link.url"
          :href="link.url"
          target="_blank"
          rel="noopener noreferrer"
          class="text-white/80 hover:text-white before:content-['·'] before:me-2 before:text-white/50"
        >
          {{ link.label }}
        </a>
      </p>
    </aside>
    <main
      class="flex items-center justify-center px-4 py-12 bg-n-background sm:px-6"
    >
      <div class="w-full max-w-md">
        <img
          :src="globalConfig.logo"
          :alt="globalConfig.installationName"
          class="block w-auto h-8 mb-8 lg:hidden dark:hidden"
        />
        <img
          v-if="globalConfig.logoDark"
          :src="globalConfig.logoDark"
          :alt="globalConfig.installationName"
          class="hidden w-auto h-8 mb-8 lg:hidden dark:block dark:lg:hidden"
        />
        <slot />
      </div>
    </main>
  </div>
</template>
