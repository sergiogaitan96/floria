# The EN | ES toggle in the header. Anyone may choose a language; a signed-in person's choice is
# saved on their account so it follows them to other devices.
class LanguagesController < ApplicationController
  verify_authorized
  skip_verify_authorized only: :update

  def update
    language = params.expect(:language).to_s
    return head :unprocessable_content unless I18n.available_locales.map(&:to_s).include?(language)

    session[:locale] = language
    current_account&.update!(language:)
    redirect_back_or_to root_path, status: :see_other
  end
end
