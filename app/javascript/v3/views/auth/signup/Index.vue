<script setup>
import { computed } from 'vue';
import { useStore } from 'vuex';
import SignupForm from './components/Signup/Form.vue';
import AuthShell from '../../../components/AuthShell/AuthShell.vue';
import { useBranding } from 'shared/composables/useBranding';

const props = defineProps({
  shopifyPendingInstall: {
    type: String,
    default: '',
  },
});

const store = useStore();
const { replaceInstallationName } = useBranding();

const globalConfig = computed(() => store.getters['globalConfig/get']);
const isAChatwootInstance = computed(
  () => globalConfig.value.installationName === 'Chatwoot'
);
const isShopifySignup = computed(() => Boolean(props.shopifyPendingInstall));
const loginRoute = computed(() => {
  const route = { name: 'login' };
  if (!isShopifySignup.value) return route;

  const redirectUrl = `settings/integrations/shopify?shopify_pending_install=${props.shopifyPendingInstall}`;
  return { ...route, query: { redirect_url: redirectUrl } };
});
</script>

<template>
  <AuthShell>
    <div class="mb-8">
      <h1 class="text-2xl font-semibold tracking-tight text-n-slate-12">
        {{
          isShopifySignup
            ? replaceInstallationName($t('REGISTER.SHOPIFY.TITLE'))
            : isAChatwootInstance
              ? $t('REGISTER.GET_STARTED')
              : $t('REGISTER.TRY_WOOT')
        }}
      </h1>
      <p v-if="isShopifySignup" class="mt-2 text-sm text-n-slate-11">
        {{ replaceInstallationName($t('REGISTER.SHOPIFY.DESCRIPTION')) }}
      </p>
      <p class="mt-2 text-sm text-n-slate-11">
        {{ $t('REGISTER.HAVE_AN_ACCOUNT') }}{{ ' '
        }}<router-link class="text-link" :to="loginRoute">
          {{ $t('LOGIN.SUBMIT') }}
        </router-link>
      </p>
    </div>
    <SignupForm :shopify-pending-install="shopifyPendingInstall" />
  </AuthShell>
</template>
