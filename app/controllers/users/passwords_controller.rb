class Users::PasswordsController < Devise::PasswordsController
  def create
    self.resource = resource_class.send_reset_password_instructions(resource_params)

    if successfully_sent?(resource)
      unless User.mail_delivery_enabled?
        flash[:notice] = nil
        flash[:alert] = "The reset email could not be sent. Mail is not connected yet."
      end
      respond_with({}, location: after_sending_reset_password_instructions_path_for(resource_name))
    else
      respond_with(resource)
    end
  end
end
