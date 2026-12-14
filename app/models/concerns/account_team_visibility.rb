# Setting behind Conversations::TeamVisibility. Off unless the account turns it on.
module AccountTeamVisibility
  extend ActiveSupport::Concern

  included do
    store_accessor :settings, :restrict_conversations_by_team

    after_update_commit :invalidate_agents_filtered_unread_counts, if: :saved_change_to_restrict_conversations_by_team?
  end

  private

  def invalidate_agents_filtered_unread_counts
    ::Conversations::UnreadCounts::FilteredCountInvalidator.new(self).users_visibility_changed!(user_ids: agents.pluck(:id))
  end
end
