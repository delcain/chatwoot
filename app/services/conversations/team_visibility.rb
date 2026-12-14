# Account rule (settings.restrict_conversations_by_team, off by default): an agent only sees the conversations of
# their teams, the ones assigned to them, the ones they participate in and the ones without team and assignee.
# It narrows the inbox access that agents already need; administrators are never restricted.
class Conversations::TeamVisibility
  VISIBLE_TO_AGENT = <<~SQL.squish.freeze
    conversations.team_id IN (SELECT team_members.team_id FROM team_members WHERE team_members.user_id = :user_id)
    OR conversations.assignee_id = :user_id
    OR (conversations.team_id IS NULL AND conversations.assignee_id IS NULL)
    OR EXISTS (
      SELECT 1 FROM conversation_participants
      WHERE conversation_participants.conversation_id = conversations.id AND conversation_participants.user_id = :user_id
    )
  SQL

  pattr_initialize :account

  def enabled?
    account.restrict_conversations_by_team == true
  end

  def filter(conversations, agent)
    return conversations unless enabled?

    conversations.where(VISIBLE_TO_AGENT, user_id: agent.id)
  end

  def visible_to?(conversation, agent)
    return true unless enabled?

    filter(Conversation.where(id: conversation.id), agent).exists?
  end

  # Narrows a relation of users to the ones who can see the conversation
  def filter_agents(agents, conversation)
    return agents if !enabled? || unowned?(conversation)

    agents.where(id: owner_ids(conversation))
  end

  private

  def unowned?(conversation)
    conversation.team_id.blank? && conversation.assignee_id.blank?
  end

  def owner_ids(conversation)
    team_member_ids = TeamMember.where(team_id: conversation.team_id).pluck(:user_id)
    participant_ids = conversation.conversation_participants.pluck(:user_id)
    [conversation.assignee_id, *team_member_ids, *participant_ids].compact.uniq
  end
end
