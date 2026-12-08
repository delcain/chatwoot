<script setup>
import { useMapGetter } from 'dashboard/composables/store';
import ColorSchemeToggle from './ColorSchemeToggle.vue';

const globalConfig = useMapGetter('globalConfig/get');
const currentUser = useMapGetter('getCurrentUser');
</script>

<template>
  <header
    class="flex items-center flex-shrink-0 h-12 gap-3 px-3 border-b border-n-weak bg-n-surface-1"
  >
    <div class="flex items-center flex-shrink-0">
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
    <div class="flex items-center min-w-0 gap-2 ms-auto">
      <span
        class="text-sm font-medium truncate text-n-slate-12"
        data-test-id="topbar-user-name"
      >
        {{ currentUser.available_name }}
      </span>
      <ColorSchemeToggle />
    </div>
  </header>
</template>
