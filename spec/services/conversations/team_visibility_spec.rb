require 'rails_helper'

RSpec.describe Conversations::TeamVisibility do
  let(:account) { create(:account) }
  let(:inbox) { create(:inbox, account: account, enable_auto_assignment: false) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:colleague) { create(:user, account: account, role: :agent) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:own_team) { create(:team, account: account, allow_auto_assign: false) }
  let(:other_team) { create(:team, account: account, allow_auto_assign: false) }

  let!(:unowned) { create(:conversation, account: account, inbox: inbox) }
  let!(:of_own_team) { create(:conversation, account: account, inbox: inbox, team: own_team) }
  let!(:of_other_team) { create(:conversation, account: account, inbox: inbox, team: other_team) }
  let!(:of_colleague) { create(:conversation, account: account, inbox: inbox, assignee: colleague) }
  let!(:assigned_in_other_team) { create(:conversation, account: account, inbox: inbox, team: other_team) }
  let!(:participated) { create(:conversation, account: account, inbox: inbox, team: other_team) }

  before do
    # Choosing a team drops an assignee from outside it, so the agent is assigned afterwards
    assigned_in_other_team.update!(assignee: agent)
    create(:inbox_member, user: agent, inbox: inbox)
    create(:inbox_member, user: colleague, inbox: inbox)
    create(:team_member, user: agent, team: own_team)
    create(:team_member, user: colleague, team: other_team)
    create(:conversation_participant, conversation: participated, account: account, user: agent)
  end

  def visible_conversations(user, **)
    Conversations::PermissionFilterService.new(account.conversations, user, account, **).perform
  end

  def policy_allows?(user, conversation)
    context = { user: user, account: account, account_user: user.account_users.find_by(account: account) }
    ConversationPolicy.new(context, conversation).show?
  end

  def restrict!
    account.update!(restrict_conversations_by_team: true)
  end

  it 'is off by default, so agents see every conversation of their inboxes' do
    expect(described_class.new(account)).not_to be_enabled
    expect(visible_conversations(agent)).to match_array(account.conversations)
    expect(account.conversations).to all(satisfy { |conversation| policy_allows?(agent, conversation) })
  end

  context 'when the account restricts conversations by team' do
    let(:visible) { [unowned, of_own_team, assigned_in_other_team, participated] }

    before { restrict! }

    it 'lists own team, assigned, participated and unowned conversations' do
      expect(visible_conversations(agent)).to match_array(visible)
      expect(visible_conversations(agent, plan_hint_selective_filter: true)).to match_array(visible)
    end

    it 'applies the same rule when a conversation is opened directly' do
      allowed = account.conversations.select { |conversation| policy_allows?(agent, conversation) }

      expect(allowed).to match_array(visible)
    end

    it 'does not restrict administrators' do
      expect(visible_conversations(admin)).to match_array(account.conversations)
      expect(policy_allows?(admin, of_other_team)).to be(true)
    end

    it 'still requires access to the inbox' do
      other_inbox_conversation = create(:conversation, account: account, inbox: create(:inbox, account: account))

      expect(visible_conversations(agent)).not_to include(other_inbox_conversation)
      expect(policy_allows?(agent, other_inbox_conversation)).to be(false)
    end

    it 'selects the agents who can see each conversation' do
      visibility = described_class.new(account)

      expect(visibility.filter_agents(inbox.members, unowned)).to contain_exactly(agent, colleague)
      expect(visibility.filter_agents(inbox.members, of_own_team)).to contain_exactly(agent)
      expect(visibility.filter_agents(inbox.members, of_other_team)).to contain_exactly(colleague)
      expect(visibility.filter_agents(inbox.members, of_colleague)).to contain_exactly(colleague)
      expect(visibility.filter_agents(inbox.members, participated)).to contain_exactly(agent, colleague)
    end

    it 'does not affect other accounts' do
      expect(described_class.new(create(:account))).not_to be_enabled
    end

    it 'goes back to the inbox rule when turned off' do
      account.update!(restrict_conversations_by_team: false)

      expect(visible_conversations(agent)).to match_array(account.conversations)
    end

    it 'hides messages and conversations of other teams from search' do
      Current.account = account
      visible_message = create(:message, conversation: of_own_team, account: account, inbox: inbox, content: 'boleto visivel')
      create(:message, conversation: of_other_team, account: account, inbox: inbox, content: 'boleto oculto')

      result = SearchService.new(current_user: agent, current_account: account, params: { q: 'boleto' }, search_type: 'Message').perform
      expect(result[:messages]).to contain_exactly(visible_message)

      params = { q: of_other_team.display_id.to_s }
      result = SearchService.new(current_user: agent, current_account: account, params: params, search_type: 'Conversation').perform
      expect(result[:conversations]).not_to include(of_other_team)
    end

    it 'hides other teams from the notification finder' do
      finder = NotificationFinder.new(agent, account)

      expect(finder.conversation_accessible?(of_own_team.id)).to be(true)
      expect(finder.conversation_accessible?(of_other_team.id)).to be(false)
    end

    it 'does not notify agents about conversations they cannot see' do
      notification = NotificationBuilder.new(
        notification_type: 'conversation_creation', user: agent, account: account, primary_actor: of_other_team
      ).perform

      expect(notification).to be_nil
    end

    it 'counts unread conversations the agent can see' do
      account.conversations.find_each { |conversation| create(:message, conversation: conversation, account: account, inbox: inbox) }
      create(:label, account: account, title: 'vip', show_on_sidebar: true)
      account.conversations.each { |conversation| conversation.add_labels(['vip']) }

      counts = Conversations::UnreadCounts::Counter.new(account: account, user: agent).perform

      expect(counts[:all_count]).to eq(4)
      expect(counts[:inboxes]).to eq(inbox.id.to_s => 4)
      expect(counts[:labels].values).to eq([4])
      expect(counts[:teams]).to eq(own_team.id.to_s => 1)
    end
  end
end
