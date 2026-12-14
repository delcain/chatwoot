# Who gets the realtime events of a conversation
module ConversationAudience
  private

  def inbox_user_tokens(conversation)
    agents = Conversations::TeamVisibility.new(conversation.account).filter_agents(conversation.inbox.members, conversation)
    user_tokens(conversation.account, agents)
  end

  # Agents who stop seeing the conversation no longer get its updates, so they are told to drop it. Only the id is sent.
  def broadcast_access_revoked(event)
    conversation, account = extract_conversation_and_account(event)
    return unless Conversations::TeamVisibility.new(account).enabled?

    revoked_tokens = user_tokens(account, conversation.inbox.members) - inbox_user_tokens(conversation)
    broadcast(account, revoked_tokens, Events::Types::CONVERSATION_ACCESS_REVOKED, { id: conversation.display_id })
  end
end
