# Unread counts for agents of accounts that restrict conversations by team. The cached sets are grouped by inbox,
# label and team, which cannot express who sees each conversation, so these come from the database.
class Conversations::UnreadCounts::TeamVisibleCounter
  pattr_initialize [:account!, :user!]

  def enabled?
    ::Conversations::TeamVisibility.new(account).enabled?
  end

  def perform
    {
      all_count: memberships.size,
      inboxes: tally_ids(memberships.pluck(:inbox_id)),
      labels: tally_ids(memberships.pluck(:label_ids).flatten).slice(*sidebar_label_ids),
      teams: tally_ids(memberships.pluck(:team_id)).slice(*own_team_ids)
    }
  end

  private

  def memberships
    @memberships ||= ::Conversations::UnreadCounts::Builder.new(account).unread_memberships(visible_conversations)
  end

  def visible_conversations
    ::Conversations::PermissionFilterService.new(account.conversations, user, account).perform
  end

  def sidebar_label_ids
    account.labels.where(show_on_sidebar: true).pluck(:id).map(&:to_s)
  end

  def own_team_ids
    user.teams.where(account_id: account.id).pluck(:id).map(&:to_s)
  end

  def tally_ids(ids)
    ids.tally.transform_keys(&:to_s)
  end
end
