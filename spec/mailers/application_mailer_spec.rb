require 'rails_helper'
require Rails.root.join 'spec/mailers/administrator_notifications/shared/smtp_config_shared.rb'

# Cuidado Digital: emails follow the account language (pt_BR templates and subjects) and,
# when there is no account, the installation language from DEFAULT_LOCALE.
RSpec.describe ApplicationMailer do
  include_context 'with smtp config'

  let(:account) { create(:account, locale: 'pt_BR') }
  let(:agent) { create(:user, email: 'agent@example.com', account: account) }
  let(:conversation) { create(:conversation, account: account, assignee: agent) }

  it 'renders agent notifications in Portuguese for a pt_BR account' do
    mailer = AgentNotifications::ConversationNotificationsMailer.with(account: account)
    mail = mailer.conversation_assignment(conversation, agent, nil).deliver_now

    expect(mail.subject).to eq("#{agent.available_name}, a conversa [ID - #{conversation.display_id}] foi atribuída a você")
    expect(mail.body.encoded).to include('Uma nova conversa foi atribuída a você.')
  end

  it 'renders administrator notifications in Portuguese for a pt_BR account' do
    create(:user, :administrator, email: 'admin@example.com', account: account)
    mail = AdministratorNotifications::IntegrationsNotificationMailer.with(account: account).slack_disconnect.deliver_now

    expect(mail.subject).to eq('A sua integração com o Slack expirou')
    expect(mail.body.encoded).to include('A sua integração com o Slack expirou')
  end

  it 'keeps English for an English account' do
    english_account = create(:account, locale: 'en')
    create(:user, :administrator, email: 'admin@example.com', account: english_account)
    mail = AdministratorNotifications::IntegrationsNotificationMailer.with(account: english_account).slack_disconnect.deliver_now

    expect(mail.subject).to eq('Your Slack integration has expired')
  end

  it 'uses DEFAULT_LOCALE when the mailer has no account' do
    user = create(:user, email: 'someone@example.com')

    with_modified_env('DEFAULT_LOCALE' => 'pt_BR') do
      mail = Devise.mailer.reset_password_instructions(user, 'token').deliver_now

      expect(mail.subject).to eq('Instruções para alteração de senha')
      expect(mail.body.encoded).to include('Trocar minha senha')
    end
  end

  it 'falls back to English when DEFAULT_LOCALE is not an available locale' do
    user = create(:user, email: 'someone@example.com')

    with_modified_env('DEFAULT_LOCALE' => 'xx') do
      mail = Devise.mailer.reset_password_instructions(user, 'token').deliver_now

      expect(mail.body.encoded).to include('Change my password')
    end
  end
end
