<script>
import { DEFAULT_REDIRECT_URL } from 'dashboard/constants/globals';
import { verifyPasswordToken } from '../../../api/auth';
import {
  getLoginRedirectURL,
  getMfaSignInURL,
} from '../../../helpers/AuthHelper';
import Spinner from 'shared/components/Spinner.vue';
import AuthShell from '../../../components/AuthShell/AuthShell.vue';

export default {
  components: { AuthShell, Spinner },
  props: {
    ssoAccountId: { type: String, default: '' },
    confirmationToken: {
      type: String,
      default: '',
    },
    redirectUrl: {
      type: String,
      default: '',
    },
  },
  mounted() {
    this.confirmToken();
  },
  methods: {
    async confirmToken() {
      try {
        const user = await verifyPasswordToken({
          confirmationToken: this.confirmationToken,
        });
        window.location =
          (user?.redirectUrl &&
            getMfaSignInURL({
              loginUrl: user.redirectUrl,
              redirectUrl: this.redirectUrl,
              ssoAccountId: this.ssoAccountId,
            })) ||
          getLoginRedirectURL({
            user,
            ssoAccountId: this.ssoAccountId,
            redirectUrl: this.redirectUrl,
          });
      } catch (error) {
        window.location = DEFAULT_REDIRECT_URL;
      }
    },
  },
};
</script>

<template>
  <AuthShell>
    <div class="flex items-center gap-2">
      <Spinner color-scheme="primary" size="" />
      <p class="text-n-slate-11">{{ $t('CONFIRM_EMAIL') }}</p>
    </div>
  </AuthShell>
</template>
