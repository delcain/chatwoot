class AdministratorNotifications::ChannelNotificationsMailer < AdministratorNotifications::BaseMailer
  def facebook_disconnect(inbox)
    subject = I18n.t('mailer_subjects.administrator_notifications.facebook_disconnect')
    send_notification(subject, action_url: inbox_url(inbox))
  end

  def instagram_disconnect(inbox)
    subject = I18n.t('mailer_subjects.administrator_notifications.instagram_disconnect')
    send_notification(subject, action_url: inbox_url(inbox))
  end

  def tiktok_disconnect(inbox)
    subject = I18n.t('mailer_subjects.administrator_notifications.tiktok_disconnect')
    send_notification(subject, action_url: inbox_url(inbox))
  end

  def whatsapp_disconnect(inbox)
    subject = I18n.t('mailer_subjects.administrator_notifications.whatsapp_disconnect')
    send_notification(subject, action_url: inbox_url(inbox))
  end

  def email_disconnect(inbox)
    subject = I18n.t('mailer_subjects.administrator_notifications.email_disconnect')
    send_notification(subject, action_url: inbox_url(inbox))
  end
end
