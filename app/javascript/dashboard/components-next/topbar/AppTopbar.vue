<script setup>
import { useMapGetter } from 'dashboard/composables/store';
import ColorSchemeToggle from './ColorSchemeToggle.vue';

const globalConfig = useMapGetter('globalConfig/get');
</script>

<template>
  <header
    class="flex items-center flex-shrink-0 h-12 gap-2 px-3 border-b border-n-weak bg-n-surface-1"
  >
    <ColorSchemeToggle />
    <div class="flex items-center ms-auto">
      <img
        :src="globalConfig.logo"
        :alt="globalConfig.installationName"
        class="block w-auto h-7"
        :class="{ 'dark:hidden': globalConfig.logoDark }"
      />
      <img
        v-if="globalConfig.logoDark"
        :src="globalConfig.logoDark"
        :alt="globalConfig.installationName"
        class="hidden w-auto h-7 dark:block"
      />
    </div>
  </header>
</template>
