class ApplicationController < ActionController::Base
  add_flash_types :success
  include Pagy::Method

  # The web baseline requires modern browser primitives. Hotwire Native is
  # exempt because its supported OS floor predates Rails' modern Safari floor;
  # the native shell supplies navigation while the web remains progressive.
  allow_browser versions: :modern, unless: :hotwire_native_app?
  authorize :user, through: :current_account

  rescue_from ActionPolicy::Unauthorized, with: :deny_access
  around_action :use_chosen_language

  private

  # The signed-in person's language wins; a visitor's choice lives in the session.
  def use_chosen_language(&)
    language = current_account&.language.presence || session[:locale]
    language = I18n.default_locale.to_s unless I18n.available_locales.map(&:to_s).include?(language.to_s)
    session[:locale] = language
    I18n.with_locale(language, &)
  end

  def current_account
    rodauth.rails_account if rodauth.logged_in?
  end
  helper_method :current_account

  def authenticate
    rodauth.require_account
  end

  def deny_access
    if request.format.html? || request.format.turbo_stream?
      if current_account
        render "errors/forbidden", formats: :html, layout: "application", status: :forbidden
      else
        authenticate
      end
    else
      # Rails sets response formats only after before_action callbacks, so name the request format.
      head :forbidden, content_type: request.format
    end
  end
end
